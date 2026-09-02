import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
// 💥 引入二维码生成库
import 'package:qr_flutter/qr_flutter.dart';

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
  Future<List<dynamic>> _fetchBills() async {
    final url = Uri.parse('http://localhost:8080/bill/list');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return json.decode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Failed to load bills');
    }
  }

  String _formatDate(String? rawDate) {
    if (rawDate == null) return 'Recent';
    try {
      final dt = DateTime.parse(rawDate);
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${months[dt.month - 1]} ${dt.day.toString().padLeft(2, '0')}, ${dt.year}';
    } catch (e) {
      return 'Recent';
    }
  }

  // 💥 显示收款二维码弹窗
  void _showDuitNowQR(BuildContext context, String instructionText) {
    // 假设收款人是 Rowan，默认 DuitNow ID / 手机号
    const String defaultDuitNowId = "60123456789";

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.pink[800], borderRadius: BorderRadius.circular(6)),
                  child: const Text('DuitNow', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                ),
                const SizedBox(width: 8),
                const Text('Transfer QR', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              ],
            ),
            const SizedBox(height: 12),
            Text(instructionText, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.teal)),
            const SizedBox(height: 16),
            // 渲染二维码
            QrImageView(
              data: "duitnow://$defaultDuitNowId?note=SplytBillSettlement",
              version: QrVersions.auto,
              size: 180.0,
            ),
            const SizedBox(height: 12),
            const Text('Scan with Touch \'n Go eWallet, MAE, or any Bank App', style: TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
                child: const Text('Close'),
              ),
            )
          ],
        ),
      ),
    );
  }

  Future<void> _showSettlementDialog() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: Colors.teal)),
    );

    try {
      final url = Uri.parse('http://localhost:8080/bill/settlement');
      final response = await http.get(url);
      Navigator.pop(context);

      if (response.statusCode == 200) {
        final List<dynamic> instructions = json.decode(utf8.decode(response.bodyBytes));

        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.account_balance_wallet, color: Colors.teal),
                SizedBox(width: 10),
                Text('Net Settlement 🇲🇾', style: TextStyle(fontWeight: FontWeight.bold)),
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
                  final String text = item['formattedText'] ?? '';
                  return Card(
                    color: Colors.teal[50],
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      leading: const Icon(Icons.arrow_circle_right, color: Colors.teal),
                      title: Text(text, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.teal)),
                      // 💥 新增 QR Code 图标，点击展现 DuitNow 二维码
                      trailing: IconButton(
                        icon: const Icon(Icons.qr_code_2, color: Colors.pink),
                        tooltip: 'Show DuitNow QR',
                        onPressed: () => _showDuitNowQR(context, text),
                      ),
                    ),
                  );
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('CANCEL', style: TextStyle(color: Colors.grey)),
              ),
              if (instructions.isNotEmpty)
                ElevatedButton.icon(
                  icon: const Icon(Icons.check_circle, size: 18),
                  label: const Text('MARK AS SETTLED'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    Navigator.pop(context);
                    try {
                      final res = await http.post(Uri.parse('http://localhost:8080/bill/settle-all'));
                      if (res.statusCode == 200) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('All balances have been settled! 🎉')),
                        );
                        setState(() {});
                      }
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Settlement failed: $e')),
                      );
                    }
                  },
                ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Server calculation error: ${response.statusCode}')));
      }
    } catch (e) {
      Navigator.pop(context);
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
              final String formattedDate = _formatDate(bill['createdAt']);

              return Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.teal[50],
                    child: const Icon(Icons.restaurant, color: Colors.teal, size: 24),
                  ),
                  title: Text(
                    bill['title'] ?? 'Untitled Bill',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.amber[100],
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'SST: ${bill['taxRate']}%',
                                style: TextStyle(color: Colors.amber[900], fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: status == 'OPEN' ? Colors.green[50] : Colors.grey[200],
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                status,
                                style: TextStyle(
                                  color: status == 'OPEN' ? Colors.green[700] : Colors.grey[700],
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.access_time, size: 12, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(formattedDate, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        )
                      ],
                    ),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${bill['currency']}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.teal),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        bill['taxMode'] == 'EXCLUSIVE' ? 'Excl. Tax' : 'Incl. Tax',
                        style: const TextStyle(color: Colors.black45, fontSize: 11),
                      ),
                    ],
                  ),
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
// SCREEN 2: DYNAMIC CREATE BILL FORM (WITH OCR)
// ==========================================
class CreateBillScreen extends StatefulWidget {
  const CreateBillScreen({super.key});

  @override
  State<CreateBillScreen> createState() => _CreateBillScreenState();
}

class _CreateBillScreenState extends State<CreateBillScreen> {
  final _titleController = TextEditingController();
  final _taxRateController = TextEditingController(text: "6.0");

