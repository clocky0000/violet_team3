package com.violet.backend.reservation.repository;

import com.violet.backend.reservation.domain.ProductTopic;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface ProductTopicRepository extends JpaRepository<ProductTopic, Long> {
    List<ProductTopic> findByProductIdOrderByDisplayOrderAsc(Long productId);
    List<ProductTopic> findByProductIdAndActiveTrueOrderByDisplayOrderAsc(Long productId);
}
