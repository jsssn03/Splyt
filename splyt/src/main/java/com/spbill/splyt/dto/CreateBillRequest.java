package com.spbill.splyt.dto;

import com.spbill.splyt.entity.Bill;
import com.spbill.splyt.entity.BillItem;
import lombok.Data;
import java.util.List;

@Data
public class CreateBillRequest {
    private Bill bill;
    private List<BillItem> items;

    private List<List<Integer>> itemParticipants;
}