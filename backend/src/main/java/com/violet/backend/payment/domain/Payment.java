package com.violet.backend.payment.domain;

import com.violet.backend.payment.gateway.PaymentProvider;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.PreUpdate;
import jakarta.persistence.Table;

import java.time.LocalDateTime;

@Entity
@Table(name = "payment")
public class Payment {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "payment_id")
    private Long paymentId;

    @Column(name = "reservation_id", nullable = false)
    private Long reservationId;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private PaymentProvider provider;

    @Column(name = "session_id", nullable = false, unique = true)
    private String sessionId;

    @Column(name = "client_id")
    private String clientId;

    @Column(name = "payer_id")
    private String payerId;

    @Column(name = "product_name_snapshot", nullable = false)
    private String productNameSnapshot;

    @Column(nullable = false)
    private Integer amount;

    @Column(name = "supply_amount")
    private Integer supplyAmount;

    private Integer vat;

    @Column(name = "tax_free_amount")
    private Integer taxFreeAmount;

    @Column(name = "taxation_type")
    private String taxationType;

    @Column(name = "trade_opt")
    private String tradeOpt;

    @Column(nullable = false, length = 10)
    private String status;

    @Column(name = "outcome_code")
    private String outcomeCode;

    @Column(name = "outcome_message")
    private String outcomeMessage;

    @Column(name = "captured_at")
    private LocalDateTime capturedAt;

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;

    protected Payment() {
    }

    private Payment(Long reservationId, PaymentProvider provider, String sessionId, String clientId,
                    String productName, Integer amount) {
        this.reservationId = reservationId;
        this.provider = provider;
        this.sessionId = sessionId;
        this.clientId = clientId;
        this.productNameSnapshot = productName;
        this.amount = amount;
        this.status = "생성";
        this.createdAt = LocalDateTime.now();
        this.updatedAt = this.createdAt;
    }

    public static Payment created(Long reservationId, PaymentProvider provider, String sessionId,
                                  String clientId, String productName, Integer amount) {
        return new Payment(reservationId, provider, sessionId, clientId, productName, amount);
    }

    @PreUpdate
    void updateTimestamp() { updatedAt = LocalDateTime.now(); }

    public Long getPaymentId() { return paymentId; }
    public Long getReservationId() { return reservationId; }
    public PaymentProvider getProvider() { return provider; }
    public String getSessionId() { return sessionId; }
    public String getClientId() { return clientId; }
    public String getPayerId() { return payerId; }
    public String getProductNameSnapshot() { return productNameSnapshot; }
    public Integer getAmount() { return amount; }
    public Integer getSupplyAmount() { return supplyAmount; }
    public Integer getVat() { return vat; }
    public Integer getTaxFreeAmount() { return taxFreeAmount; }
    public String getTaxationType() { return taxationType; }
    public String getTradeOpt() { return tradeOpt; }
    public String getStatus() { return status; }
    public String getOutcomeCode() { return outcomeCode; }
    public String getOutcomeMessage() { return outcomeMessage; }
    public LocalDateTime getCapturedAt() { return capturedAt; }

    public void applySession(String clientId, Integer supplyAmount, Integer vat, Integer taxFreeAmount, String taxationType, String tradeOpt) {
        this.clientId = clientId;
        this.supplyAmount = supplyAmount;
        this.vat = vat;
        this.taxFreeAmount = taxFreeAmount;
        this.taxationType = taxationType;
        this.tradeOpt = tradeOpt;
    }

    public void beginCapture() {
        this.status = "처리중";
    }

    public void updatePayerId(String payerId) {
        if (payerId != null && !payerId.isBlank()) this.payerId = payerId;
    }

    public void captured(String code, String message) {
        this.status = "결제완료";
        this.outcomeCode = limit(code, 50);
        this.outcomeMessage = limit(message, 255);
        this.capturedAt = LocalDateTime.now();
    }

    public void failed(String code, String message) {
        this.status = "결제실패";
        this.outcomeCode = limit(code, 50);
        this.outcomeMessage = limit(message, 255);
    }

    public void processing(String code, String message) {
        this.status = "처리중";
        this.outcomeCode = limit(code, 50);
        this.outcomeMessage = limit(message, 255);
    }

    public void waiting(String code, String message) {
        this.status = "생성";
        this.outcomeCode = limit(code, 50);
        this.outcomeMessage = limit(message, 255);
    }

    public void refunded() { this.status = "환불완료"; }

    private String limit(String value, int maxLength) {
        return value == null || value.length() <= maxLength ? value : value.substring(0, maxLength);
    }
}
