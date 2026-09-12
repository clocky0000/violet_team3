package com.violet.backend.payment.service;

import com.violet.backend.common.BadRequestException;
import com.violet.backend.common.NotFoundException;
import com.violet.backend.customer.domain.Customer;
import com.violet.backend.customer.repository.CustomerRepository;
import com.violet.backend.payment.domain.Payment;
import com.violet.backend.payment.domain.PaymentRefund;
import com.violet.backend.payment.dto.PaymentDtos;
import com.violet.backend.payment.gateway.PaymentGateway;
import com.violet.backend.payment.gateway.PaymentGatewayDtos;
import com.violet.backend.payment.gateway.PaymentGatewayException;
import com.violet.backend.payment.gateway.PaymentGatewayRegistry;
import com.violet.backend.payment.gateway.PaymentProvider;
import com.violet.backend.payment.repository.PaymentRefundRepository;
import com.violet.backend.payment.repository.PaymentRepository;
import com.violet.backend.reservation.domain.Product;
import com.violet.backend.reservation.domain.ProductOption;
import com.violet.backend.reservation.domain.Reservation;
import com.violet.backend.reservation.ReservationAccessService;
import com.violet.backend.reservation.repository.ProductOptionRepository;
import com.violet.backend.reservation.repository.ProductRepository;
import com.violet.backend.reservation.repository.ReservationRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.TransactionDefinition;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;

import java.nio.charset.StandardCharsets;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Objects;
import java.util.UUID;
import java.util.function.ToIntFunction;

@Service
public class PaymentService {
    private static final Logger log = LoggerFactory.getLogger(PaymentService.class);

    private final PaymentRepository paymentRepository;
    private final PaymentRefundRepository refundRepository;
    private final ReservationRepository reservationRepository;
    private final CustomerRepository customerRepository;
    private final ProductRepository productRepository;
    private final ProductOptionRepository productOptionRepository;
    private final PaymentGatewayRegistry gateways;
    private final ReservationAccessService reservationAccess;
    private final TransactionTemplate refundTransactions;
    @Value("${reservation.payment-hold-minutes:15}")
    private long paymentHoldMinutes = 15;

    public PaymentService(PaymentRepository paymentRepository, PaymentRefundRepository refundRepository,
                          ReservationRepository reservationRepository, CustomerRepository customerRepository,
                          ProductRepository productRepository,
                          ProductOptionRepository productOptionRepository, PaymentGatewayRegistry gateways,
                          ReservationAccessService reservationAccess, PlatformTransactionManager transactionManager) {
        this.paymentRepository = paymentRepository;
        this.refundRepository = refundRepository;
        this.reservationRepository = reservationRepository;
        this.customerRepository = customerRepository;
        this.productRepository = productRepository;
        this.productOptionRepository = productOptionRepository;
        this.gateways = gateways;
        this.reservationAccess = reservationAccess;
        this.refundTransactions = new TransactionTemplate(transactionManager);
        this.refundTransactions.setPropagationBehavior(TransactionDefinition.PROPAGATION_REQUIRES_NEW);
    }

    @Transactional
    public PaymentDtos.PaymentResponse createSession(PaymentDtos.CreateSessionRequest request, String accessToken) {
        reservationAccess.verify(request.reservationId(), accessToken);
        Reservation reservation = reservationRepository.findByIdForUpdate(request.reservationId())
                .orElseThrow(() -> new NotFoundException("예약을 찾을 수 없습니다: " + request.reservationId()));
        if (!List.of("결제대기", "승인대기").contains(reservation.getStatus())) {
            throw new BadRequestException("결제 가능한 상태의 예약만 결제할 수 있습니다.");
        }
        if (reservation.isPaymentExpired(LocalDateTime.now())) {
            throw new BadRequestException("예약 결제 시간이 만료되었습니다. 예약 가능 시간을 다시 선택해 주세요.");
        }

        Payment existing = findPaymentForReservationForUpdate(request.reservationId());
        if (existing != null && !List.of("결제실패", "환불완료").contains(existing.getStatus())) {
            updateReservationAfterPayment(existing, reservation);
            applySavedCustomerPayer(existing, reservation);
            return toPaymentResponse(paymentRepository.save(existing));
        }

        Product product = productRepository.findById(reservation.getProductId())
                .orElseThrow(() -> new NotFoundException("상품을 찾을 수 없습니다: " + reservation.getProductId()));
        int amount = calculateAmount(product, reservation);
        String productName = reservation.getProductNameSnapshot() == null ? product.getName() : reservation.getProductNameSnapshot();
        reservation.renewPaymentDeadline(LocalDateTime.now().plusMinutes(paymentHoldMinutes));
        PaymentGateway paymentGateway = gateways.activeGateway();
        PaymentGatewayDtos.Session session = paymentGateway.createSession(amount, productName);
        validateSession(session, amount, paymentGateway.provider());

        Payment payment = Payment.created(reservation.getReservationId(), paymentGateway.provider(), session.id(),
                session.clientId(), productName, amount);
        payment.applySession(session.clientId(), session.supplyAmount(), session.vat(), session.taxFreeAmount(),
                session.taxationType(), session.tradeOpt());
        applySavedCustomerPayer(payment, reservation);
        return toPaymentResponse(paymentRepository.save(payment));
    }

