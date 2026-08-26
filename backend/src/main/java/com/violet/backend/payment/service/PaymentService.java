package com.violet.backend.payment.service;

import com.violet.backend.common.BadRequestException;
import com.violet.backend.common.NotFoundException;
import com.violet.backend.payment.domain.Payment;
import com.violet.backend.payment.domain.PaymentRefund;
import com.violet.backend.payment.dto.PaymentDtos;
import com.violet.backend.payment.mock.MockPaymentDtos;
import com.violet.backend.payment.mock.MockPaymentGateway;
import com.violet.backend.payment.repository.PaymentRefundRepository;
import com.violet.backend.payment.repository.PaymentRepository;
import com.violet.backend.reservation.domain.Product;
import com.violet.backend.reservation.domain.ProductOption;
import com.violet.backend.reservation.domain.Reservation;
import com.violet.backend.reservation.repository.ProductOptionRepository;
import com.violet.backend.reservation.repository.ProductRepository;
import com.violet.backend.reservation.repository.ReservationRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.List;
import java.util.UUID;

@Service
public class PaymentService {
    private final PaymentRepository paymentRepository;
    private final PaymentRefundRepository refundRepository;
    private final ReservationRepository reservationRepository;
    private final ProductRepository productRepository;
    private final ProductOptionRepository productOptionRepository;
    private final MockPaymentGateway mockGateway;

    public PaymentService(PaymentRepository paymentRepository, PaymentRefundRepository refundRepository,
                          ReservationRepository reservationRepository, ProductRepository productRepository,
                          ProductOptionRepository productOptionRepository, MockPaymentGateway mockGateway) {
        this.paymentRepository = paymentRepository; this.refundRepository = refundRepository;
        this.reservationRepository = reservationRepository; this.productRepository = productRepository;
        this.productOptionRepository = productOptionRepository; this.mockGateway = mockGateway;
    }

    @Transactional
    public PaymentDtos.PaymentResponse createSession(PaymentDtos.CreateSessionRequest request) {
        Reservation reservation = reservationRepository.findById(request.reservationId()).orElseThrow(() -> new NotFoundException("예약을 찾을 수 없습니다: " + request.reservationId()));
        if ("고객취소".equals(reservation.getStatus()) || "진행완료".equals(reservation.getStatus())) throw new BadRequestException("현재 상태에서는 결제할 수 없습니다.");
        Payment existing = paymentRepository.findTopByReservationIdOrderByCreatedAtDesc(request.reservationId()).orElse(null);
        if (existing != null && !"결제실패".equals(existing.getStatus())) return toPaymentResponse(existing);
        Product product = productRepository.findById(reservation.getProductId()).orElseThrow(() -> new NotFoundException("상품을 찾을 수 없습니다: " + reservation.getProductId()));
        int amount = calculateAmount(product, reservation);
        MockPaymentDtos.Session session = mockGateway.createSession(amount, product.getName());
        Payment payment = Payment.created(reservation.getReservationId(), session.id(), session.clientId(), product.getName(), amount);
        payment.applySession(session.clientId(), session.supplyAmount(), session.vat(), session.taxFreeAmount(), session.taxationType(), session.tradeOpt());
        return toPaymentResponse(paymentRepository.save(payment));
    }

    @Transactional
    public PaymentDtos.PaymentResponse capture(Long paymentId, PaymentDtos.CaptureRequest request) {
        Payment payment = getPaymentEntity(paymentId);
        if (!payment.getSessionId().equals(request.sessionId())) throw new BadRequestException("결제 세션 ID가 결제 기록과 일치하지 않습니다.");
        if ("결제완료".equals(payment.getStatus()) || "환불완료".equals(payment.getStatus())) return toPaymentResponse(payment);
        payment.beginCapture(request.payerId());
        MockPaymentDtos.Capture capture = mockGateway.capture(payment.getSessionId());
        if (capture == null) payment.failed("MOCK_SESSION_NOT_FOUND", "모의 결제 세션을 찾을 수 없습니다.");
        else if ("captured".equals(capture.status())) payment.captured(capture.outcome().code(), capture.outcome().message());
        else payment.failed("PAYMENT_FAILED", "모의 결제 승인에 실패했습니다.");
        return toPaymentResponse(paymentRepository.save(payment));
    }

    @Transactional(readOnly = true)
    public PaymentDtos.PaymentResponse getPayment(Long paymentId) { return toPaymentResponse(getPaymentEntity(paymentId)); }

    @Transactional(readOnly = true)
    public List<PaymentDtos.RefundResponse> getRefunds(Long paymentId) {
        getPaymentEntity(paymentId);
        return refundRepository.findByPaymentIdOrderByRequestedAtDesc(paymentId).stream().map(this::toRefundResponse).toList();
    }

