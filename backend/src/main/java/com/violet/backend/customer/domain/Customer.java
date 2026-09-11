package com.violet.backend.customer.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.PreUpdate;
import jakarta.persistence.Table;

import java.time.LocalDateTime;

@Entity
@Table(name = "customer")
public class Customer {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "customer_id")
    private Long customerId;

    @Column(name = "phone_number", nullable = false, unique = true)
    private String phoneNumber;

    @Column(name = "p3_payer_id", length = 64)
    private String p3PayerId;

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;

    protected Customer() {}

    public static Customer create(String phone) {
        Customer customer = new Customer();
        customer.phoneNumber = phone;
        customer.createdAt = LocalDateTime.now();
        customer.updatedAt = customer.createdAt;
        return customer;
    }

    public void updateP3PayerId(String payerId) {
        if (payerId != null && !payerId.isBlank()) this.p3PayerId = payerId;
    }

    @PreUpdate
    void touch() {
        updatedAt = LocalDateTime.now();
    }

    public Long getCustomerId() { return customerId; }
    public String getPhoneNumber() { return phoneNumber; }
    public String getP3PayerId() { return p3PayerId; }
}
