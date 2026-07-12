package com.spbill.splyt.mapper;

import com.spbill.splyt.entity.BillItemShare;
import org.apache.ibatis.annotations.Insert;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface BillItemShareMapper {
    @Insert("INSERT INTO t_bill_item_share(bill_item_id, participant_id, share, share_tax, share_total) " +
            "VALUES(#{billItemId}, #{participantId}, #{share}, #{shareTax}, #{shareTotal})")
    int insert(BillItemShare share);
}