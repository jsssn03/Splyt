package com.spbill.splyt.entity;

import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.OffsetDateTime;

@Data
public class BillItem {
    private Integer id;
    private Integer billId;
    private String name;
    private Integer quantity;
    private BigDecimal price;
    private BigDecimal subtotal;
    private OffsetDateTime createdAt;
}
