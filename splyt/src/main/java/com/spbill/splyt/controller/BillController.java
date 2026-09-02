package com.spbill.splyt.controller;

import com.spbill.splyt.dto.CreateBillRequest;
import com.spbill.splyt.entity.Bill;
import com.spbill.splyt.entity.BillItem;
import com.spbill.splyt.services.BillService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import com.spbill.splyt.services.SettlementService;
import org.springframework.web.bind.annotation.GetMapping;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/bill")
@CrossOrigin(origins = "*")
public class BillController {

    @Autowired
    private BillService billService;

    @Autowired
    private SettlementService settlementService;

    @GetMapping("/list")
    public List<Bill> getBillList() {
        return billService.getAllBills();
    }

    @GetMapping("/settlement")
    public List<Map<String, Object>> getSettlementInstructions() {
        return settlementService.calculateGlobalSettlement();
    }

    @PostMapping("/create")
    public String createBill(@RequestBody CreateBillRequest request) {
        Bill bill = request.getBill();
        List<BillItem> items = request.getItems();
        List<List<Integer>> itemParticipants = request.getItemParticipants();

        Map<Integer, List<Integer>> itemParticipantsMap = new HashMap<>();
        if (itemParticipants != null) {
            for (int i = 0; i < itemParticipants.size(); i++) {
                itemParticipantsMap.put(i, itemParticipants.get(i));
            }
        }

        if (bill.getStatus() == null) bill.setStatus("OPEN");
        if (bill.getCurrency() == null) bill.setCurrency("MYR");
        if (bill.getTaxMode() == null) bill.setTaxMode("EXCLUSIVE");
        if (bill.getDueDate() == null) bill.setDueDate(java.time.LocalDate.now());

        return billService.createComplexBill(bill, items, itemParticipantsMap);
    }

    @PostMapping("/settle-all")
    public String settleAll() {
        settlementService.settleAllDebts();
        return "All debts settled successfully!";
    }
}