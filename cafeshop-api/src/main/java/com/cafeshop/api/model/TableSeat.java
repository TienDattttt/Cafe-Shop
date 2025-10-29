package com.cafeshop.api.model;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "Table_Seat")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class TableSeat {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "table_id")
    private Integer tableId;

    @Column(name = "table_name", nullable = false, length = 50)
    private String tableName;

    @Column(name = "status")
    private Boolean status; // 0: Trống, 1: Đang phục vụ

    @Column(name = "current_order_id")
    private Integer currentOrderId;

    @Column(name = "note")
    private String note;
}
