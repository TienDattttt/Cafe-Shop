package com.cafeshop.api.service;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import java.util.*;

@Service
public class ProductService {

    private final JdbcTemplate jdbcTemplate;

    public ProductService(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    // 🔍 Quick Search sản phẩm theo tên
    public List<Map<String, Object>> searchProducts(String keyword) {
        String sql = """
            SELECT 
                p.product_id,
                p.product_name,
                p.price,
                p.image_url,
                p.description,
                c.category_name
            FROM Product p
            JOIN Category c ON p.category_id = c.category_id
            WHERE LOWER(p.product_name) LIKE LOWER(?)
            ORDER BY p.product_name
        """;
        return jdbcTemplate.queryForList(sql, "%" + keyword + "%");
    }
}
