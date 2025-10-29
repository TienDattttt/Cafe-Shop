package com.cafeshop.api.controller;

import com.cafeshop.api.dto.*;
import com.cafeshop.api.security.JwtUserExtractor;
import com.cafeshop.api.service.OrderService;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.*;

@RestController
@RequestMapping("/api/orders")
public class OrderController {

    private final OrderService orderService;
    private final JwtUserExtractor jwtUserExtractor;

    public OrderController(OrderService orderService, JwtUserExtractor jwtUserExtractor) {
        this.orderService = orderService;
        this.jwtUserExtractor = jwtUserExtractor;
    }

    // ==========================================================
    // 1️⃣ Tạo order mới
    // ==========================================================
    @PreAuthorize("hasAnyAuthority('Admin', 'Staff')")
    @PostMapping
    public ResponseEntity<Map<String, Object>> createOrder(
            @RequestBody CreateOrderRequest request,
            HttpServletRequest httpRequest) {

        Integer userId = jwtUserExtractor.extractUserId(httpRequest);
        int orderId = orderService.createOrder(userId, request.getTableId(),
                request.getOrderType(), request.getNote());

        Map<String, Object> response = new HashMap<>();
        response.put("order_id", orderId);
        response.put("message", "Tạo order thành công");
        return ResponseEntity.ok(response);
    }

    // ==========================================================
    // 2️⃣ Thêm món vào order
    // ==========================================================
    @PreAuthorize("hasAnyAuthority('Admin', 'Staff')")
    @PostMapping("/{orderId}/details")
    public ResponseEntity<Map<String, String>> addOrderDetail(
            @PathVariable int orderId,
            @RequestBody AddOrderDetailRequest req) {

        orderService.addOrderDetail(orderId, req.getProductId(), req.getQuantity(), req.getPrice(), req.getNote());
        orderService.recalculateOrderTotal(orderId);

        return ResponseEntity.ok(Map.of("message", "Đã thêm món vào hóa đơn"));
    }

    // ==========================================================
    // 3️⃣ Thêm topping cho món
    // ==========================================================
    @PreAuthorize("hasAnyAuthority('Admin', 'Staff')")
    @PostMapping("/details/{detailId}/toppings")
    public ResponseEntity<Map<String, String>> addTopping(
            @PathVariable int detailId,
            @RequestBody AddToppingRequest req) {

        orderService.addTopping(detailId, req.getToppingId(), req.getQuantity());
        return ResponseEntity.ok(Map.of("message", "Đã thêm topping cho món"));
    }

    // ==========================================================
    // 4️⃣ Thanh toán order
    // ==========================================================
    @PreAuthorize("hasAnyAuthority('Admin', 'Staff')")
    @PostMapping("/{orderId}/payment")
    public ResponseEntity<Map<String, String>> createPayment(
            @PathVariable int orderId,
            @RequestBody CreatePaymentRequest req) {

        orderService.createPayment(orderId, req.getAmount(), req.getPaymentMethod(),
                req.getCashReceived(), req.getChangeAmount(), req.getNote());

        return ResponseEntity.ok(Map.of("message", "Thanh toán thành công"));
    }

    // ==========================================================
    // 5️⃣ Nhật ký Order (chỉ Admin xem)
    // ==========================================================
    @PreAuthorize("hasAuthority('Admin')")
    @GetMapping("/logs")
    public ResponseEntity<List<Map<String, Object>>> getOrderLogs() {
        return ResponseEntity.ok(orderService.getOrderLogs());
    }

    // ==========================================================
    // 6️⃣ Lấy danh sách chi tiết món trong order
    // ==========================================================
    @PreAuthorize("hasAnyAuthority('Admin', 'Staff')")
    @GetMapping("/{orderId}/details")
    public ResponseEntity<List<Map<String, Object>>> getOrderDetails(@PathVariable int orderId) {
        return ResponseEntity.ok(orderService.getOrderDetails(orderId));
    }

    // ==========================================================
    // 7️⃣ Cập nhật số lượng món
    // ==========================================================
    @PreAuthorize("hasAnyAuthority('Admin', 'Staff')")
    @PatchMapping("/details/{detailId}/quantity")
    public ResponseEntity<Map<String, String>> updateOrderDetailQuantity(
            @PathVariable int detailId,
            @RequestParam int quantity) {

        int orderId = orderService.updateOrderDetailQuantity(detailId, quantity);
        orderService.recalculateOrderTotal(orderId);

        return ResponseEntity.ok(Map.of("message", "Đã cập nhật số lượng món"));
    }

    // ==========================================================
    // 8️⃣ Cập nhật ghi chú món
    // ==========================================================
    @PreAuthorize("hasAnyAuthority('Admin', 'Staff')")
    @PatchMapping("/details/{detailId}/note")
    public ResponseEntity<Map<String, String>> updateOrderDetailNote(
            @PathVariable int detailId,
            @RequestBody Map<String, String> body) {

        String note = body.get("note");
        orderService.updateOrderDetailNote(detailId, note);

        return ResponseEntity.ok(Map.of("message", "Đã cập nhật ghi chú món"));
    }

    // ==========================================================
    // 9️⃣ Xóa món khỏi order
    // ==========================================================
    @PreAuthorize("hasAnyAuthority('Admin', 'Staff')")
    @DeleteMapping("/details/{detailId}")
    public ResponseEntity<Map<String, String>> deleteOrderDetail(@PathVariable int detailId) {

        int orderId = orderService.deleteOrderDetail(detailId);
        orderService.recalculateOrderTotal(orderId);

        return ResponseEntity.ok(Map.of("message", "Đã xóa món khỏi order"));
    }
}
