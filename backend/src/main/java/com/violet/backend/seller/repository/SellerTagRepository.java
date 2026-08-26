package com.violet.backend.seller.repository;
import com.violet.backend.seller.domain.SellerTag; import org.springframework.data.jpa.repository.JpaRepository; import java.util.List;
public interface SellerTagRepository extends JpaRepository<SellerTag,Long>{List<SellerTag> findBySellerIdOrderByDisplayOrderAsc(Long sellerId); void deleteBySellerId(Long sellerId);}
