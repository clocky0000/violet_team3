package com.violet.backend.seller.repository;
import com.violet.backend.seller.domain.Notice; import org.springframework.data.jpa.repository.JpaRepository; import java.util.List;
public interface NoticeRepository extends JpaRepository<Notice,Long>{List<Notice> findBySellerIdOrderByUpdatedAtDesc(Long sellerId);}
