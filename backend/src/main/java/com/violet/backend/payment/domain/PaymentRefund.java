package com.violet.backend.payment.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.PreUpdate;
import jakarta.persistence.Table;

import java.time.LocalDateTime;

@Entity
@Table(name = "payment_refund")
public class PaymentRefund {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "refund_id")
    private Long refundId;

    @Column(name = "payment_id", nullable = false)
    private Long paymentId;

    @Column(name = "provider_refund_id", unique = true)
    private String providerRefundId;

    @Column(name = "idempotency_key", nullable = false, unique = true)
    private String idempotencyKey;

    @Column(nullable = false)
    private Integer amount;
    private Integer vat;

    @Column(name = "tax_free_amount")
    private Integer taxFreeAmount;

    private Integer fee;

    @Column(nullable = false, length = 200)
    private String reason;

    @Column(nullable = false, length = 10)
    private String status;

    @Column(name = "failure_code")
    private String failureCode;

    @Column(name = "failure_message")
    private String failureMessage;

    @Column(name = "requested_at", nullable = false)
    private LocalDateTime requestedAt;
    private LocalDateTime completedAt;

    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;

    protected PaymentRefund() {
    }

    private PaymentRefund(Long paymentId, String key, Integer amount, Integer vat, Integer taxFreeAmount, String reason) {
        this.paymentId = paymentId;
        this.idempotencyKey = key;
        this.amount = amount;
        this.vat = vat;
        this.taxFreeAmount = taxFreeAmount;
        this.reason = limit(reason, 200);
        this.status = "처리중";
        this.requestedAt = LocalDateTime.now();
        this.updatedAt = this.requestedAt;
    }

    public static PaymentRefund processing(Long paymentId, String key, Integer amount, Integer vat, Integer taxFreeAmount, String reason) {
        return new PaymentRefund(paymentId, key, amount, vat, taxFreeAmount, reason);
    }

    @PreUpdate
    void updateTimestamp() { updatedAt = LocalDateTime.now(); }

    public Long getRefundId() { return refundId; }
    public Long getPaymentId() { return paymentId; }
    public String getProviderRefundId() { return providerRefundId; }
    public String getIdempotencyKey() { return idempotencyKey; }
    public Integer getAmount() { return amount; }
    public Integer getVat() { return vat; }
    public Integer getTaxFreeAmount() { return taxFreeAmount; }
    public Integer getFee() { return fee; }
    public String getReason() { return reason; }
    public String getStatus() { return status; }
    public String getFailureCode() { return failureCode; }
    public String getFailureMessage() { return failureMessage; }
    public LocalDateTime getRequestedAt() { return requestedAt; }
    public LocalDateTime getCompletedAt() { return completedAt; }

    public void completed(String providerRefundId, Integer amount, Integer vat, Integer taxFreeAmount, Integer fee) {
        this.providerRefundId = providerRefundId;
        this.amount = amount;
        this.vat = vat;
        this.taxFreeAmount = taxFreeAmount;
        this.fee = fee;
        this.status = "완료";
        this.failureCode = null;
        this.failureMessage = null;
        this.completedAt = LocalDateTime.now();
    }

    public void failed(String code, String message) {
        this.status = "실패";
        this.failureCode = limit(code, 40);
        this.failureMessage = limit(message, 255);
        this.completedAt = null;
    }

    public void processing() {
        this.status = "처리중";
        this.failureCode = null;
        this.failureMessage = null;
        this.completedAt = null;
    }

    public void processing(String providerRefundId) {
        this.providerRefundId = providerRefundId;
        this.status = "처리중";
        this.failureCode = null;
        this.failureMessage = null;
        this.completedAt = null;
    }

    private String limit(String value, int maxLength) {
        return value == null || value.length() <= maxLength ? value : value.substring(0, maxLength);
    }
}
