package com.cafeshop.api.auth.dto;

import lombok.*;

@Getter @Setter
@NoArgsConstructor @AllArgsConstructor @Builder
public class AuthResponse {
    private String token;
    private Integer userId;
    private String role;
    private String fullName;
}
