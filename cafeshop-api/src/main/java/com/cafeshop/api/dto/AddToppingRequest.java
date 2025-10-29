package com.cafeshop.api.dto;

import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class AddToppingRequest {
    private Integer toppingId;
    private Integer quantity;
}
