package com.cafeshop.api.repository;

import com.cafeshop.api.model.ProductTopping;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ToppingRepository extends JpaRepository<ProductTopping, Integer> {
}
