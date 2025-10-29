package com.cafeshop.api.security;

import org.springframework.context.annotation.*;
import org.springframework.security.authentication.*;
import org.springframework.security.config.annotation.authentication.configuration.AuthenticationConfiguration;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.web.*;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;

@EnableWebSecurity
@EnableMethodSecurity(prePostEnabled = true)
@Configuration
public class SecurityConfig {

    private final JwtAuthenticationFilter jwtAuthFilter;

    public SecurityConfig(JwtAuthenticationFilter jwtAuthFilter) {
        this.jwtAuthFilter = jwtAuthFilter;
    }

    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
        http.csrf(csrf -> csrf.disable())
                .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .authorizeHttpRequests(auth -> auth
                        // Auth mở tự do
                        .requestMatchers("/api/auth/**").permitAll()

                        // Báo cáo chỉ cho Admin
                        .requestMatchers("/api/reports/**").hasAuthority("Admin")

                        // CRUD cơ bản cho Admin
                        .requestMatchers("/api/categories/**", "/api/products/**", "/api/toppings/**", "/api/tables/**", "/api/users/**")
                        .hasAuthority("Admin")

                        // Giao dịch bán hàng cho cả Admin & Staff
                        .requestMatchers("/api/orders/**").hasAnyAuthority("Admin", "Staff")

                        // Xem danh sách món, bàn, topping cho Staff
                        .requestMatchers("/api/menu/**", "/api/tables/**", "/api/categories", "/api/products", "/api/toppings")
                        .hasAnyAuthority("Admin", "Staff")

                        // Mặc định chặn
                        .anyRequest().authenticated()
                )
                .addFilterBefore(jwtAuthFilter, UsernamePasswordAuthenticationFilter.class);

        return http.build();
    }

    @Bean
    public AuthenticationManager authenticationManager(AuthenticationConfiguration config) throws Exception {
        return config.getAuthenticationManager();
    }

    @Bean
    public BCryptPasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }
}
