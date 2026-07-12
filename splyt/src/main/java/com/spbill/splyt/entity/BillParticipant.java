package com.spbill.splyt.entity;

import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
public class BillParticipant {
    private Integer id;
    private Integer billId;
    private Integer userId;
    private BigDecimal baseShare;
    private BigDecimal taxAmount;
    private BigDecimal amountOwed;
    private String paymentStatus;
    private LocalDateTime createdAt;
}