package com.violet.backend.seller.repository;
import com.violet.backend.seller.domain.Channel; import org.springframework.data.jpa.repository.JpaRepository; import java.util.List;
public interface ChannelRepository extends JpaRepository<Channel,Long>{List<Channel> findBySellerIdAndActiveTrueOrderByDisplayOrderAsc(Long sellerId); List<Channel> findBySellerIdOrderByDisplayOrderAsc(Long sellerId); List<Channel> findBySellerIdOrderByChannelIdAsc(Long sellerId); long countBySellerId(Long sellerId);}
