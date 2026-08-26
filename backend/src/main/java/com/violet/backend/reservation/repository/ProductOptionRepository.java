package com.violet.backend.reservation.repository;
import com.violet.backend.reservation.domain.ProductOption; import org.springframework.data.jpa.repository.JpaRepository; import java.util.List;
public interface ProductOptionRepository extends JpaRepository<ProductOption,Long>{List<ProductOption> findByProductIdAndActiveTrueOrderByDisplayOrderAsc(Long productId); List<ProductOption> findByProductIdOrderByDisplayOrderAsc(Long productId);}
