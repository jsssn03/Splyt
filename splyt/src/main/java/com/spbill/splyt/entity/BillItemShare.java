package com.spbill.splyt.entity;

import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.OffsetDateTime;

@Data
public class BillItemShare {
    private Integer id;
    private Integer billItemId;
    private Integer participantId;
    private BigDecimal share;
    private BigDecimal shareTax;
    private BigDecimal shareTotal;
    private OffsetDateTime createdAt;
}