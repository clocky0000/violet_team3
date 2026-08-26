package com.violet.backend.reservation.repository;
import com.violet.backend.reservation.domain.ProductQuestion; import org.springframework.data.jpa.repository.JpaRepository; import java.util.List;
public interface ProductQuestionRepository extends JpaRepository<ProductQuestion,Long>{List<ProductQuestion> findByProductIdAndActiveTrueOrderByDisplayOrderAsc(Long productId); List<ProductQuestion> findByProductIdOrderByDisplayOrderAsc(Long productId);}
