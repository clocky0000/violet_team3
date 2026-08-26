package com.violet.backend.reservation.repository;

import com.violet.backend.reservation.domain.Product;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ProductRepository extends JpaRepository<Product, Long> {
    java.util.List<Product> findBySellerIdOrderByDisplayOrderAsc(Long sellerId);
}