  List<dynamic> _friendsList = [];
  bool _isLoadingFriends = true;
  bool _isScanning = false;

  final List<Map<String, dynamic>> _items = [
    {
      "nameController": TextEditingController(),
      "priceController": TextEditingController(),
      "qtyController": TextEditingController(text: "1"),
      "selectedParticipants": <int>[1]
    }
  ];

  @override
  void initState() {
    super.initState();
    _fetchFriends();
  }

  Future<void> _fetchFriends() async {
    try {
      final response = await http.get(Uri.parse('http://localhost:8080/user/friends'));
      if (response.statusCode == 200) {
        final List<dynamic> fetchedFriends = json.decode(utf8.decode(response.bodyBytes));
        setState(() {
          _friendsList = fetchedFriends;
          _isLoadingFriends = false;

          final List<int> allIds = [1, ..._friendsList.map((f) => f['id'] as int)];
          _items[0]["selectedParticipants"] = allIds;
        });
      } else {
        setState(() => _isLoadingFriends = false);
      }
    } catch (e) {
      setState(() => _isLoadingFriends = false);
    }
  }

  Future<void> _scanReceipt() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image == null) return;

    setState(() => _isScanning = true);

    try {
      final inputImage = InputImage.fromFilePath(image.path);
      final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
      await textRecognizer.close();

      List<Map<String, String>> scannedItems = [];
      final RegExp priceRegExp = RegExp(r'(.+?)\s+(?:RM|MYR)?\s*(\d+\.\d{2})', caseSensitive: false);

      for (TextBlock block in recognizedText.blocks) {
        for (TextLine line in block.lines) {
          final match = priceRegExp.firstMatch(line.text);
          if (match != null) {
            String name = match.group(1)?.trim() ?? '';
            String price = match.group(2)?.trim() ?? '';

            if (!name.toLowerCase().contains('total') && !name.toLowerCase().contains('tax') && name.length > 2) {
              scannedItems.add({"name": name, "price": price});
            }
          }
        }
      }

      if (scannedItems.isNotEmpty) {
        final List<int> defaultSelected = [1, ..._friendsList.map((f) => f['id'] as int)];
        setState(() {
          _items.clear();
          for (var item in scannedItems) {
            _items.add({
              "nameController": TextEditingController(text: item["name"]),
              "priceController": TextEditingController(text: item["price"]),
              "qtyController": TextEditingController(text: "1"),
              "selectedParticipants": List<int>.from(defaultSelected),
            });
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Auto-filled ${scannedItems.length} items from receipt! 🚀')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No price patterns found on receipt. Try clearer picture.')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Scan error: $e')));
    } finally {
      setState(() => _isScanning = false);
    }
  }

  void _addNewItemLine() {
    final List<int> defaultSelected = [1, ..._friendsList.map((f) => f['id'] as int)];

    setState(() {
      _items.add({
        "nameController": TextEditingController(),
        "priceController": TextEditingController(),
        "qtyController": TextEditingController(text: "1"),
        "selectedParticipants": defaultSelected,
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
            Card(
              color: Colors.teal[50],
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  children: [
                    const Icon(Icons.document_scanner, color: Colors.teal, size: 30),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('AI Receipt Scanner', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          Text('Upload receipt to auto-fill items & prices', style: TextStyle(color: Colors.black54, fontSize: 12)),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: _isScanning ? null : _scanReceipt,
                      icon: _isScanning
                          ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.camera_alt, size: 16),
                      label: Text(_isScanning ? 'Scanning...' : 'Scan'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                      ),
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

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
                final List<int> currentSelected = item["selectedParticipants"];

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

                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              const Text('Split with: ', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                              Row(
                                children: [
                                  Checkbox(
                                    value: currentSelected.contains(1),
                                    onChanged: (bool? checked) {
                                      setState(() {
                                        checked == true ? currentSelected.add(1) : currentSelected.remove(1);
                                      });
                                    },
                                  ),
                                  const Text('Me (Rowan)'),
                                  const SizedBox(width: 8),
                                ],
                              ),
                              if (_isLoadingFriends)
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 10),
                                  child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.teal)),
                                )
                              else
                                ..._friendsList.map((friend) {
                                  final int friendId = friend["id"];
                                  final String friendName = friend["username"] ?? "User $friendId";
                                  return Row(
                                    children: [
                                      Checkbox(
                                        value: currentSelected.contains(friendId),
                                        onChanged: (bool? checked) {
                                          setState(() {
                                            checked == true ? currentSelected.add(friendId) : currentSelected.remove(friendId);
                                          });
                                        },
                                      ),
                                      Text(friendName),
                                      const SizedBox(width: 8),
                                    ],
                                  );
                                }),
                            ],
                          ),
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