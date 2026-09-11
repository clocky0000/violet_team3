package com.violet.backend.payment.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.time.LocalDateTime;

@Entity
@Table(name = "payment_fortune")
public class PaymentFortune {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "payment_fortune_id")
    private Long paymentFortuneId;

    @Column(name = "payment_id", nullable = false, unique = true)
    private Long paymentId;

    @Column(name = "selected_position", nullable = false)
    private Integer selectedPosition;

    @Enumerated(EnumType.STRING)
    @Column(name = "card_code", nullable = false, length = 30)
    private FortuneCard card;

    @Column(name = "drawn_at", nullable = false)
    private LocalDateTime drawnAt;

    protected PaymentFortune() {
    }

    private PaymentFortune(Long paymentId, Integer selectedPosition, FortuneCard card) {
        this.paymentId = paymentId;
        this.selectedPosition = selectedPosition;
        this.card = card;
        this.drawnAt = LocalDateTime.now();
    }

    public static PaymentFortune draw(Long paymentId, Integer selectedPosition, FortuneCard card) {
        return new PaymentFortune(paymentId, selectedPosition, card);
    }

    public Long getPaymentFortuneId() { return paymentFortuneId; }
    public Long getPaymentId() { return paymentId; }
    public Integer getSelectedPosition() { return selectedPosition; }
    public FortuneCard getCard() { return card; }
    public LocalDateTime getDrawnAt() { return drawnAt; }
}
