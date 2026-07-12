package com.spbill.splyt.mapper;

import com.spbill.splyt.entity.BillItem;
import org.apache.ibatis.annotations.*;

@Mapper
public interface BillItemMapper {
    @Insert("INSERT INTO t_bill_item(bill_id, name, quantity, price, subtotal) " +
            "VALUES(#{billId}, #{name}, #{quantity}, #{price}, #{subtotal})")
    @Options(useGeneratedKeys = true, keyProperty = "id")
    int insert(BillItem item);
}