    @Transactional
    public PaymentDtos.PaymentResponse capture(Long paymentId, PaymentDtos.CaptureRequest request, String accessToken) {
        Long reservationId = getReservationId(paymentId);
        reservationAccess.verify(reservationId, accessToken);
        Reservation reservation = reservationRepository.findByIdForUpdate(reservationId)
                .orElseThrow(() -> new NotFoundException("예약을 찾을 수 없습니다."));
        Payment payment = getPaymentEntityForUpdate(paymentId);
        if (!Objects.equals(payment.getReservationId(), reservation.getReservationId())) {
            throw new NotFoundException("결제를 찾을 수 없습니다.");
        }
        if (!List.of("결제대기", "승인대기").contains(reservation.getStatus())) {
            throw new BadRequestException("결제 가능한 상태의 예약만 결제를 승인할 수 있습니다.");
        }
        if (reservation.isPaymentExpired(LocalDateTime.now())) {
            throw new BadRequestException("예약 결제 시간이 만료되었습니다. 새 예약으로 다시 진행해 주세요.");
        }
        if (!payment.getSessionId().equals(request.sessionId())) {
            throw new BadRequestException("결제 세션 ID가 결제 기록과 일치하지 않습니다.");
        }
        if ("결제완료".equals(payment.getStatus()) || "환불완료".equals(payment.getStatus())) {
            updateReservationAfterPayment(payment, reservation);
            saveCapturedPayerForCustomer(payment, reservation);
            return toPaymentResponse(payment);
        }
        if ("결제실패".equals(payment.getStatus())) {
            throw new BadRequestException("실패한 결제는 다시 승인할 수 없습니다. 새 결제 세션을 만들어 주세요.");
        }

        PaymentGateway paymentGateway = gateways.gateway(payment.getProvider());
        if (payment.getProvider() == PaymentProvider.POINT3) {
            try {
                if (!preparePoint3Capture(payment, paymentGateway, request.payerId())) {
                    updateReservationAfterPayment(payment, reservation);
                    saveCapturedPayerForCustomer(payment, reservation);
                    return toPaymentResponse(paymentRepository.save(payment));
                }
            } catch (PaymentGatewayException ex) {
                if (ex.httpStatus() == 404) {
                    payment.failed(ex.code(), "P3 결제 세션을 찾을 수 없습니다. 새 결제를 시작해 주세요.");
                    return toPaymentResponse(paymentRepository.save(payment));
                }
                throw ex;
            }
        }

        payment.beginCapture();
        try {
            applyCaptureResult(payment, paymentGateway.capture(payment.getSessionId()));
        } catch (PaymentGatewayException ex) {
            if (ex.uncertain()) {
                payment.processing(ex.code(), "결제 승인 결과를 확인하는 중입니다.");
            } else {
                throw ex;
            }
        }
        updateReservationAfterPayment(payment, reservation);
        saveCapturedPayerForCustomer(payment, reservation);
        return toPaymentResponse(paymentRepository.save(payment));
    }

    @Transactional
    public PaymentDtos.PaymentResponse getPayment(Long paymentId, String accessToken) {
        Long reservationId = getReservationId(paymentId);
        reservationAccess.verify(reservationId, accessToken);
        Reservation reservation = reservationRepository.findByIdForUpdate(reservationId)
                .orElseThrow(() -> new NotFoundException("예약을 찾을 수 없습니다."));
        Payment payment = getPaymentEntityForUpdate(paymentId);
        if (payment.getProvider() == PaymentProvider.POINT3
                && List.of("생성", "처리중").contains(payment.getStatus())) {
            syncPaymentStatus(payment);
        }
        updateReservationAfterPayment(payment, reservation);
        saveCapturedPayerForCustomer(payment, reservation);
        return toPaymentResponse(paymentRepository.save(payment));
    }

    @Transactional
    public List<PaymentDtos.RefundResponse> getRefundsForSeller(Long paymentId, Long sellerId) {
        requireSellerOwner(getReservationId(paymentId), sellerId);
        Payment payment = getPaymentEntityForUpdate(paymentId);
        syncPendingRefund(payment);
        return refundRepository.findByPaymentIdOrderByRequestedAtDesc(paymentId).stream()
                .map(this::toRefundResponse).toList();
    }

    @Transactional
    public PaymentDtos.RefundSummaryResponse getRefundSummaryForSeller(Long paymentId, Long sellerId) {
        requireSellerOwner(getReservationId(paymentId), sellerId);
        Payment payment = getPaymentEntityForUpdate(paymentId);
        syncPendingRefund(payment);
        int refunded = refundRepository.findByPaymentIdOrderByRequestedAtDesc(paymentId).stream()
                .filter(r -> "완료".equals(r.getStatus()))
                .mapToInt(PaymentRefund::getAmount).sum();
        int refundable = Math.max(0, payment.getAmount() - refunded);
        return new PaymentDtos.RefundSummaryResponse(paymentId, payment.getAmount(), refunded, refundable,
                refundable == 0 ? "환불완료" : "환불가능");
    }

    public PaymentDtos.RefundResponse refundFull(Long paymentId, String reason) {
        return refundSafely(paymentId, null, new PaymentDtos.RefundRequest(null, null, null, reason), true);
    }

    @Transactional
    public PaymentDtos.RefundResponse refundForSeller(Long paymentId, Long sellerId, PaymentDtos.RefundRequest request) {
        Long reservationId = getReservationId(paymentId);
        Reservation reservation = reservationRepository.findByIdForUpdate(reservationId)
                .orElseThrow(() -> new NotFoundException("예약을 찾을 수 없습니다."));
        if (!Objects.equals(reservation.getSellerId(), sellerId)) throw new NotFoundException("결제를 찾을 수 없습니다.");
        return refundSafely(paymentId, sellerId, request, false);
    }

    public boolean hasPendingRefund(Long paymentId) {
        return refundRepository.findTopByPaymentIdAndStatusOrderByRequestedAtDesc(paymentId, "처리중").isPresent();
    }

