package com.cafeshop.api.auth;

import com.cafeshop.api.auth.dto.*;
import com.cafeshop.api.model.*;
import com.cafeshop.api.repository.*;
import com.cafeshop.api.security.JwtUtil;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;
import java.util.Optional;

@Service
public class AuthService {

    private final UserRepository userRepository;
    private final RoleRepository roleRepository;
    private final JwtUtil jwtUtil;
    private final BCryptPasswordEncoder passwordEncoder = new BCryptPasswordEncoder();

    public AuthService(UserRepository userRepository, RoleRepository roleRepository, JwtUtil jwtUtil) {
        this.userRepository = userRepository;
        this.roleRepository = roleRepository;
        this.jwtUtil = jwtUtil;
    }

    public AuthResponse register(RegisterRequest request) {
        Role role = roleRepository.findById(request.getRoleId())
                .orElseThrow(() -> new RuntimeException("Role không tồn tại"));

        User user = User.builder()
                .fullName(request.getFullName())
                .email(request.getEmail())
                .phone(request.getPhone())
                .passwordHash(passwordEncoder.encode(request.getPassword()))
                .role(role)
                .status(true)
                .build();

        userRepository.save(user);

        String token = jwtUtil.generateToken(user.getUserId(), role.getRoleName());
        return new AuthResponse(token, user.getUserId(), role.getRoleName(), user.getFullName());
    }

    public AuthResponse login(LoginRequest request) {
        Optional<User> userOpt = userRepository.findAll()
                .stream().filter(u -> request.getEmail().equalsIgnoreCase(u.getEmail())).findFirst();

        if (userOpt.isEmpty()) throw new RuntimeException("Email không tồn tại");

        User user = userOpt.get();
        if (!passwordEncoder.matches(request.getPassword(), user.getPasswordHash()))
            throw new RuntimeException("Sai mật khẩu");

        String token = jwtUtil.generateToken(user.getUserId(), user.getRole().getRoleName());
        return new AuthResponse(token, user.getUserId(), user.getRole().getRoleName(), user.getFullName());
    }
}