    @Transactional(readOnly = true)
    public PaymentDtos.RefundSummaryResponse getRefundSummary(Long paymentId) {
        Payment payment = getPaymentEntity(paymentId);
        int refunded = refundRepository.findByPaymentIdOrderByRequestedAtDesc(paymentId).stream().filter(r -> "완료".equals(r.getStatus())).mapToInt(PaymentRefund::getAmount).sum();
        int refundable = Math.max(0, payment.getAmount() - refunded);
        return new PaymentDtos.RefundSummaryResponse(paymentId, payment.getAmount(), refunded, refundable, refundable == 0 ? "환불완료" : "환불가능");
    }

    @Transactional
    public PaymentDtos.RefundResponse refund(Long paymentId, PaymentDtos.RefundRequest request) {
        Payment payment = getPaymentEntity(paymentId);
        if (!"결제완료".equals(payment.getStatus())) throw new BadRequestException("결제완료 상태에서만 환불할 수 있습니다.");
        int refunded = refundRepository.findByPaymentIdOrderByRequestedAtDesc(paymentId).stream().filter(r -> "완료".equals(r.getStatus())).mapToInt(PaymentRefund::getAmount).sum();
        int refundableAmount = payment.getAmount() - refunded;
        int refundAmount = request.amount() == null ? refundableAmount : request.amount();
        if (refundAmount <= 0 || refundAmount > refundableAmount) throw new BadRequestException("환불 가능 금액을 초과했습니다.");
        int taxFree = request.taxFreeAmount() == null ? proportionalTax(payment.getTaxFreeAmount(), refundAmount, payment.getAmount()) : request.taxFreeAmount();
        int vat = request.vat() == null ? proportionalTax(payment.getVat(), refundAmount, payment.getAmount()) : request.vat();
        if (taxFree + vat > refundAmount) throw new BadRequestException("환불 세금 구성 금액이 환불 금액보다 큽니다.");
        PaymentRefund refund = refundRepository.save(PaymentRefund.processing(paymentId, "mock-refund-key-" + UUID.randomUUID(), refundAmount, vat, taxFree, request.reason()));
        MockPaymentDtos.Refund result = mockGateway.createRefund(payment.getSessionId(), refundAmount, taxFree, vat, request.reason());
        if (result == null) refund.failed("MOCK_SESSION_NOT_FOUND", "모의 결제 세션을 찾을 수 없습니다.");
        else { refund.completed(result.id(), result.amount(), result.vat(), result.taxFreeAmount(), result.fee()); if (refundableAmount == refundAmount) payment.refunded(); paymentRepository.save(payment); }
        return toRefundResponse(refundRepository.save(refund));
    }

    @Transactional
    public PaymentDtos.RefundResponse refundFull(Long paymentId, String reason) { return refund(paymentId, new PaymentDtos.RefundRequest(null, null, null, reason)); }
    public Payment findPaymentForReservation(Long reservationId) { return paymentRepository.findTopByReservationIdOrderByCreatedAtDesc(reservationId).orElse(null); }

    private int calculateAmount(Product product, Reservation reservation) {
        if ("질문제".equals(product.getProductType())) { if (reservation.getQuestionCount() == null || reservation.getQuestionCount() <= 0) throw new BadRequestException("질문제 예약의 질문 수가 없습니다."); return Math.multiplyExact(product.getUnitPrice(), reservation.getQuestionCount()); }
        if (reservation.getProductOptionId() != null) { ProductOption option = productOptionRepository.findById(reservation.getProductOptionId()).orElseThrow(() -> new NotFoundException("상담 시간 옵션을 찾을 수 없습니다.")); return option.getUnitPrice(); }
        return product.getUnitPrice();
    }
    private int proportionalTax(Integer tax, int refundAmount, int originalAmount) { if (tax == null || tax == 0) return 0; return BigDecimal.valueOf(tax).multiply(BigDecimal.valueOf(refundAmount)).divide(BigDecimal.valueOf(originalAmount), 0, RoundingMode.HALF_UP).intValue(); }
    private Payment getPaymentEntity(Long paymentId) { return paymentRepository.findById(paymentId).orElseThrow(() -> new NotFoundException("결제를 찾을 수 없습니다: " + paymentId)); }
    private PaymentDtos.PaymentResponse toPaymentResponse(Payment p) { return new PaymentDtos.PaymentResponse(p.getPaymentId(), p.getReservationId(), p.getSessionId(), p.getClientId(), p.getPayerId(), p.getProductNameSnapshot(), p.getAmount(), p.getSupplyAmount(), p.getVat(), p.getTaxFreeAmount(), p.getTaxationType(), p.getTradeOpt(), p.getStatus(), p.getOutcomeCode(), p.getOutcomeMessage(), p.getCapturedAt()); }
    private PaymentDtos.RefundResponse toRefundResponse(PaymentRefund r) { return new PaymentDtos.RefundResponse(r.getRefundId(), r.getPaymentId(), r.getProviderRefundId(), r.getAmount(), r.getVat(), r.getTaxFreeAmount(), r.getFee(), r.getReason(), r.getStatus(), r.getFailureCode(), r.getFailureMessage(), r.getRequestedAt(), r.getCompletedAt()); }
}
