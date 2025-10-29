package com.cafeshop.api.controller;

import com.cafeshop.api.service.ReportService;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import java.util.*;

@RestController
@RequestMapping("/api/reports")
public class ReportController {

    private final ReportService reportService;

    public ReportController(ReportService reportService) {
        this.reportService = reportService;
    }

    // ==========================================================
    // 1️⃣ Tổng doanh thu (A01)
    // ==========================================================
    @PreAuthorize("hasAuthority('Admin')")
    @GetMapping("/revenue")
    public ResponseEntity<List<Map<String, Object>>> getRevenueReport() {
        return ResponseEntity.ok(reportService.getRevenueReport());
    }

    // ==========================================================
    // 2️⃣ Loại món bán chạy (B06)
    // ==========================================================
    @PreAuthorize("hasAuthority('Admin')")
    @GetMapping("/top-category")
    public ResponseEntity<List<Map<String, Object>>> getTopCategoryReport() {
        return ResponseEntity.ok(reportService.getTopCategoryReport());
    }

    // ==========================================================
    // 3️⃣ Báo cáo lượt order (C10)
    // ==========================================================
    @PreAuthorize("hasAuthority('Admin')")
    @GetMapping("/order-count")
    public ResponseEntity<List<Map<String, Object>>> getOrderCountReport() {
        return ResponseEntity.ok(reportService.getOrderCountReport());
    }

    // ==========================================================
    // 4️⃣ Nhật ký order (C04)
    // ==========================================================
    @PreAuthorize("hasAuthority('Admin')")
    @GetMapping("/order-log")
    public ResponseEntity<List<Map<String, Object>>> getOrderLogReport() {
        return ResponseEntity.ok(reportService.getOrderLogReport());
    }
}
