package com.cafeshop.api.service;

import com.cafeshop.api.model.*;
import com.cafeshop.api.repository.*;
import org.springframework.stereotype.Service;
import java.util.*;

@Service
public class AdminService {

    private final CategoryRepository categoryRepo;
    private final ProductRepository productRepo;
    private final ToppingRepository toppingRepo;
    private final TableSeatRepository tableRepo;

    public AdminService(CategoryRepository categoryRepo,
                        ProductRepository productRepo,
                        ToppingRepository toppingRepo,
                        TableSeatRepository tableRepo) {
        this.categoryRepo = categoryRepo;
        this.productRepo = productRepo;
        this.toppingRepo = toppingRepo;
        this.tableRepo = tableRepo;
    }

    // ================= CATEGORY =================
    public List<Category> getAllCategories() {
        return categoryRepo.findAll();
    }

    public Category createCategory(Category c) {
        return categoryRepo.save(c);
    }

    public Category updateCategory(int id, Category c) {
        Category existing = categoryRepo.findById(id)
                .orElseThrow(() -> new RuntimeException("Không tìm thấy loại món"));
        existing.setCategoryName(c.getCategoryName());
        existing.setDescription(c.getDescription());
        return categoryRepo.save(existing);
    }

    public void deleteCategory(int id) {
        categoryRepo.deleteById(id);
    }

    // ================= PRODUCT =================
    public List<Product> getAllProducts() {
        return productRepo.findAll();
    }

    public Product createProduct(Product p) {
        // 🧩 Nếu Flutter chỉ gửi categoryId, ta phải nạp Category entity thật
        if (p.getCategory() == null && p.getCategoryId() != 0) {
            Category cat = categoryRepo.findById(p.getCategoryId())
                    .orElseThrow(() -> new RuntimeException("Không tìm thấy loại món"));
            p.setCategory(cat);
        }

        return productRepo.save(p);
    }

    public Product updateProduct(int id, Product p) {
        Product existing = productRepo.findById(id)
                .orElseThrow(() -> new RuntimeException("Không tìm thấy món"));

        existing.setProductName(p.getProductName());
        existing.setPrice(p.getPrice());
        existing.setImageUrl(p.getImageUrl());
        existing.setDescription(p.getDescription());

        // 🧩 Nếu gửi categoryId, nạp lại category thực
        if (p.getCategory() == null && p.getCategoryId() != 0) {
            Category cat = categoryRepo.findById(p.getCategoryId())
                    .orElseThrow(() -> new RuntimeException("Không tìm thấy loại món"));
            existing.setCategory(cat);
        } else if (p.getCategory() != null) {
            existing.setCategory(p.getCategory());
        }

        return productRepo.save(existing);
    }

    public void deleteProduct(int id) {
        productRepo.deleteById(id);
    }


    // ================= TOPPING =================
    public List<ProductTopping> getAllToppings() {
        return toppingRepo.findAll();
    }

    public ProductTopping createTopping(ProductTopping t) {
        return toppingRepo.save(t);
    }

    public ProductTopping updateTopping(int id, ProductTopping t) {
        ProductTopping existing = toppingRepo.findById(id)
                .orElseThrow(() -> new RuntimeException("Không tìm thấy topping"));
        existing.setToppingName(t.getToppingName());
        existing.setPrice(t.getPrice());
        existing.setImageUrl(t.getImageUrl());
        return toppingRepo.save(existing);
    }

    public void deleteTopping(int id) {
        toppingRepo.deleteById(id);
    }

    // ================= TABLE =================
    public List<TableSeat> getAllTables() {
        return tableRepo.findAll();
    }

    public TableSeat createTable(TableSeat t) {
        return tableRepo.save(t);
    }

    public TableSeat updateTable(int id, TableSeat t) {
        TableSeat existing = tableRepo.findById(id)
                .orElseThrow(() -> new RuntimeException("Không tìm thấy bàn"));
        existing.setTableName(t.getTableName());
        existing.setNote(t.getNote());
        return tableRepo.save(existing);
    }

    public void deleteTable(int id) {
        tableRepo.deleteById(id);
    }
}
