package com.cafeshop.api.service;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import java.util.*;

@Service
public class ReportService {

    private final JdbcTemplate jdbcTemplate;

    public ReportService(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    // 1️⃣ Tổng doanh thu
    public List<Map<String, Object>> getRevenueReport() {
        return jdbcTemplate.queryForList("SELECT * FROM v_TongDoanhThu ORDER BY NgayThanhToan DESC");
    }

    // 2️⃣ Loại món bán chạy
    public List<Map<String, Object>> getTopCategoryReport() {
        return jdbcTemplate.queryForList("SELECT * FROM v_LoaiMonBanChay ORDER BY TongSoLuongBan DESC");
    }

    // 3️⃣ Lượt order
    public List<Map<String, Object>> getOrderCountReport() {
        return jdbcTemplate.queryForList("SELECT * FROM v_LuotOrder ORDER BY NgayOrder DESC");
    }

    // 4️⃣ Nhật ký order
    public List<Map<String, Object>> getOrderLogReport() {
        return jdbcTemplate.queryForList("SELECT * FROM v_NhatKyOrder ORDER BY ThoiGianOrder DESC");
    }
}
