package com.spbill.splyt.entity;

import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.OffsetDateTime;

@Data
public class Bill {
    private Integer id;
    private Integer creatorId;
    private Integer taxPayerId;
    private String title;
    private String currency;
    private LocalDate dueDate;
    private String status;
    private BigDecimal taxRate;
    private String taxMode;
    private OffsetDateTime createdAt;
    private OffsetDateTime updatedAt;
}