package com.cafeshop.api.repository;

import com.cafeshop.api.model.TableSeat;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.query.Procedure;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface TableSeatRepository extends JpaRepository<TableSeat, Integer> {

    // Gọi stored procedure: sp_GetTables
    @Procedure(name = "sp_GetTables")
    List<Object[]> getAllTables();

    // Gọi stored procedure: sp_UpdateTableStatus
    @Procedure(name = "sp_UpdateTableStatus")
    void updateTableStatus(@Param("TableId") Integer tableId, @Param("Status") Boolean status);
}