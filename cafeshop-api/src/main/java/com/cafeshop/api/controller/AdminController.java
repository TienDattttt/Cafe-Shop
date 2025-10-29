package com.cafeshop.api.controller;

import com.cafeshop.api.model.*;
import com.cafeshop.api.service.AdminService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/admin")
public class AdminController {

    private final AdminService adminService;

    public AdminController(AdminService adminService) {
        this.adminService = adminService;
    }

    // ========== CATEGORY ==========
    @GetMapping("/categories")
    public ResponseEntity<List<Category>> getCategories() {
        return ResponseEntity.ok(adminService.getAllCategories());
    }

    @PostMapping("/categories")
    public ResponseEntity<Category> createCategory(@RequestBody Category c) {
        return ResponseEntity.ok(adminService.createCategory(c));
    }

    @PutMapping("/categories/{id}")
    public ResponseEntity<Category> updateCategory(@PathVariable int id, @RequestBody Category c) {
        return ResponseEntity.ok(adminService.updateCategory(id, c));
    }

    @DeleteMapping("/categories/{id}")
    public ResponseEntity<Void> deleteCategory(@PathVariable int id) {
        adminService.deleteCategory(id);
        return ResponseEntity.noContent().build();
    }

    // ========== PRODUCT ==========
    @GetMapping("/products")
    public ResponseEntity<List<Product>> getProducts() {
        return ResponseEntity.ok(adminService.getAllProducts());
    }

    @PostMapping("/products")
    public ResponseEntity<Product> createProduct(@RequestBody Product p) {
        return ResponseEntity.ok(adminService.createProduct(p));
    }

    @PutMapping("/products/{id}")
    public ResponseEntity<Product> updateProduct(@PathVariable int id, @RequestBody Product p) {
        return ResponseEntity.ok(adminService.updateProduct(id, p));
    }

    @DeleteMapping("/products/{id}")
    public ResponseEntity<Void> deleteProduct(@PathVariable int id) {
        adminService.deleteProduct(id);
        return ResponseEntity.noContent().build();
    }

    // ========== TOPPING ==========
    @GetMapping("/toppings")
    public ResponseEntity<List<ProductTopping>> getToppings() {
        return ResponseEntity.ok(adminService.getAllToppings());
    }

    @PostMapping("/toppings")
    public ResponseEntity<ProductTopping> createTopping(@RequestBody ProductTopping t) {
        return ResponseEntity.ok(adminService.createTopping(t));
    }

    @PutMapping("/toppings/{id}")
    public ResponseEntity<ProductTopping> updateTopping(@PathVariable int id, @RequestBody ProductTopping t) {
        return ResponseEntity.ok(adminService.updateTopping(id, t));
    }

    @DeleteMapping("/toppings/{id}")
    public ResponseEntity<Void> deleteTopping(@PathVariable int id) {
        adminService.deleteTopping(id);
        return ResponseEntity.noContent().build();
    }

    // ========== TABLE ==========
    @GetMapping("/tables")
    public ResponseEntity<List<TableSeat>> getTables() {
        return ResponseEntity.ok(adminService.getAllTables());
    }

    @PostMapping("/tables")
    public ResponseEntity<TableSeat> createTable(@RequestBody TableSeat t) {
        return ResponseEntity.ok(adminService.createTable(t));
    }

    @PutMapping("/tables/{id}")
    public ResponseEntity<TableSeat> updateTable(@PathVariable int id, @RequestBody TableSeat t) {
        return ResponseEntity.ok(adminService.updateTable(id, t));
    }

    @DeleteMapping("/tables/{id}")
    public ResponseEntity<Void> deleteTable(@PathVariable int id) {
        adminService.deleteTable(id);
        return ResponseEntity.noContent().build();
    }
}
