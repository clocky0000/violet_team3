package com.violet.backend.customer.repository;
import com.violet.backend.customer.domain.Customer; import org.springframework.data.jpa.repository.JpaRepository; import java.util.Optional;
public interface CustomerRepository extends JpaRepository<Customer,Long>{Optional<Customer> findByPhoneNumber(String phoneNumber);}
