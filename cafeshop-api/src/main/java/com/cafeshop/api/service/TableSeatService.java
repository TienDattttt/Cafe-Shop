package com.cafeshop.api.service;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

import java.util.*;

@Service
public class TableSeatService {

    private final JdbcTemplate jdbcTemplate;

    public TableSeatService(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    // Gọi sp_GetTables
    public List<Map<String, Object>> getAllTables() {
        return jdbcTemplate.queryForList("EXEC sp_GetTables");
    }

    // Gọi sp_UpdateTableStatus
    public void updateTableStatus(int tableId, boolean status) {
        jdbcTemplate.update("EXEC sp_UpdateTableStatus @TableId=?, @Status=?", tableId, status ? 1 : 0);
    }
}
