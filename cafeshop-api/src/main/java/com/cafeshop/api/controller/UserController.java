package com.cafeshop.api.controller;

import com.cafeshop.api.model.User;
import com.cafeshop.api.service.UserService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.*;

@RestController
@RequestMapping("/api/users")
public class UserController {

    private final UserService userService;
    public UserController(UserService userService) {
        this.userService = userService;
    }

    // 1️⃣ Danh sách user
    @GetMapping
    public ResponseEntity<List<User>> getAllUsers() {
        return ResponseEntity.ok(userService.getAllUsers());
    }

    // 2️⃣ Tạo user mới
    @PostMapping
    public ResponseEntity<User> createUser(@RequestBody User user) {
        return ResponseEntity.ok(userService.createUser(user));
    }

    // 3️⃣ Cập nhật thông tin & role
    @PutMapping("/{id}")
    public ResponseEntity<User> updateUser(@PathVariable int id, @RequestBody User update) {
        return ResponseEntity.ok(userService.updateUser(id, update));
    }

    // 4️⃣ Đổi trạng thái hoạt động
    @PatchMapping("/{id}/status")
    public ResponseEntity<User> toggleStatus(@PathVariable int id, @RequestParam boolean active) {
        return ResponseEntity.ok(userService.toggleStatus(id, active));
    }

    // 5️⃣ Reset mật khẩu
    @PatchMapping("/{id}/reset-password")
    public ResponseEntity<Map<String, String>> resetPassword(
            @PathVariable int id, @RequestBody Map<String, String> body) {
        String newPassword = body.get("newPassword");
        userService.resetPassword(id, newPassword);
        return ResponseEntity.ok(Map.of("message", "Đã reset mật khẩu thành công"));
    }

    // 6️⃣ Xóa user
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteUser(@PathVariable int id) {
        userService.deleteUser(id);
        return ResponseEntity.noContent().build();
    }
}
