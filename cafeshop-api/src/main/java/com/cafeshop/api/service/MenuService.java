package com.cafeshop.api.service;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Map;

@Service
public class MenuService {

    private final JdbcTemplate jdbcTemplate;

    public MenuService(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public List<Map<String, Object>> getAllCategories() {
        return jdbcTemplate.queryForList("EXEC sp_GetCategories");
    }

    public List<Map<String, Object>> getProducts(Integer categoryId) {
        if (categoryId == null) {
            return jdbcTemplate.queryForList("EXEC sp_GetProducts");
        } else {
            return jdbcTemplate.queryForList("EXEC sp_GetProducts @CategoryId=" + categoryId);
        }
    }

    public List<Map<String, Object>> getAllToppings() {
        return jdbcTemplate.queryForList("EXEC sp_GetAllToppings");
    }
}
