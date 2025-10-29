package com.cafeshop.api.service;

import com.cafeshop.api.model.Role;
import com.cafeshop.api.model.User;
import com.cafeshop.api.repository.RoleRepository;
import com.cafeshop.api.repository.UserRepository;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;
import java.util.List;

@Service
public class UserService {

    private final UserRepository userRepo;
    private final RoleRepository roleRepo;
    private final BCryptPasswordEncoder passwordEncoder = new BCryptPasswordEncoder();

    public UserService(UserRepository userRepo, RoleRepository roleRepo) {
        this.userRepo = userRepo;
        this.roleRepo = roleRepo;
    }

    // Lấy danh sách tất cả user
    public List<User> getAllUsers() {
        return userRepo.findAll();
    }

    // Tạo user mới
    public User createUser(User user) {
        // Mặc định gán role nếu chưa có
        if (user.getRole() == null) {
            Role staffRole = roleRepo.findById(2)
                    .orElseThrow(() -> new RuntimeException("Không tìm thấy role Staff"));
            user.setRole(staffRole);
        }
        user.setPasswordHash(passwordEncoder.encode(user.getPasswordHash()));
        user.setStatus(true);
        return userRepo.save(user);
    }

    // Cập nhật thông tin và role
    public User updateUser(int id, User update) {
        User user = userRepo.findById(id)
                .orElseThrow(() -> new RuntimeException("Không tìm thấy user"));

        user.setFullName(update.getFullName());
        user.setEmail(update.getEmail());
        user.setPhone(update.getPhone());

        if (update.getRole() != null) {
            Role newRole = roleRepo.findById(update.getRole().getRoleId())
                    .orElseThrow(() -> new RuntimeException("Không tìm thấy role"));
            user.setRole(newRole);
        }

        return userRepo.save(user);
    }

    // Cập nhật trạng thái hoạt động
    public User toggleStatus(int id, boolean active) {
        User user = userRepo.findById(id)
                .orElseThrow(() -> new RuntimeException("Không tìm thấy user"));
        user.setStatus(active);
        return userRepo.save(user);
    }

    // Reset mật khẩu
    public User resetPassword(int id, String newPassword) {
        User user = userRepo.findById(id)
                .orElseThrow(() -> new RuntimeException("Không tìm thấy user"));
        user.setPasswordHash(passwordEncoder.encode(newPassword));
        return userRepo.save(user);
    }

    // Xóa user
    public void deleteUser(int id) {
        userRepo.deleteById(id);
    }
}