    private PaymentDtos.RefundResponse refundSafely(Long paymentId, Long sellerId,
                                                     PaymentDtos.RefundRequest request, boolean fullRequest) {
        Payment snapshot = getPaymentEntity(paymentId);
        if (sellerId != null) requireSellerOwner(snapshot, sellerId);
        if ("환불완료".equals(snapshot.getStatus()) && fullRequest) return latestCompletedRefund(paymentId);
        if (!"결제완료".equals(snapshot.getStatus())) {
            throw new BadRequestException("결제완료 상태에서만 환불할 수 있습니다.");
        }

        PaymentGateway paymentGateway = gateways.gateway(snapshot.getProvider());
        PaymentGatewayDtos.RefundStatus providerStatus = resolveRefundStatus(snapshot, paymentGateway);
        RefundPreparation preparation = refundTransactions.execute(status ->
                prepareRefund(paymentId, sellerId, request, fullRequest, providerStatus));
        if (preparation == null) throw new IllegalStateException("환불 요청을 준비하지 못했습니다.");
        if (preparation.response() != null) return preparation.response();

        RefundCommand command = preparation.command();
        try {
            PaymentGatewayDtos.Refund result = paymentGateway.createRefund(command.sessionId(), command.idempotencyKey(),
                    command.amount(), command.taxFreeAmount(), command.vat(), command.reason());
            return refundTransactions.execute(status -> applyRefundResult(command, result));
        } catch (PaymentGatewayException ex) {
            if (ex.uncertain()) return reconcileUncertainRefund(command, paymentGateway);
            refundTransactions.execute(status -> markRefundFailed(command.refundId(), ex));
            throw ex;
        }
    }

    public Payment findPaymentForReservationForUpdate(Long reservationId) {
        return paymentRepository.findLatestPaymentId(reservationId)
                .map(this::getPaymentEntityForUpdate)
                .orElse(null);
    }

    public Payment findPaymentForReservation(Long reservationId) {
        Long paymentId = paymentRepository.findLatestPaymentId(reservationId).orElse(null);
        if (paymentId == null) return null;

        // 예약 취소/거절의 바깥 트랜잭션이 예약 행 잠금을 보유한 상태에서도
        // 결제 행 잠금을 별도 트랜잭션에서 획득·해제해, 뒤따르는 전액 환불과
        // 자기 교착 없이 P3의 실제 상태를 먼저 복구합니다. 결제 엔티티 조회도
        // 모두 안쪽에서 해야 바깥 영속성 컨텍스트에 stale 상태가 남지 않습니다.
        return refundTransactions.execute(status -> {
            Payment payment = getPaymentEntityForUpdate(paymentId);
            if (payment.getProvider() == PaymentProvider.POINT3
                    && List.of("생성", "처리중").contains(payment.getStatus())) {
                syncPaymentStatus(payment);
            }
            if ("결제완료".equals(payment.getStatus())) {
                Reservation reservation = reservationRepository.findById(payment.getReservationId())
                        .orElseThrow(() -> new NotFoundException("예약을 찾을 수 없습니다."));
                saveCapturedPayerForCustomer(payment, reservation);
            }
            return paymentRepository.save(payment);
        });
    }

    private void applySavedCustomerPayer(Payment payment, Reservation reservation) {
        if (payment.getProvider() != PaymentProvider.POINT3 || payment.getPayerId() != null) return;
        customerRepository.findById(reservation.getCustomerId())
                .map(Customer::getP3PayerId)
                .filter(payerId -> !payerId.isBlank())
                .ifPresent(payment::updatePayerId);
    }

    private void updateReservationAfterPayment(Payment payment, Reservation reservation) {
        if ("결제완료".equals(payment.getStatus())) reservation.paymentCompleted();
    }

    private void saveCapturedPayerForCustomer(Payment payment, Reservation reservation) {
        if (payment.getProvider() != PaymentProvider.POINT3
                || !"결제완료".equals(payment.getStatus())
                || payment.getPayerId() == null
                || payment.getPayerId().isBlank()) return;

        Customer customer = customerRepository.findById(reservation.getCustomerId())
                .orElseThrow(() -> new NotFoundException("고객을 찾을 수 없습니다."));
        if (customer.getP3PayerId() == null || customer.getP3PayerId().isBlank()) {
            customer.updateP3PayerId(payment.getPayerId());
            customerRepository.save(customer);
        } else if (!customer.getP3PayerId().equals(payment.getPayerId())) {
            log.warn("P3 payerId mismatch was not overwritten: customerId={}, paymentId={}",
                    reservation.getCustomerId(), payment.getPaymentId());
        }
    }

    private void applyCaptureResult(Payment payment, PaymentGatewayDtos.Capture capture) {
        if (capture == null || capture.status() == null) {
            payment.processing("PAYMENT_STATUS_UNKNOWN", "결제 승인 결과를 확인하는 중입니다.");
            return;
        }
        String code = capture.outcome() == null ? "PAYMENT_CAPTURED" : capture.outcome().code();
        String message = capture.outcome() == null ? "결제가 완료되었습니다." : capture.outcome().message();
        switch (capture.status()) {
            case "captured" -> payment.captured(code, message);
            case "expired" -> payment.failed("PAYMENT_CAPTURE_EXPIRED", "결제 승인 가능 시간이 만료되었습니다. 새 결제를 시작해 주세요.");
            case "failed" -> payment.failed(code == null ? "PAYMENT_FAILED" : code, message);
            case "processing" -> payment.processing(code == null ? "PAYMENT_PROCESSING" : code, message);
            default -> payment.processing("PAYMENT_NOT_FINAL", "결제가 아직 최종 상태가 아닙니다.");
        }
    }

