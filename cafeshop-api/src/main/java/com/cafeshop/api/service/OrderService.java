package com.cafeshop.api.service;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import java.util.*;

@Service
public class OrderService {

    private final JdbcTemplate jdbcTemplate;

    public OrderService(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    // ==========================================================
    // 1️⃣ Tạo order mới
    // ==========================================================
    public int createOrder(Integer userId, Integer tableId, String orderType, String note) {
        String sql = "DECLARE @NewOrderId INT; " +
                "EXEC sp_CreateOrder @UserId=?, @TableId=?, @OrderType=?, @Note=?, @NewOrderId=@NewOrderId OUTPUT; " +
                "SELECT @NewOrderId;";
        return jdbcTemplate.queryForObject(sql, Integer.class, userId, tableId, orderType, note);
    }

    // ==========================================================
    // 2️⃣ Thêm món vào order
    // ==========================================================
    public void addOrderDetail(Integer orderId, Integer productId, Integer quantity, Double price, String note) {
        jdbcTemplate.update(
                "EXEC sp_AddOrderDetail @OrderId=?, @ProductId=?, @Quantity=?, @Price=?, @Note=?",
                orderId, productId, quantity, price, note
        );
        recalculateOrderTotal(orderId);
    }

    // ==========================================================
    // 3️⃣ Thêm topping cho món
    // ==========================================================
    public void addTopping(Integer orderDetailId, Integer toppingId, Integer quantity) {
        jdbcTemplate.update(
                "EXEC sp_AddToppingToOrderDetail @OrderDetailId=?, @ToppingId=?, @Quantity=?",
                orderDetailId, toppingId, quantity
        );
        // Không ảnh hưởng đến tổng tiền Order (vì topping giá cố định, tùy bạn mở rộng sau)
    }

    // ==========================================================
    // 4️⃣ Thanh toán hóa đơn
    // ==========================================================
    public void createPayment(Integer orderId, Double amount, String method,
                              Double cashReceived, Double changeAmount, String note) {
        jdbcTemplate.update(
                "EXEC sp_CreatePayment @OrderId=?, @Amount=?, @PaymentMethod=?, @CashReceived=?, @ChangeAmount=?, @Note=?",
                orderId, amount, method, cashReceived, changeAmount, note
        );
        // Tổng tiền đã chốt, không cần recalculation
    }

    // ==========================================================
    // 5️⃣ Nhật ký Order (view v_NhatKyOrder)
    // ==========================================================
    public List<Map<String, Object>> getOrderLogs() {
        return jdbcTemplate.queryForList("SELECT * FROM v_NhatKyOrder");
    }

    // ==========================================================
    // 6️⃣ Lấy danh sách chi tiết món trong 1 order
    // ==========================================================
    public List<Map<String, Object>> getOrderDetails(int orderId) {
        String sql = """
            SELECT 
                od.order_detail_id,
                p.product_name,
                od.quantity,
                od.price,
                (od.quantity * od.price) AS total,
                od.note
            FROM Order_Detail od
            JOIN Product p ON od.product_id = p.product_id
            WHERE od.order_id = ?
            ORDER BY od.order_detail_id
        """;
        return jdbcTemplate.queryForList(sql, orderId);
    }

    // ==========================================================
    // 7️⃣ Cập nhật số lượng món
    // ==========================================================
    public int updateOrderDetailQuantity(int orderDetailId, int quantity) {
        if (quantity <= 0)
            throw new IllegalArgumentException("Số lượng phải lớn hơn 0");

        // Lấy order_id để tính lại tổng
        String getOrderIdSql = "SELECT order_id FROM Order_Detail WHERE order_detail_id = ?";
        Integer orderId = jdbcTemplate.queryForObject(getOrderIdSql, Integer.class, orderDetailId);

        jdbcTemplate.update("UPDATE Order_Detail SET quantity = ? WHERE order_detail_id = ?", quantity, orderDetailId);
        recalculateOrderTotal(orderId);

        return orderId;
    }

    // ==========================================================
    // 8️⃣ Cập nhật ghi chú món
    // ==========================================================
    public void updateOrderDetailNote(int orderDetailId, String note) {
        jdbcTemplate.update("UPDATE Order_Detail SET note = ? WHERE order_detail_id = ?", note, orderDetailId);
        // Không cần recalculation
    }

    // ==========================================================
    // 9️⃣ Xóa món khỏi order
    // ==========================================================
    public int deleteOrderDetail(int orderDetailId) {
        String getOrderIdSql = "SELECT order_id FROM Order_Detail WHERE order_detail_id = ?";
        Integer orderId = jdbcTemplate.queryForObject(getOrderIdSql, Integer.class, orderDetailId);

        // Xóa topping trước
        jdbcTemplate.update("DELETE FROM Order_Detail_Topping WHERE order_detail_id = ?", orderDetailId);

        // Xóa chi tiết món
        jdbcTemplate.update("DELETE FROM Order_Detail WHERE order_detail_id = ?", orderDetailId);

        // Cập nhật lại tổng tiền đơn hàng
        recalculateOrderTotal(orderId);

        return orderId;
    }

    // ==========================================================
    // 🔁 Cập nhật tổng tiền order (tự động gọi sau mỗi thao tác)
    // ==========================================================
    public void recalculateOrderTotal(int orderId) {
        String sql = """
            UPDATE [Order]
            SET total_amount = (
                SELECT ISNULL(SUM(quantity * price), 0)
                FROM Order_Detail
                WHERE order_id = ?
            )
            WHERE order_id = ?
        """;
        jdbcTemplate.update(sql, orderId, orderId);
    }
}
