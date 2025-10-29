package com.cafeshop.api.security;

import jakarta.servlet.http.HttpServletRequest;
import org.springframework.stereotype.Component;

@Component
public class JwtUserExtractor {

    private final JwtUtil jwtUtil;

    public JwtUserExtractor(JwtUtil jwtUtil) {
        this.jwtUtil = jwtUtil;
    }

    public Integer extractUserId(HttpServletRequest request) {
        final String authHeader = request.getHeader("Authorization");
        if (authHeader == null || !authHeader.startsWith("Bearer ")) {
            throw new RuntimeException("Token không hợp lệ hoặc không tồn tại.");
        }

        String token = authHeader.substring(7);
        return jwtUtil.extractUserId(token);
    }

    public String extractRole(HttpServletRequest request) {
        final String authHeader = request.getHeader("Authorization");
        if (authHeader == null || !authHeader.startsWith("Bearer ")) {
            throw new RuntimeException("Token không hợp lệ hoặc không tồn tại.");
        }

        String token = authHeader.substring(7);
        return jwtUtil.extractRole(token);
    }
}
