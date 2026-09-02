package com.spbill.splyt.mapper;

import com.spbill.splyt.entity.BillParticipant;
import org.apache.ibatis.annotations.*;
import java.util.List;
import java.util.Map;

@Mapper
public interface BillParticipantMapper {
    @Insert("INSERT INTO t_bill_participant(bill_id, user_id, base_share, tax_amount, amount_owed, payment_status) " +
            "VALUES(#{billId}, #{userId}, #{baseShare}, #{taxAmount}, #{amountOwed}, #{paymentStatus})")
    int insert(BillParticipant participant);

    @Select("SELECT * FROM t_bill_participant WHERE bill_id = #{billId}")
    List<BillParticipant> findByBillId(Integer billId);

    @Select("SELECT bp.*, b.creator_id FROM t_bill_participant bp " +
            "JOIN t_bill b ON bp.bill_id = b.id " +
            "WHERE bp.payment_status = 'PENDING'")
    List<Map<String, Object>> findAllPendingDebts();

    @Update("UPDATE t_bill_participant SET payment_status = 'SETTLED' WHERE payment_status = 'PENDING'")
    int markAllAsSettled();
}