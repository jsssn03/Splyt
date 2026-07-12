package com.spbill.splyt.entity;

import lombok.Data;
import java.time.LocalDateTime;
import java.time.OffsetDateTime;

@Data
public class User {
    private Integer id;
    private String email;
    private String username;
    private String passwordHash;
    private String nickname;
    private OffsetDateTime createdAt;
    private OffsetDateTime updatedAt;
}