package com.violet.backend.payment.web;

import com.violet.backend.payment.dto.PaymentDtos;
import com.violet.backend.payment.service.PaymentService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/payments")
public class PaymentController {
    private final PaymentService paymentService;

    public PaymentController(PaymentService paymentService) {
        this.paymentService = paymentService;
    }

    @PostMapping("/sessions")
    public PaymentDtos.PaymentResponse createSession(@Valid @RequestBody PaymentDtos.CreateSessionRequest request) {
        return paymentService.createSession(request);
    }

    @PostMapping("/{paymentId}/capture")
    public ResponseEntity<PaymentDtos.PaymentResponse> capture(@PathVariable Long paymentId,
                                                               @Valid @RequestBody PaymentDtos.CaptureRequest request) {
        PaymentDtos.PaymentResponse response = paymentService.capture(paymentId, request);
        if ("처리중".equals(response.status())) return ResponseEntity.status(HttpStatus.ACCEPTED).body(response);
        return ResponseEntity.ok(response);
    }

    @GetMapping("/{paymentId}")
    public PaymentDtos.PaymentResponse getPayment(@PathVariable Long paymentId) {
        return paymentService.getPayment(paymentId);
    }

    @PostMapping("/{paymentId}/refunds")
    public PaymentDtos.RefundResponse refund(@PathVariable Long paymentId,
                                             @Valid @RequestBody PaymentDtos.RefundRequest request) {
        return paymentService.refund(paymentId, request);
    }

    @GetMapping("/{paymentId}/refunds")
    public List<PaymentDtos.RefundResponse> getRefunds(@PathVariable Long paymentId) {
        return paymentService.getRefunds(paymentId);
    }

    @GetMapping("/{paymentId}/refund-summary")
    public PaymentDtos.RefundSummaryResponse getRefundSummary(@PathVariable Long paymentId) {
        return paymentService.getRefundSummary(paymentId);
    }
}
