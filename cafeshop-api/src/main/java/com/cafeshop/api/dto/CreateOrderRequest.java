package com.cafeshop.api.dto;

import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class CreateOrderRequest {
//    private Integer userId;
    private Integer tableId; // null nếu mang đi
    private String orderType; // "Tại chỗ" hoặc "Mang về"
    private String note;
}