    private boolean preparePoint3Capture(Payment payment, PaymentGateway paymentGateway, String suppliedPayerId) {
        PaymentGatewayDtos.Session session = paymentGateway.getSession(payment.getSessionId());
        if (session == null || session.status() == null) {
            payment.processing("PAYMENT_STATUS_UNKNOWN", "결제 세션 상태를 확인하는 중입니다.");
            return false;
        }
        validateStoredSession(payment, session);
        if ("failed".equals(session.status())) {
            payment.failed("PAYMENT_FAILED", "P3 결제가 실패했습니다.");
            return false;
        }
        if (!List.of("committed", "processing", "captured").contains(session.status())) {
            throw new BadRequestException("P3 결제창에서 결제를 확정한 뒤 승인 요청을 보내주세요.");
        }
        validateCallbackPayer(payment, session.payerId(), suppliedPayerId);
        return switch (session.status()) {
            case "committed", "processing" -> true;
            case "captured" -> {
                payment.captured("PAYMENT_CAPTURED", "P3 결제가 완료되었습니다.");
                yield false;
            }
            default -> false;
        };
    }

    private void validateCallbackPayer(Payment payment, String providerPayerId, String suppliedPayerId) {
        if (suppliedPayerId == null || suppliedPayerId.isBlank()) {
            throw new BadRequestException("P3 성공 콜백의 payerId가 없습니다. 결제 승인을 요청할 수 없습니다.");
        }
        if (providerPayerId == null || providerPayerId.isBlank()) {
            throw invalidProviderResponse("POINT3_PAYER_MISSING", "P3 결제 세션 응답에 payerId가 없습니다.");
        }
        if (!providerPayerId.equals(suppliedPayerId)) {
            throw new BadRequestException("P3 성공 콜백의 payerId가 결제 세션과 일치하지 않습니다.");
        }
        if (payment.getPayerId() != null && !payment.getPayerId().isBlank()
                && !payment.getPayerId().equals(providerPayerId)) {
            throw new BadRequestException("저장된 결제자와 P3가 확인한 결제자가 다릅니다. 새 결제 세션으로 다시 확인해 주세요.");
        }
        payment.updatePayerId(providerPayerId);
    }

    private void syncPaymentStatus(Payment payment) {
        PaymentGateway paymentGateway = gateways.gateway(payment.getProvider());
        boolean capturePreviouslyStarted = "처리중".equals(payment.getStatus());
        try {
            PaymentGatewayDtos.Session session = paymentGateway.getSession(payment.getSessionId());
            if (session == null || session.status() == null) return;
            validateStoredSession(payment, session);
            if (session.payerId() != null && !session.payerId().isBlank()) payment.updatePayerId(session.payerId());
            switch (session.status()) {
                case "captured" -> payment.captured("PAYMENT_CAPTURED", "P3 결제가 완료되었습니다.");
                case "failed" -> payment.failed("PAYMENT_FAILED", "P3 결제가 실패했습니다.");
                case "processing" -> {
                    if (capturePreviouslyStarted) {
                        applyCaptureResult(payment, paymentGateway.capture(payment.getSessionId()));
                    } else {
                        payment.processing("PAYMENT_PROCESSING", "P3 결제가 처리 중입니다.");
                    }
                }
                case "committed" -> {
                    if (capturePreviouslyStarted) {
                        applyCaptureResult(payment, paymentGateway.capture(payment.getSessionId()));
                    } else {
                        payment.waiting("PAYMENT_CAPTURE_READY", "P3 결제 승인을 요청할 수 있습니다.");
                    }
                }
                case "expired" -> payment.failed("PAYMENT_CAPTURE_EXPIRED", "결제 승인 가능 시간이 만료되었습니다.");
                case "created", "identified", "initiated" -> {
                    if (capturePreviouslyStarted) {
                        payment.processing("PAYMENT_STATUS_UNKNOWN", "이전에 요청한 결제 승인 결과를 확인하는 중입니다.");
                    } else {
                        payment.waiting("PAYMENT_CHECKOUT_PENDING", "P3 결제창 완료를 기다리고 있습니다.");
                    }
                }
                default -> payment.processing("PAYMENT_NOT_FINAL", "P3 결제가 아직 최종 상태가 아닙니다.");
            }
        } catch (PaymentGatewayException ex) {
            if (ex.httpStatus() == 404) {
                payment.failed(ex.code(), "P3 결제 세션을 찾을 수 없습니다. 새 결제를 시작해 주세요.");
            } else {
                // 생성/처리중 결제를 제공자에서 확인하지 못한 상태를 '미결제'로
                // 오판하면 자동 취소·거절이 실제 결제를 환불 없이 확정할 수 있습니다.
                throw ex;
            }
        }
    }

    private void syncPendingRefund(Payment payment) {
        if (refundRepository.findTopByPaymentIdAndStatusOrderByRequestedAtDesc(payment.getPaymentId(), "처리중").isEmpty()) return;
        PaymentGateway paymentGateway = gateways.gateway(payment.getProvider());
        try {
            syncRefundEntries(payment, resolveRefundStatus(payment, paymentGateway));
        } catch (PaymentGatewayException ex) {
            if (!ex.uncertain()) throw ex;
        }
    }

