package com.cafeshop.api.model;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "Product_Topping")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ProductTopping {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "topping_id")
    private Integer toppingId;

    @Column(name = "topping_name", nullable = false, length = 100)
    private String toppingName;

    @Column(name = "price")
    private Double price;

    @Column(name = "image_url")
    private String imageUrl;
}
