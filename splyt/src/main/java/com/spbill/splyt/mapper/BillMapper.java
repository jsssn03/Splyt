package com.spbill.splyt.mapper;

import com.spbill.splyt.entity.Bill;
import org.apache.ibatis.annotations.*;
import java.util.List;

@Mapper
public interface BillMapper {
    @Insert("INSERT INTO t_bill(creator_id, tax_payer_id, title, currency, due_date, status, tax_rate, tax_mode) " +
            "VALUES(#{creatorId}, #{taxPayerId}, #{title}, #{currency}, #{dueDate}, #{status}, #{taxRate}, #{taxMode})")
    @Options(useGeneratedKeys = true, keyProperty = "id")
    int insert(Bill bill);

    @Select("SELECT * FROM t_bill ORDER BY created_at DESC")
    List<Bill> findAllBills();
}