    private PaymentGatewayDtos.RefundStatus resolveRefundStatus(Payment payment, PaymentGateway paymentGateway) {
        PaymentGatewayDtos.RefundStatus status = paymentGateway.getRefundStatus(payment.getSessionId());
        boolean processing = status != null && status.safeRefunds().stream()
                .anyMatch(r -> "processing".equals(r.status()));
        return processing ? paymentGateway.resumeRefund(payment.getSessionId()) : status;
    }

    private void syncRefundEntries(Payment payment, PaymentGatewayDtos.RefundStatus status) {
        if (status == null) return;
        if (status.originalAmount() != null && !status.originalAmount().equals(payment.getAmount())) {
            throw new PaymentGatewayException("PAYMENT_AMOUNT_MISMATCH",
                    "결제 취소 상태의 원 결제 금액이 저장된 값과 일치하지 않습니다.", new IllegalStateException());
        }
        if (status.currency() != null && !"KRW".equals(status.currency())) {
            throw new PaymentGatewayException("PAYMENT_CURRENCY_MISMATCH",
                    "결제 취소 상태의 통화가 저장된 결제와 일치하지 않습니다.", new IllegalStateException());
        }
        if (!Objects.equals(payment.getClientId(), status.clientId())) {
            throw new PaymentGatewayException("POINT3_CLIENT_MISMATCH",
                    "결제 취소 상태의 clientId가 저장된 값과 일치하지 않습니다.", new IllegalStateException());
        }
        if (status.refundableAmount() != null
                && (status.refundableAmount() < 0 || status.refundableAmount() > payment.getAmount())) {
            throw new PaymentGatewayException("REFUNDABLE_AMOUNT_INVALID",
                    "결제 제공자의 환불 가능 금액이 올바르지 않습니다.", new IllegalStateException());
        }
        PaymentRefund pending = refundRepository.findTopByPaymentIdAndStatusOrderByRequestedAtDesc(
                payment.getPaymentId(), "처리중").orElse(null);
        for (PaymentGatewayDtos.RefundEntry entry : status.safeRefunds()) {
            validateRefundEntry(entry);
            PaymentRefund refund = refundRepository.findByProviderRefundId(entry.id()).orElse(null);
            if (refund != null && !Objects.equals(refund.getPaymentId(), payment.getPaymentId())) {
                throw new PaymentGatewayException("REFUND_SESSION_MISMATCH",
                        "결제 취소 항목이 다른 결제 기록에 연결되어 있습니다.", new IllegalStateException());
            }
            if (refund == null && pending != null && pending.getProviderRefundId() == null
                    && matches(pending, entry)) {
                refund = pending;
                pending = null;
            }
            if (refund == null && ("processing".equals(entry.status())
                    || "completed".equals(entry.status()) || "failed".equals(entry.status()))) {
                String reason = entry.reason() == null || entry.reason().isBlank()
                        ? "결제 제공자 상태 동기화" : entry.reason();
                refund = PaymentRefund.processing(payment.getPaymentId(), recoveredKey(entry.id()), entry.amount(),
                        zero(entry.vat()), zero(entry.taxFreeAmount()), reason);
                refund.processing(entry.id());
            }
            if (refund == null) continue;
            if ("완료".equals(refund.getStatus())) {
                if (!matches(refund, entry)) {
                    throw new PaymentGatewayException("REFUND_AMOUNT_MISMATCH",
                            "결제 취소 결과의 금액 구성이 저장된 요청과 일치하지 않습니다.", new IllegalStateException());
                }
                continue;
            }
            if ("completed".equals(entry.status())) {
                if (!matches(refund, entry)) {
                    throw new PaymentGatewayException("REFUND_AMOUNT_MISMATCH",
                            "결제 취소 결과의 금액 구성이 저장된 요청과 일치하지 않습니다.", new IllegalStateException());
                }
                refund.completed(entry.id(), entry.amount(), entry.vat(), entry.taxFreeAmount(), entry.fee());
            } else if ("failed".equals(entry.status())) {
                String code = entry.failure() == null ? "REFUND_FAILED" : entry.failure().code();
                String message = entry.failure() == null ? "결제 취소에 실패했습니다." : entry.failure().message();
                refund.failed(code, message);
            } else {
                refund.processing(entry.id());
            }
            refundRepository.save(refund);
        }
        boolean providerFullyRefunded = "fullyRefunded".equals(status.status())
                || Integer.valueOf(0).equals(status.refundableAmount());
        if (providerFullyRefunded) {
            int completedAmount = refundRepository.findByPaymentIdOrderByRequestedAtDesc(payment.getPaymentId()).stream()
                    .filter(item -> "완료".equals(item.getStatus()))
                    .mapToInt(PaymentRefund::getAmount)
                    .sum();
            if (completedAmount != payment.getAmount()) {
                throw new PaymentGatewayException("REFUND_HISTORY_INCOMPLETE",
                        "결제 제공자의 전액 취소 상태와 로컬 환불 내역이 일치하지 않습니다.", new IllegalStateException());
            }
            payment.refunded();
            paymentRepository.save(payment);
        }
    }

