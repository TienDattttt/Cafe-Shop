package com.cafeshop.api.dto;

import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class AddOrderDetailRequest {
    private Integer productId;
    private Integer quantity;
    private Double price;
    private String note;
}
