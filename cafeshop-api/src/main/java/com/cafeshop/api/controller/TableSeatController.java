package com.cafeshop.api.controller;

import com.cafeshop.api.service.TableSeatService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/menu/tables")
public class TableSeatController {

    private final TableSeatService tableSeatService;

    public TableSeatController(TableSeatService tableSeatService) {
        this.tableSeatService = tableSeatService;
    }

    // 1️⃣ Lấy danh sách bàn
    @GetMapping
    public ResponseEntity<List<Map<String, Object>>> getAllTables() {
        List<Map<String, Object>> tables = tableSeatService.getAllTables();
        return ResponseEntity.ok(tables);
    }

    // 2️⃣ Cập nhật trạng thái bàn (0=Trống, 1=Đang phục vụ)
    @PutMapping("/{id}/status")
    public ResponseEntity<String> updateStatus(@PathVariable("id") int tableId, @RequestParam("status") boolean status) {
        tableSeatService.updateTableStatus(tableId, status);
        return ResponseEntity.ok("Cập nhật trạng thái bàn thành công.");
    }
}