    private RefundPreparation prepareRefund(Long paymentId, Long sellerId, PaymentDtos.RefundRequest request,
                                             boolean fullRequest, PaymentGatewayDtos.RefundStatus providerStatus) {
        Payment payment = getPaymentEntityForUpdate(paymentId);
        if (sellerId != null) requireSellerOwner(payment, sellerId);
        syncRefundEntries(payment, providerStatus);
        if ("환불완료".equals(payment.getStatus())) {
            if (fullRequest) return RefundPreparation.done(latestCompletedRefund(paymentId));
            throw new BadRequestException("이미 전액 환불된 결제입니다.");
        }
        if (!"결제완료".equals(payment.getStatus())) {
            throw new BadRequestException("결제완료 상태에서만 환불할 수 있습니다.");
        }

        PaymentRefund pending = refundRepository.findTopByPaymentIdAndStatusOrderByRequestedAtDesc(paymentId, "처리중")
                .orElse(null);
        boolean providerProcessing = providerStatus != null && providerStatus.safeRefunds().stream()
                .anyMatch(entry -> "processing".equals(entry.status()));
        if (pending != null) {
            if (providerProcessing || pending.getProviderRefundId() != null) {
                return RefundPreparation.done(toRefundResponse(pending));
            }
            return RefundPreparation.call(command(payment, pending));
        }
        if (providerStatus != null && Boolean.FALSE.equals(providerStatus.canCreateRefund())) {
            throw new BadRequestException("현재 결제 제공자에서 새 환불 요청을 받을 수 없는 상태입니다.");
        }

        List<PaymentRefund> refunds = refundRepository.findByPaymentIdOrderByRequestedAtDesc(paymentId);
        int completedAmount = completedSum(refunds, PaymentRefund::getAmount);
        int completedTaxFree = completedSum(refunds, item -> zero(item.getTaxFreeAmount()));
        int completedVat = completedSum(refunds, item -> zero(item.getVat()));
        int localRefundable = Math.max(0, payment.getAmount() - completedAmount);
        int providerRefundable = providerStatus == null || providerStatus.refundableAmount() == null
                ? localRefundable : providerStatus.refundableAmount();
        int refundableAmount = Math.min(localRefundable, providerRefundable);
        int refundAmount = request.amount() == null ? refundableAmount : request.amount();
        if (refundAmount <= 0 || refundAmount > refundableAmount) {
            throw new BadRequestException("환불 가능 금액을 초과했습니다.");
        }

        int remainingTaxFree = Math.max(0, zero(payment.getTaxFreeAmount()) - completedTaxFree);
        int remainingVat = Math.max(0, zero(payment.getVat()) - completedVat);
        int taxFree = request.taxFreeAmount() == null
                ? allocateTax(remainingTaxFree, refundAmount, localRefundable) : request.taxFreeAmount();
        int vat = request.vat() == null
                ? allocateTax(remainingVat, refundAmount, localRefundable) : request.vat();
        if (request.taxFreeAmount() == null && request.vat() == null && taxFree + vat > refundAmount) {
            vat = Math.max(0, refundAmount - taxFree);
        }
        if (taxFree < 0 || vat < 0 || taxFree > remainingTaxFree || vat > remainingVat
                || taxFree + vat > refundAmount) {
            throw new BadRequestException("환불 세금 구성 금액이 환불 가능 범위를 벗어났습니다.");
        }

        PaymentRefund refund = refundRepository.saveAndFlush(PaymentRefund.processing(
                paymentId, "refund-" + UUID.randomUUID(), refundAmount, vat, taxFree, request.reason()));
        return RefundPreparation.call(command(payment, refund));
    }

    private PaymentDtos.RefundResponse applyRefundResult(RefundCommand command, PaymentGatewayDtos.Refund result) {
        Payment payment = getPaymentEntityForUpdate(command.paymentId());
        PaymentRefund refund = refundRepository.findById(command.refundId())
                .orElseThrow(() -> new NotFoundException("환불 요청을 찾을 수 없습니다: " + command.refundId()));
        if (validCompletedRefund(command, result)) {
            refund.completed(result.id(), result.amount(), result.vat(), result.taxFreeAmount(), result.fee());
            int refunded = refundRepository.findByPaymentIdOrderByRequestedAtDesc(payment.getPaymentId()).stream()
                    .filter(item -> "완료".equals(item.getStatus()) && !item.getRefundId().equals(refund.getRefundId()))
                    .mapToInt(PaymentRefund::getAmount).sum() + refund.getAmount();
            if (refunded >= payment.getAmount()) payment.refunded();
        } else if (result != null && "failed".equals(result.status())) {
            refund.failed("REFUND_FAILED", "결제 제공자에서 결제 취소를 완료하지 못했습니다.");
        } else {
            if (result != null && result.id() != null && !result.id().isBlank()) refund.processing(result.id());
            else refund.processing();
        }
        paymentRepository.save(payment);
        return toRefundResponse(refundRepository.save(refund));
    }

    private PaymentDtos.RefundResponse reconcileUncertainRefund(RefundCommand command, PaymentGateway paymentGateway) {
        PaymentGatewayDtos.RefundStatus providerStatus;
        try {
            providerStatus = resolveRefundStatus(getPaymentEntity(command.paymentId()), paymentGateway);
        } catch (PaymentGatewayException ignored) {
            return refundTransactions.execute(status -> refundResponse(command.refundId()));
        }
        return refundTransactions.execute(status -> {
            Payment payment = getPaymentEntityForUpdate(command.paymentId());
            syncRefundEntries(payment, providerStatus);
            return refundResponse(command.refundId());
        });
    }

    private PaymentDtos.RefundResponse markRefundFailed(Long refundId, PaymentGatewayException exception) {
        PaymentRefund refund = refundRepository.findById(refundId)
                .orElseThrow(() -> new NotFoundException("환불 요청을 찾을 수 없습니다: " + refundId));
        refund.failed(exception.code(), "결제 제공자에서 결제 취소 요청을 완료하지 못했습니다.");
        return toRefundResponse(refundRepository.save(refund));
    }

