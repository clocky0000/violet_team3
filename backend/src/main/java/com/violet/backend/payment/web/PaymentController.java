package com.violet.backend.payment.web;

import com.violet.backend.auth.SellerPrincipal;
import com.violet.backend.payment.dto.PaymentDtos;
import com.violet.backend.payment.service.PaymentFortuneService;
import com.violet.backend.payment.service.PaymentService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.security.core.context.SecurityContextHolder;

import java.util.List;

@RestController
@RequestMapping("/api/payments")
public class PaymentController {
    private final PaymentService paymentService;
    private final PaymentFortuneService paymentFortuneService;

    public PaymentController(PaymentService paymentService, PaymentFortuneService paymentFortuneService) {
        this.paymentService = paymentService;
        this.paymentFortuneService = paymentFortuneService;
    }

    private Long sellerId() {
        return ((SellerPrincipal) SecurityContextHolder.getContext().getAuthentication().getPrincipal()).sellerId();
    }

    @PostMapping("/sessions")
    public PaymentDtos.PaymentResponse createSession(
            @RequestHeader("X-Reservation-Token") String reservationToken,
            @Valid @RequestBody PaymentDtos.CreateSessionRequest request) {
        return paymentService.createSession(request, reservationToken);
    }

    @PostMapping("/{paymentId}/capture")
    public ResponseEntity<PaymentDtos.PaymentResponse> capture(@PathVariable Long paymentId,
                                                               @RequestHeader("X-Reservation-Token") String reservationToken,
                                                               @Valid @RequestBody PaymentDtos.CaptureRequest request) {
        PaymentDtos.PaymentResponse response = paymentService.capture(paymentId, request, reservationToken);
        if ("처리중".equals(response.status())) return ResponseEntity.status(HttpStatus.ACCEPTED).body(response);
        return ResponseEntity.ok(response);
    }

    @GetMapping("/{paymentId}")
    public PaymentDtos.PaymentResponse getPayment(@PathVariable Long paymentId,
                                                   @RequestHeader("X-Reservation-Token") String reservationToken) {
        return paymentService.getPayment(paymentId, reservationToken);
    }

    @PostMapping("/{paymentId}/refunds")
    public ResponseEntity<PaymentDtos.RefundResponse> refund(@PathVariable Long paymentId,
                                                             @Valid @RequestBody PaymentDtos.RefundRequest request) {
        PaymentDtos.RefundResponse response = paymentService.refundForSeller(paymentId, sellerId(), request);
        if ("처리중".equals(response.status())) return ResponseEntity.status(HttpStatus.ACCEPTED).body(response);
        return ResponseEntity.ok(response);
    }

    @GetMapping("/{paymentId}/refunds")
    public List<PaymentDtos.RefundResponse> getRefunds(@PathVariable Long paymentId) {
        return paymentService.getRefundsForSeller(paymentId, sellerId());
    }

    @GetMapping("/{paymentId}/refund-summary")
    public PaymentDtos.RefundSummaryResponse getRefundSummary(@PathVariable Long paymentId) {
        return paymentService.getRefundSummaryForSeller(paymentId, sellerId());
    }

    @PostMapping("/{paymentId}/fortune")
    public PaymentDtos.FortuneResponse drawFortune(
            @PathVariable Long paymentId,
            @RequestHeader("X-Reservation-Token") String reservationToken,
            @Valid @RequestBody PaymentDtos.FortuneDrawRequest request) {
        return paymentFortuneService.draw(paymentId, reservationToken, request);
    }
}
