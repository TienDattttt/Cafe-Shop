package com.cafeshop.api.controller;

import com.cafeshop.api.service.MenuService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/menu")
public class MenuController {

    private final MenuService menuService;

    public MenuController(MenuService menuService) {
        this.menuService = menuService;
    }

    // 1️⃣ Danh sách loại món
    @GetMapping("/categories")
    public ResponseEntity<List<Map<String, Object>>> getCategories() {
        return ResponseEntity.ok(menuService.getAllCategories());
    }

    // 2️⃣ Danh sách món (toàn bộ hoặc theo loại)
    @GetMapping("/products")
    public ResponseEntity<List<Map<String, Object>>> getProducts(
            @RequestParam(value = "categoryId", required = false) Integer categoryId) {
        return ResponseEntity.ok(menuService.getProducts(categoryId));
    }

    // 3️⃣ Danh sách topping
    @GetMapping("/toppings")
    public ResponseEntity<List<Map<String, Object>>> getToppings() {
        return ResponseEntity.ok(menuService.getAllToppings());
    }
}
