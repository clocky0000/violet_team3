package com.violet.backend.seller.repository;
import com.violet.backend.seller.domain.Seller; import org.springframework.data.jpa.repository.JpaRepository; import java.util.Optional;
public interface SellerRepository extends JpaRepository<Seller,Long>{Optional<Seller> findByPhoneNumber(String phoneNumber); boolean existsByPhoneNumber(String phoneNumber); Optional<Seller> findByPublicSlug(String publicSlug);}
