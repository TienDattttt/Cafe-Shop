package com.cafeshop.api.model;

import jakarta.persistence.*;
import lombok.*;

import java.util.Date;

@Entity
@Table(name = "[Order]")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Order {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "order_id")
    private Integer orderId;

    @Column(name = "user_id", nullable = false)
    private Integer userId;

    @Column(name = "table_id")
    private Integer tableId;

    @Column(name = "order_type", nullable = false)
    private String orderType;

    @Column(name = "order_time")
    private Date orderTime;

    @Column(name = "completed_time")
    private Date completedTime;

    @Column(name = "total_amount")
    private Double totalAmount;

    @Column(name = "status")
    private Boolean status;

    @Column(name = "note")
    private String note;
}
