import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.teal,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: const BillListScreen(),
    );
  }
}

// ==========================================
// SCREEN 1: BILL HISTORY LIST
// ==========================================
class BillListScreen extends StatefulWidget {
  const BillListScreen({super.key});

  @override
  State<BillListScreen> createState() => _BillListScreenState();
}

class _BillListScreenState extends State<BillListScreen> {
  // Fetch bill history
  Future<List<dynamic>> _fetchBills() async {
    final url = Uri.parse('http://localhost:8080/bill/list');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return json.decode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Failed to load bills');
    }
  }

  // 💥 新增：呼叫后端的清账算法并用弹窗展示
  Future<void> _showSettlementDialog() async {
    // 先转圈提示正在计算
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: Colors.teal)),
    );

    try {
      final url = Uri.parse('http://localhost:8080/bill/settlement');
      final response = await http.get(url);
      Navigator.pop(context); // 关掉转圈圈

      if (response.statusCode == 200) {
        final List<dynamic> instructions = json.decode(utf8.decode(response.bodyBytes));

        // 弹出高颜值结算指示窗
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Row(
              children: [
                const Icon(Icons.account_balance_wallet, color: Colors.teal),
                const SizedBox(width: 10),
                const Text('Net Settlement 🇲🇾', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: instructions.isEmpty
                  ? const Text('All cleared! No outstanding balances found.', style: TextStyle(color: Colors.grey))
                  : ListView.builder(
                shrinkWrap: true,
                itemCount: instructions.length,
                itemBuilder: (context, index) {
                  final item = instructions[index];
                  return Card(
                    color: Colors.teal[50],
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      leading: const Icon(Icons.arrow_circle_right, color: Colors.teal),
                      title: Text(
                        item['formattedText'] ?? '',
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.teal),
                      ),
                    ),
                  );
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('GOT IT', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal)),
              )
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Server calculation error: ${response.statusCode}')));
      }
    } catch (e) {
      Navigator.pop(context); // 关掉转圈圈
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to calculate: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Splyt - Bill History 🇲🇾', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.teal,
        actions: [
          // 💥 右上角新增按钮：一键召唤清账算法
          IconButton(
            icon: const Icon(Icons.calculate, color: Colors.white),
            tooltip: 'Calculate Settlement',
            onPressed: _showSettlementDialog,
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () => setState(() {}),
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _fetchBills(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.red)));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No bills found.\nTap the + button to create one!', textAlign: TextAlign.center));
          }

          final bills = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: bills.length,
            itemBuilder: (context, index) {
              final bill = bills[index];
              final String status = bill['status'] ?? 'OPEN';
              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: const CircleAvatar(child: Icon(Icons.restaurant, color: Colors.teal)),
                  title: Text(bill['title'] ?? 'Untitled', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Row(
                      children: [
                        Chip(label: Text('SST: ${bill['taxRate']}%', style: const TextStyle(fontSize: 11)), visualDensity: VisualDensity.compact),
                        const SizedBox(width: 8),
                        Chip(label: Text(status, style: const TextStyle(fontSize: 11)), visualDensity: VisualDensity.compact),
                      ],
                    ),
                  ),
                  trailing: Text('${bill['currency']}\n${bill['taxMode']}', textAlign: TextAlign.right, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateBillScreen()),
          );
          if (result == true) {
            setState(() {});
          }
        },
        backgroundColor: Colors.teal,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

// ==========================================
// SCREEN 2: DYNAMIC CREATE BILL FORM
// ==========================================
class CreateBillScreen extends StatefulWidget {
  const CreateBillScreen({super.key});

  @override
  State<CreateBillScreen> createState() => _CreateBillScreenState();
}

class _CreateBillScreenState extends State<CreateBillScreen> {
  final _titleController = TextEditingController();
  final _taxRateController = TextEditingController(text: "6.0");

  final List<Map<String, dynamic>> _mockFriends = [
    {"id": 1, "name": "Rowan"},
    {"id": 2, "name": "Ali"}
  ];

  final List<Map<String, dynamic>> _items = [
    {"nameController": TextEditingController(), "priceController": TextEditingController(), "qtyController": TextEditingController(text: "1"), "selectedParticipants": <int>[1, 2]}
  ];

  void _addNewItemLine() {
    setState(() {
      _items.add({
        "nameController": TextEditingController(),
        "priceController": TextEditingController(),
        "qtyController": TextEditingController(text: "1"),
        "selectedParticipants": <int>[1, 2]
      });
    });
  }

  void _removeItemLine(int index) {
    if (_items.length > 1) {
      setState(() {
        _items.removeAt(index);
      });
    }
  }

  Future<void> _submitBill() async {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter bill title')));
      return;
    }

    final Map<String, dynamic> requestBody = {
      "bill": {
        "creatorId": 1,
        "taxPayerId": 1,
        "title": _titleController.text,
        "currency": "MYR",
        "taxRate": double.tryParse(_taxRateController.text) ?? 0.0,
        "taxMode": "EXCLUSIVE"
      },
      "items": _items.map((item) {
        return {
          "name": item["nameController"].text,
          "price": double.tryParse(item["priceController"].text) ?? 0.0,
          "quantity": double.tryParse(item["qtyController"].text) ?? 1.0
        };
      }).toList(),
      "itemParticipants": _items.map((item) {
        return item["selectedParticipants"] as List<int>;
      }).toList()
    };

    try {
      final response = await http.post(
        Uri.parse('http://localhost:8080/bill/create'),
        headers: {"Content-Type": "application/json"},
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bill Saved Successfully!')));
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Server Error: ${response.statusCode}')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to connect: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Bill 🇲🇾', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.teal,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Bill Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal)),
            const SizedBox(height: 10),
            TextField(controller: _titleController, decoration: const InputDecoration(labelText: 'Bill Title (e.g., Mamak Session)', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: _taxRateController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'SST Tax Rate (%)', border: OutlineInputBorder())),
            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Dishes / Items', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal)),
                ElevatedButton.icon(onPressed: _addNewItemLine, icon: const Icon(Icons.add), label: const Text('Add Item')),
              ],
            ),
            const SizedBox(height: 10),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _items.length,
              itemBuilder: (context, index) {
                final item = _items[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  color: Colors.grey[50],
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(child: TextField(controller: item["nameController"], decoration: const InputDecoration(labelText: 'Item Name'))),
                            const SizedBox(width: 8),
                            Expanded(child: TextField(controller: item["priceController"], keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Price (RM)'))),
                            const SizedBox(width: 8),
                            Expanded(child: TextField(controller: item["qtyController"], keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Qty'))),
                            IconButton(icon: const Icon(Icons.delete, color: Colors.redAccent), onPressed: () => _removeItemLine(index)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Text('Split with: ', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                            ..._mockFriends.map((friend) {
                              final int friendId = friend["id"];
                              final List<int> currentSelected = item["selectedParticipants"];
                              return Row(
                                children: [
                                  Checkbox(
                                    value: currentSelected.contains(friendId),
                                    onChanged: (bool? checked) {
                                      setState(() {
                                        if (checked == true) {
                                          currentSelected.add(friendId);
                                        } else {
                                          currentSelected.remove(friendId);
                                        }
                                      });
                                    },
                                  ),
                                  Text(friend["name"]),
                                  const SizedBox(width: 8),
                                ],
                              );
                            }),
                          ],
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _submitBill,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
                child: const Text('Save and Calculate Split', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}