    private int calculateAmount(Product product, Reservation reservation) {
        if (reservation.getPriceSnapshot() != null) return reservation.getPriceSnapshot();
        if ("질문제".equals(product.getProductType())) {
            if (reservation.getQuestionCount() == null || reservation.getQuestionCount() <= 0) {
                throw new BadRequestException("질문제 예약의 질문 수가 없습니다.");
            }
            return Math.multiplyExact(product.getUnitPrice(), reservation.getQuestionCount());
        }
        if (reservation.getProductOptionId() != null) {
            ProductOption option = productOptionRepository.findById(reservation.getProductOptionId())
                    .orElseThrow(() -> new NotFoundException("상담 시간 옵션을 찾을 수 없습니다."));
            return option.getUnitPrice();
        }
        return product.getUnitPrice();
    }

    private void validateSession(PaymentGatewayDtos.Session session, int expectedAmount, PaymentProvider provider) {
        if (session == null || session.id() == null || session.id().isBlank()
                || session.status() == null || session.status().isBlank()
                || session.clientId() == null || session.clientId().isBlank()
                || session.productName() == null || session.productName().isBlank()) {
            throw invalidProviderResponse("PAYMENT_SESSION_INVALID", "결제 세션 응답에 필수 식별값이 없습니다.");
        }
        if (session.amount() == null || session.amount() != expectedAmount) {
            throw invalidProviderResponse("PAYMENT_AMOUNT_MISMATCH", "결제 세션 금액이 예약 결제 금액과 일치하지 않습니다.");
        }
        if (!List.of("created", "identified", "initiated", "committed", "processing", "captured", "failed")
                .contains(session.status())) {
            throw invalidProviderResponse("PAYMENT_STATUS_INVALID", "결제 세션 상태가 올바르지 않습니다.");
        }
        if (!"KRW".equals(session.currency())) {
            throw invalidProviderResponse("PAYMENT_CURRENCY_MISMATCH", "지원하지 않는 결제 통화입니다.");
        }
        if (session.supplyAmount() == null || session.taxFreeAmount() == null || session.vat() == null
                || session.supplyAmount() < 0 || session.taxFreeAmount() < 0 || session.vat() < 0
                || (long) session.supplyAmount() + session.taxFreeAmount() + session.vat() != expectedAmount) {
            throw invalidProviderResponse("PAYMENT_TAX_MISMATCH", "결제 세션의 세금 구성 금액이 총액과 일치하지 않습니다.");
        }
        if (session.tradeOpt() == null
                || !List.of("GENERAL", "BOOK_CULTURE", "PUBLIC_TRANSPORT").contains(session.tradeOpt())) {
            throw invalidProviderResponse("PAYMENT_TRADE_OPTION_INVALID", "결제 세션의 거래 유형이 올바르지 않습니다.");
        }
        if (session.taxationType() != null
                && !List.of("TAXABLE", "NON_TAXABLE").contains(session.taxationType())) {
            throw invalidProviderResponse("PAYMENT_TAXATION_TYPE_INVALID", "결제 세션의 과세 유형이 올바르지 않습니다.");
        }
        if (provider == PaymentProvider.MOCK && !session.id().startsWith("mock-session-")) {
            throw invalidProviderResponse("MOCK_SESSION_INVALID", "모의 결제 세션 식별값이 올바르지 않습니다.");
        }
    }

    private void validateStoredSession(Payment payment, PaymentGatewayDtos.Session session) {
        validateSession(session, payment.getAmount(), payment.getProvider());
        if (!Objects.equals(payment.getClientId(), session.clientId())) {
            throw new PaymentGatewayException("POINT3_CLIENT_MISMATCH",
                    "P3 결제 세션의 clientId가 저장된 값과 일치하지 않습니다.", new IllegalStateException());
        }
        if (!Objects.equals(payment.getProductNameSnapshot(), session.productName())) {
            throw new PaymentGatewayException(400, "POINT3_PRODUCT_MISMATCH",
                    "P3 결제 세션의 상품명이 저장된 값과 일치하지 않습니다.");
        }
    }

    private void requireSellerOwner(Payment payment, Long sellerId) {
        requireSellerOwner(payment.getReservationId(), sellerId);
    }

    private void requireSellerOwner(Long reservationId, Long sellerId) {
        Reservation reservation = reservationRepository.findById(reservationId)
                .orElseThrow(() -> new NotFoundException("예약을 찾을 수 없습니다: " + reservationId));
        if (sellerId == null || !Objects.equals(reservation.getSellerId(), sellerId)) {
            throw new NotFoundException("결제를 찾을 수 없습니다.");
        }
    }

    private PaymentDtos.RefundResponse latestCompletedRefund(Long paymentId) {
        return refundRepository.findByPaymentIdOrderByRequestedAtDesc(paymentId).stream()
                .filter(refund -> "완료".equals(refund.getStatus()))
                .findFirst()
                .map(this::toRefundResponse)
                .orElseThrow(() -> new NotFoundException("완료된 환불 내역을 찾을 수 없습니다."));
    }

    private RefundCommand command(Payment payment, PaymentRefund refund) {
        return new RefundCommand(refund.getRefundId(), payment.getPaymentId(), payment.getSessionId(), payment.getClientId(),
                refund.getIdempotencyKey(), refund.getAmount(), zero(refund.getTaxFreeAmount()),
                zero(refund.getVat()), refund.getReason());
    }

    private boolean matches(PaymentRefund refund, PaymentGatewayDtos.RefundEntry entry) {
        return Objects.equals(refund.getAmount(), entry.amount())
                && zero(refund.getTaxFreeAmount()) == zero(entry.taxFreeAmount())
                && zero(refund.getVat()) == zero(entry.vat());
    }

