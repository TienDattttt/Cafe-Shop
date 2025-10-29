package com.cafeshop.api.dto;

import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class CreatePaymentRequest {
    private Double amount;
    private String paymentMethod;
    private Double cashReceived;
    private Double changeAmount;
    private String note;
}
