package com.cafeshop.api.model;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "Product")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Product {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "product_id")
    private Integer productId;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "category_id", nullable = false)
    private Category category;

    @Column(name = "product_name", nullable = false, length = 100)
    private String productName;

    @Column(name = "price", nullable = false)
    private Double price;

    @Column(name = "image_url")
    private String imageUrl;

    @Column(name = "description")
    private String description;

    // 🧩 Field tạm dùng để nhận categoryId từ Flutter JSON
    @Transient
    private Integer categoryId;

    public Integer getCategoryId() {
        if (categoryId != null) return categoryId;
        return (category != null) ? category.getCategoryId() : null;
    }

    public void setCategoryId(Integer categoryId) {
        this.categoryId = categoryId;
    }
}
