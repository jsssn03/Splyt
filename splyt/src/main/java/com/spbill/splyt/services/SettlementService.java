package com.spbill.splyt.services;

import com.spbill.splyt.mapper.BillParticipantMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.*;

@Service
public class SettlementService {

    @Autowired
    private BillParticipantMapper billParticipantMapper;

    public List<Map<String, Object>> calculateGlobalSettlement() {
        List<Map<String, Object>> rawDebts = billParticipantMapper.findAllPendingDebts();

        Map<Integer, BigDecimal> netBalances = new HashMap<>();

        for (Map<String, Object> debt : rawDebts) {
            Object debtorObj = debt.get("user_id") != null ? debt.get("user_id") : debt.get("userId");
            Object creditorObj = debt.get("creator_id") != null ? debt.get("creator_id") : debt.get("creatorId");

            if (debtorObj == null || creditorObj == null) {
                continue;
            }

            Integer debtorId = Integer.valueOf(debtorObj.toString());
            Integer creditorId = Integer.valueOf(creditorObj.toString());
            BigDecimal amount = (BigDecimal) debt.get("amount_owed");

            if (debtorId.equals(creditorId)) {
                continue;
            }

            netBalances.put(debtorId, netBalances.getOrDefault(debtorId, BigDecimal.ZERO).subtract(amount));
            netBalances.put(creditorId, netBalances.getOrDefault(creditorId, BigDecimal.ZERO).add(amount));
        }

        List<Map.Entry<Integer, BigDecimal>> debtors = new ArrayList<>();
        List<Map.Entry<Integer, BigDecimal>> creditors = new ArrayList<>();

        for (Map.Entry<Integer, BigDecimal> entry : netBalances.entrySet()) {
            if (entry.getValue().compareTo(BigDecimal.ZERO) < 0) {
                debtors.add(entry);
            } else if (entry.getValue().compareTo(BigDecimal.ZERO) > 0) {
                creditors.add(entry);
            }
        }

        List<Map<String, Object>> instructions = new ArrayList<>();

        int dIdx = 0, cIdx = 0;
        while (dIdx < debtors.size() && cIdx < creditors.size()) {
            Map.Entry<Integer, BigDecimal> debtor = debtors.get(dIdx);
            Map.Entry<Integer, BigDecimal> creditor = creditors.get(cIdx);

            BigDecimal owedAmount = debtor.getValue().abs();
            BigDecimal receiveAmount = creditor.getValue();

            BigDecimal settledAmount = owedAmount.min(receiveAmount);

            Map<String, Object> instruction = new HashMap<>();
            instruction.put("debtorId", debtor.getKey());
            instruction.put("creditorId", creditor.getKey());
            instruction.put("amount", settledAmount.setScale(2, BigDecimal.ROUND_HALF_UP));
            instruction.put("formattedText", "User ID " + debtor.getKey() + " should pay User ID " + creditor.getKey() + " -> MYR " + settledAmount.setScale(2, BigDecimal.ROUND_HALF_UP));
            instructions.add(instruction);

            debtor.setValue(debtor.getValue().add(settledAmount));
            creditor.setValue(creditor.getValue().subtract(settledAmount));

            if (debtor.getValue().compareTo(BigDecimal.ZERO) == 0) dIdx++;
            if (creditor.getValue().compareTo(BigDecimal.ZERO) == 0) cIdx++;
        }

        return instructions;
    }

    public void settleAllDebts() {
        billParticipantMapper.markAllAsSettled();
    }
}