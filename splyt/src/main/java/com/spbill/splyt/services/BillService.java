package com.spbill.splyt.services;

import com.spbill.splyt.entity.Bill;
import com.spbill.splyt.entity.BillItem;
import com.spbill.splyt.entity.BillItemShare;
import com.spbill.splyt.entity.BillParticipant;
import com.spbill.splyt.mapper.BillItemMapper;
import com.spbill.splyt.mapper.BillItemShareMapper;
import com.spbill.splyt.mapper.BillMapper;
import com.spbill.splyt.mapper.BillParticipantMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.*;

@Service
public class BillService {

    @Autowired
    private BillMapper billMapper;
    @Autowired
    private BillItemMapper billItemMapper;
    @Autowired
    private BillItemShareMapper billItemShareMapper;
    @Autowired
    private BillParticipantMapper billParticipantMapper;

    @Transactional
    public String createComplexBill(Bill bill, List<BillItem> items, Map<Integer, List<Integer>> itemParticipantsMap) {
        billMapper.insert(bill);
        Integer billId = bill.getId();

        Map<Integer, BigDecimal> userBaseMap = new HashMap<>();
        Map<Integer, BigDecimal> userTaxMap = new HashMap<>();
        Map<Integer, BigDecimal> userTotalMap = new HashMap<>();

        for (int i = 0; i < items.size(); i++) {
            BillItem item = items.get(i);
            item.setBillId(billId);
            BigDecimal subtotal = item.getPrice().multiply(BigDecimal.valueOf(item.getQuantity()));
            item.setSubtotal(subtotal);
            billItemMapper.insert(item);
            Integer itemId = item.getId();

            List<Integer> participantIds = itemParticipantsMap.get(i);
            if (participantIds != null && !participantIds.isEmpty()) {
                BigDecimal count = new BigDecimal(participantIds.size());
                BigDecimal baseShare = subtotal.divide(count, 2, RoundingMode.HALF_UP);

                for (Integer pId : participantIds) {
                    BillItemShare share = new BillItemShare();
                    share.setBillItemId(itemId);
                    share.setParticipantId(pId);
                    share.setShare(baseShare);

                    BigDecimal taxRate = bill.getTaxRate().divide(new BigDecimal("100"), 4, RoundingMode.HALF_UP);
                    BigDecimal shareTax = baseShare.multiply(taxRate).setScale(2, RoundingMode.HALF_UP);
                    share.setShareTax(shareTax);
                    share.setShareTotal(baseShare.add(shareTax));

                    billItemShareMapper.insert(share);

                    userBaseMap.put(pId, userBaseMap.getOrDefault(pId, BigDecimal.ZERO).add(baseShare));
                    userTaxMap.put(pId, userTaxMap.getOrDefault(pId, BigDecimal.ZERO).add(shareTax));
                    userTotalMap.put(pId, userTotalMap.getOrDefault(pId, BigDecimal.ZERO).add(share.getShareTotal()));
                }
            }
        }

        for (Integer userId : userTotalMap.keySet()) {
            BillParticipant bp = new BillParticipant();
            bp.setBillId(billId);
            bp.setUserId(userId);
            bp.setBaseShare(userBaseMap.get(userId));
            bp.setTaxAmount(userTaxMap.get(userId));
            bp.setAmountOwed(userTotalMap.get(userId));
            bp.setPaymentStatus("PENDING");
            billParticipantMapper.insert(bp);
        }

        return "Bill Created Successfully. Bill ID: " + billId;
    }

    public List<Bill> getAllBills() {
        return billMapper.findAllBills();
    }
}