    private void validateRefundEntry(PaymentGatewayDtos.RefundEntry entry) {
        if (entry == null || entry.id() == null || entry.id().isBlank()
                || entry.status() == null || !List.of("processing", "completed", "failed").contains(entry.status())
                || entry.amount() == null || entry.amount() <= 0
                || !"KRW".equals(entry.currency())
                || entry.taxFreeAmount() == null || entry.taxFreeAmount() < 0
                || entry.vat() == null || entry.vat() < 0
                || (long) entry.taxFreeAmount() + entry.vat() > entry.amount()
                || entry.fee() == null
                || entry.reason() == null || entry.reason().isBlank()
                || entry.createdAt() == null || entry.createdAt().isBlank()
                || entry.updatedAt() == null || entry.updatedAt().isBlank()
                || ("failed".equals(entry.status()) && (entry.failure() == null
                || entry.failure().code() == null || entry.failure().code().isBlank()
                || entry.failure().message() == null || entry.failure().message().isBlank()))) {
            throw invalidProviderResponse("REFUND_ENTRY_INVALID", "결제 제공자의 환불 항목 응답이 올바르지 않습니다.");
        }
    }

    private String recoveredKey(String providerRefundId) {
        UUID stableId = UUID.nameUUIDFromBytes(providerRefundId.getBytes(StandardCharsets.UTF_8));
        return "provider-refund-" + stableId;
    }

    private int completedSum(List<PaymentRefund> refunds, ToIntFunction<PaymentRefund> value) {
        return refunds.stream()
                .filter(refund -> "완료".equals(refund.getStatus()))
                .mapToInt(value)
                .sum();
    }

    private int allocateTax(int remainingComponent, int refundAmount, int refundableAmount) {
        if (remainingComponent <= 0 || refundAmount <= 0 || refundableAmount <= 0) return 0;
        if (refundAmount == refundableAmount) return remainingComponent;
        long rounded = ((long) remainingComponent * refundAmount + refundableAmount / 2L) / refundableAmount;
        return (int) Math.min(remainingComponent, rounded);
    }

    private int zero(Integer value) {
        return value == null ? 0 : value;
    }

    private boolean validCompletedRefund(RefundCommand command, PaymentGatewayDtos.Refund result) {
        if (result == null || !"completed".equals(result.status())) return false;
        if (result.id() == null || result.id().isBlank()
                || !Objects.equals(command.sessionId(), result.paymentSessionId())
                || !Objects.equals(command.clientId(), result.clientId())
                || !Objects.equals(command.amount(), result.amount())
                || result.taxFreeAmount() == null || command.taxFreeAmount() != result.taxFreeAmount()
                || result.vat() == null || command.vat() != result.vat()
                || !"KRW".equals(result.currency())) {
            throw invalidProviderResponse("REFUND_RESULT_MISMATCH", "결제 취소 결과가 저장된 요청과 일치하지 않습니다.");
        }
        return true;
    }

    private PaymentDtos.RefundResponse refundResponse(Long refundId) {
        return refundRepository.findById(refundId)
                .map(this::toRefundResponse)
                .orElseThrow(() -> new NotFoundException("환불 요청을 찾을 수 없습니다: " + refundId));
    }

    private PaymentGatewayException invalidProviderResponse(String code, String message) {
        return new PaymentGatewayException(code, message, new IllegalStateException(message));
    }

    private Payment getPaymentEntity(Long paymentId) {
        return paymentRepository.findById(paymentId)
                .orElseThrow(() -> new NotFoundException("결제를 찾을 수 없습니다: " + paymentId));
    }

    private Long getReservationId(Long paymentId) {
        return paymentRepository.findReservationIdByPaymentId(paymentId)
                .orElseThrow(() -> new NotFoundException("결제를 찾을 수 없습니다: " + paymentId));
    }

    private Payment getPaymentEntityForUpdate(Long paymentId) {
        return paymentRepository.findByIdForUpdate(paymentId)
                .orElseThrow(() -> new NotFoundException("결제를 찾을 수 없습니다: " + paymentId));
    }

    private PaymentDtos.PaymentResponse toPaymentResponse(Payment p) {
        return new PaymentDtos.PaymentResponse(p.getPaymentId(), p.getReservationId(), p.getProvider().apiValue(),
                p.getProvider() == PaymentProvider.POINT3, p.getSessionId(), p.getClientId(),
                p.getPayerId(), p.getProductNameSnapshot(), p.getAmount(), p.getSupplyAmount(), p.getVat(),
                p.getTaxFreeAmount(), p.getTaxationType(), p.getTradeOpt(), p.getStatus(), p.getOutcomeCode(),
                p.getOutcomeMessage(), p.getCapturedAt());
    }

    private PaymentDtos.RefundResponse toRefundResponse(PaymentRefund r) {
        return new PaymentDtos.RefundResponse(r.getRefundId(), r.getPaymentId(), r.getProviderRefundId(), r.getAmount(),
                r.getVat(), r.getTaxFreeAmount(), r.getFee(), r.getReason(), r.getStatus(), r.getFailureCode(),
                r.getFailureMessage(), r.getRequestedAt(), r.getCompletedAt());
    }

    private record RefundCommand(Long refundId, Long paymentId, String sessionId, String clientId,
                                 String idempotencyKey,
                                 int amount, int taxFreeAmount, int vat, String reason) {}

    private record RefundPreparation(RefundCommand command, PaymentDtos.RefundResponse response) {
        private static RefundPreparation call(RefundCommand command) {
            return new RefundPreparation(command, null);
        }

        private static RefundPreparation done(PaymentDtos.RefundResponse response) {
            return new RefundPreparation(null, response);
        }
    }
}
