package com.violet.backend.reservation;

import com.violet.backend.common.BadRequestException;
import com.violet.backend.common.NotFoundException;
import com.violet.backend.notification.NotificationService;
import com.violet.backend.notification.domain.Notification;
import com.violet.backend.notification.repository.NotificationRepository;
import com.violet.backend.payment.domain.Payment;
import com.violet.backend.payment.dto.PaymentDtos;
import com.violet.backend.payment.repository.PaymentRepository;
import com.violet.backend.payment.service.PaymentService;
import com.violet.backend.publicapi.PublicDtos;
import com.violet.backend.reservation.domain.Product;
import com.violet.backend.reservation.domain.Reservation;
import com.violet.backend.reservation.domain.ReservationChangeRequest;
import com.violet.backend.reservation.repository.ProductRepository;
import com.violet.backend.reservation.repository.ReservationChangeRequestRepository;
import com.violet.backend.reservation.repository.ReservationRepository;
import com.violet.backend.seller.domain.Holiday;
import com.violet.backend.seller.domain.WeeklySchedule;
import com.violet.backend.seller.repository.HolidayRepository;
import com.violet.backend.seller.repository.WeeklyScheduleRepository;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;

@Service
public class SellerReservationService {
    private final ReservationRepository reservations;
    private final ReservationChangeRequestRepository changes;
    private final ProductRepository products;
    private final WeeklyScheduleRepository schedules;
    private final HolidayRepository holidays;
    private final PaymentRepository payments;
    private final PaymentService paymentService;
    private final CustomerReservationService customerReservations;
    private final NotificationService notifications;
    private final NotificationRepository notificationRepository;
    private final AvailabilityService availability;
    private final boolean requirePayment;

    @Autowired
    public SellerReservationService(ReservationRepository reservations, ReservationChangeRequestRepository changes,
                                    ProductRepository products, WeeklyScheduleRepository schedules, HolidayRepository holidays,
                                    PaymentRepository payments, CustomerReservationService customerReservations,
                                    PaymentService paymentService,
                                    NotificationService notifications,
                                    NotificationRepository notificationRepository,
                                    AvailabilityService availability,
                                    @Value("${reservation.require-payment-for-approval:true}") boolean requirePayment) {
        this.reservations = reservations;
        this.changes = changes;
        this.products = products;
        this.schedules = schedules;
        this.holidays = holidays;
        this.payments = payments;
        this.paymentService = paymentService;
        this.customerReservations = customerReservations;
        this.notifications = notifications;
        this.notificationRepository = notificationRepository;
        this.availability = availability;
        this.requirePayment = requirePayment;
    }

    public SellerReservationService(ReservationRepository reservations, ReservationChangeRequestRepository changes,
                                    ProductRepository products, WeeklyScheduleRepository schedules, HolidayRepository holidays,
                                    PaymentRepository payments, CustomerReservationService customerReservations,
                                    PaymentService paymentService, NotificationService notifications,
                                    NotificationRepository notificationRepository, boolean requirePayment) {
        this(reservations, changes, products, schedules, holidays, payments, customerReservations, paymentService,
                notifications, notificationRepository, null, requirePayment);
    }

    @Transactional(readOnly = true)
    public List<PublicDtos.ReservationView> timetable(Long sellerId, LocalDate from, LocalDate to, String status) {
        LocalDate start = from == null ? LocalDate.now() : from;
        LocalDate end = to == null ? start.plusDays(31) : to;
        if (end.isBefore(start) || end.isAfter(start.plusDays(366))) throw new BadRequestException("조회 기간은 1년 이내여야 합니다.");
        return reservations.findBySellerIdAndReservedDateBetweenOrderByReservedDateAscReservedTimeAsc(sellerId, start, end).stream()
                .filter(r -> visibleForSchedule(r.getStatus(), status))
                .filter(r -> "시간제".equals(r.getProductTypeSnapshot())
                        || (r.getProductTypeSnapshot() == null && products.findById(r.getProductId()).map(p -> "시간제".equals(p.getProductType())).orElse(false)))
                .map(customerReservations::toView).toList();
    }

    @Transactional(readOnly = true)
    public List<PublicDtos.ReservationView> questions(Long sellerId, LocalDate from, LocalDate to, String status) {
        LocalDate start = from == null ? LocalDate.now() : from;
        LocalDate end = to == null ? start.plusDays(31) : to;
        if (end.isBefore(start) || end.isAfter(start.plusDays(366))) throw new BadRequestException("조회 기간은 1년 이내여야 합니다.");
        return reservations.findBySellerIdAndReservedDateBetweenOrderByReservedDateAscReservedTimeAsc(sellerId, start, end).stream()
                .filter(r -> visibleForSchedule(r.getStatus(), status))
                .filter(r -> "질문제".equals(r.getProductTypeSnapshot())
                        || (r.getProductTypeSnapshot() == null && products.findById(r.getProductId()).map(p -> "질문제".equals(p.getProductType())).orElse(false)))
                .map(customerReservations::toView).toList();
    }

    private boolean visibleForSchedule(String reservationStatus, String requestedStatus) {
        if (requestedStatus != null && !requestedStatus.isBlank()) return requestedStatus.equals(reservationStatus);
        return List.of("승인대기", "예약확정", "진행완료").contains(reservationStatus);
    }

    @Transactional(readOnly = true)
    public SellerInboxDtos.ApplicationPage applications(Long sellerId, String status, String productType,
                                                         int page, int size) {
        String normalizedStatus = status == null || status.isBlank() ? "승인대기" : status;
        if (!List.of("결제대기", "승인대기", "예약확정", "거절", "고객취소", "진행완료").contains(normalizedStatus)) {
            throw new BadRequestException("지원하지 않는 예약 상태입니다.");
        }
        if (productType != null && !productType.isBlank() && !List.of("시간제", "질문제").contains(productType)) {
            throw new BadRequestException("상품 유형은 시간제 또는 질문제입니다.");
        }
        if (page < 0 || size < 1 || size > 100) throw new BadRequestException("페이지 크기는 1부터 100까지입니다.");
        Page<Reservation> result = reservations.findApplications(
                sellerId, normalizedStatus,
                productType == null || productType.isBlank() ? null : productType,
                PageRequest.of(page, size));
        List<SellerInboxDtos.ApplicationItem> items = result.getContent().stream().map(reservation -> {
            Product product = reservation.getProductId() == null
                    ? null : products.findById(reservation.getProductId()).orElse(null);
            return new SellerInboxDtos.ApplicationItem(
                    reservation.getReservationId(), reservation.getStatus(), statusLabel(reservation.getStatus()),
                    reservation.getProductTypeSnapshot() != null ? reservation.getProductTypeSnapshot() : product == null ? null : product.getProductType(),
                    reservation.getProductNameSnapshot() != null ? reservation.getProductNameSnapshot() : product == null ? null : product.getName(),
                    reservation.getReservedDate(), reservation.getReservedTime(), reservation.getDurationMin(),
                    reservation.getQuestionCount(), reservation.getContactMethod(), reservation.getRequestedAt());
        }).toList();
        return new SellerInboxDtos.ApplicationPage(items, result.getNumber(), result.getSize(),
                result.getTotalElements(), result.getTotalPages());
    }

    @Transactional(readOnly = true)
    public SellerInboxDtos.RequestSummary requestSummary(Long sellerId) {
        return new SellerInboxDtos.RequestSummary(
                reservations.countBySellerIdAndStatus(sellerId, "승인대기"),
                changes.countSellerRequests(sellerId, "취소", "요청"));
    }

    private String statusLabel(String status) {
        return switch (status) {
            case "결제대기" -> "결제 대기";
            case "승인대기" -> "승인 대기";
            case "예약확정" -> "예약 확정";
            case "거절" -> "예약 거절";
            case "고객취소" -> "고객 취소";
            case "진행완료" -> "진행 완료";
            default -> status;
        };
    }

    @Transactional(readOnly = true)
    public PublicDtos.ReservationView detail(Long sellerId, Long reservationId) { return customerReservations.toView(owner(sellerId, reservationId)); }

    @Transactional(readOnly = true)
    public List<Notification> notifications(Long sellerId, Long reservationId) {
        owner(sellerId, reservationId);
        return notificationRepository.findByReservationIdOrderByRequestedAtDesc(reservationId);
    }

    @Transactional
    public PublicDtos.ReservationView approve(Long sellerId, Long reservationId, String reason) {
        Reservation reservation = ownerForUpdate(sellerId, reservationId);
        if (requirePayment) {
            Payment payment = paymentService.findPaymentForReservationForUpdate(reservationId);
            if (payment == null || !"결제완료".equals(payment.getStatus())) throw new BadRequestException("결제완료 상태의 예약만 승인할 수 있습니다.");
            if (paymentService.hasPendingRefund(payment.getPaymentId())) {
                throw new BadRequestException("환불 처리 결과를 확인한 후 예약을 승인할 수 있습니다.");
            }
        }
        reservation.approve();
        notifications.approved(reservation);
        return customerReservations.toView(reservation);
    }

    @Transactional
    public PublicDtos.ReservationView reject(Long sellerId, Long reservationId, ReservationDtos.SellerRejectRequest request) {
        Reservation reservation = ownerForUpdate(sellerId, reservationId);
        if (!"승인대기".equals(reservation.getStatus())) throw new BadRequestException("승인 대기 예약만 거절할 수 있습니다.");
        Rejection rejection = rejection(request);
        PaymentDtos.RefundResponse refund = null;
        Payment payment = paymentService.findPaymentForReservation(reservationId);
        if (payment != null && "처리중".equals(payment.getStatus())) {
            throw new BadRequestException("결제 결과를 확인한 후 예약을 거절할 수 있습니다.");
        }
        if (payment != null && "결제완료".equals(payment.getStatus())) {
            refund = paymentService.refundFull(payment.getPaymentId(), "셀러 예약 거절: " + rejection.finalReason());
            if (!"완료".equals(refund.status())) throw new BadRequestException("자동 환불에 실패하여 예약을 거절하지 못했습니다.");
        }
        if ("LEGACY".equals(rejection.code())) {
            reservation.reject(rejection.finalReason());
        } else {
            reservation.reject(rejection.code(), rejection.message(), rejection.finalReason());
        }
        if (refund != null) {
            notifications.rejectedWithRefund(reservation, refund.amount(), rejection.finalReason());
        } else {
            notifications.rejected(reservation, rejection.finalReason());
        }
        return customerReservations.toView(reservation);
    }

    public PublicDtos.ReservationView reject(Long sellerId, Long reservationId, String reason) {
        return reject(sellerId, reservationId, new ReservationDtos.SellerRejectRequest(null, null, reason));
    }

    private Rejection rejection(ReservationDtos.SellerRejectRequest request) {
        if (request == null) throw new BadRequestException("거절 사유를 선택해 주세요.");
        String code = request.reasonCode() == null ? null : request.reasonCode().trim().toUpperCase();
        if (code == null || code.isBlank()) {
            String legacyReason = trimToNull(request.reason());
            if (legacyReason == null) throw new BadRequestException("거절 사유를 선택해 주세요.");
            return new Rejection("LEGACY", legacyReason, legacyReason);
        }
        String label = switch (code) {
            case "TIME_UNAVAILABLE" -> "해당 시간에 상담이 어려워요";
            case "CANNOT_PROCEED" -> "상담 진행이 어려워요";
            case "OTHER" -> "기타";
            default -> throw new BadRequestException("지원하지 않는 거절 사유입니다.");
        };
        String message = trimToNull(request.message());
        if ("OTHER".equals(code) && message == null) {
            throw new BadRequestException("기타 사유를 선택하면 고객에게 전달할 메시지를 입력해야 합니다.");
        }
        String customerMessage = message == null ? label : message;
        String finalReason = message == null || "OTHER".equals(code) ? customerMessage : label + " - " + message;
        return new Rejection(code, customerMessage, finalReason);
    }

    private String trimToNull(String value) {
        if (value == null || value.isBlank()) return null;
        return value.trim();
    }

    private record Rejection(String code, String message, String finalReason) {}

    @Transactional
    public PublicDtos.ReservationView complete(Long sellerId, Long reservationId) {
        Reservation reservation = ownerForUpdate(sellerId, reservationId);
        reservation.complete();
        return customerReservations.toView(reservation);
    }

    @Transactional(readOnly = true)
    public List<PublicDtos.ChangeRequest> changeRequests(Long sellerId) {
        return changes.findByStatusOrderByRequestedAtDesc("요청").stream()
                .filter(request -> belongsTo(sellerId, request.getReservationId()))
                .map(this::toChange).toList();
    }

    @Transactional(readOnly = true)
    public List<SellerCancellationDtos.RequestView> cancellationRequests(Long sellerId, String status) {
        List<ReservationChangeRequest> requests = status == null || status.isBlank()
                ? changes.findSellerRequests(sellerId, "취소")
                : changes.findSellerRequests(sellerId, "취소", status);
        return requests.stream()
                .map(this::toCancellationView)
                .toList();
    }

    @Transactional(readOnly = true)
    public SellerCancellationDtos.RequestView cancellationDetail(Long sellerId, Long changeRequestId) {
        ReservationChangeRequest request = changes.findById(changeRequestId)
                .orElseThrow(() -> new NotFoundException("취소 요청을 찾을 수 없습니다."));
        if (!"취소".equals(request.getRequestType())) throw new BadRequestException("취소 요청이 아닙니다.");
        owner(sellerId, request.getReservationId());
        return toCancellationView(request);
    }

    @Transactional
    public SellerCancellationDtos.DecisionResponse decideCancellation(Long sellerId, Long changeRequestId, String decision, String reason) {
        ReservationChangeRequest request = changes.findByIdForUpdate(changeRequestId)
                .orElseThrow(() -> new NotFoundException("취소 요청을 찾을 수 없습니다."));
        if (!"취소".equals(request.getRequestType())) throw new BadRequestException("취소 요청이 아닙니다.");
        Reservation reservation = ownerForUpdate(sellerId, request.getReservationId());
        if (!"요청".equals(request.getStatus())) throw new BadRequestException("이미 처리된 취소 요청입니다.");

        PaymentDtos.RefundResponse refund = null;
        if ("승인".equals(decision)) {
            refund = approveCancellation(request, reservation, reason);
        } else if ("거절".equals(decision)) {
            request.reject(reason == null ? "셀러가 취소 요청을 거절했습니다." : reason);
        } else {
            throw new BadRequestException("결정값은 승인 또는 거절이어야 합니다.");
        }
        return new SellerCancellationDtos.DecisionResponse(toCancellationView(request), customerReservations.toView(reservation), refund);
    }

    @Transactional
    public PublicDtos.ReservationView decideChange(Long sellerId, Long changeRequestId, String decision, String reason) {
        ReservationChangeRequest request = changes.findByIdForUpdate(changeRequestId)
                .orElseThrow(() -> new NotFoundException("변경 요청을 찾을 수 없습니다."));
        Reservation reservation = ownerForUpdate(sellerId, request.getReservationId());
        if (!"요청".equals(request.getStatus())) throw new BadRequestException("이미 처리된 변경 요청입니다.");
        if ("거절".equals(decision)) {
            request.reject(reason == null ? "셀러가 요청을 거절했습니다." : reason);
        } else if ("승인".equals(decision)) {
            if ("취소".equals(request.getRequestType())) {
                approveCancellation(request, reservation, reason);
            } else if ("시간변경".equals(request.getRequestType())) {
                validateChangedSlot(reservation, request.getRequestedDate(), request.getRequestedTime());
                reservation.changeSchedule(request.getRequestedDate(), request.getRequestedTime());
                request.approve(reason);
                notifications.changed(reservation);
            } else throw new BadRequestException("지원하지 않는 변경 요청 유형입니다.");
        } else throw new BadRequestException("결정값은 승인 또는 거절이어야 합니다.");
        return customerReservations.toView(reservation);
    }

    private PaymentDtos.RefundResponse approveCancellation(ReservationChangeRequest request, Reservation reservation, String reason) {
        String cancelReason = reason == null || reason.isBlank() ? "셀러가 고객 취소 요청을 승인했습니다." : reason;
        PaymentDtos.RefundResponse refund = null;
        Payment payment = paymentService.findPaymentForReservation(reservation.getReservationId());
        if (payment != null && "처리중".equals(payment.getStatus())) {
            throw new BadRequestException("결제 결과를 확인한 후 취소 요청을 처리할 수 있습니다.");
        }
        if (payment != null && "결제완료".equals(payment.getStatus())) {
            refund = paymentService.refundFull(payment.getPaymentId(), "고객 취소 승인: " + cancelReason);
            if (!"완료".equals(refund.status())) throw new BadRequestException("자동 환불에 실패하여 취소를 승인하지 못했습니다.");
        }
        reservation.cancel(cancelReason);
        request.approve(cancelReason);
        if (refund == null) notifications.cancelled(reservation);
        else notifications.cancelledWithRefund(reservation, refund.amount(), cancelReason);
        return refund;
    }

    private Reservation owner(Long sellerId, Long reservationId) {
        Reservation reservation = reservations.findById(reservationId).orElseThrow(() -> new NotFoundException("예약을 찾을 수 없습니다."));
        if (!sellerId.equals(reservation.getSellerId())) throw new BadRequestException("본인 예약만 처리할 수 있습니다.");
        return reservation;
    }

    private Reservation ownerForUpdate(Long sellerId, Long reservationId) {
        Reservation reservation = reservations.findByIdForUpdate(reservationId)
                .orElseThrow(() -> new NotFoundException("예약을 찾을 수 없습니다."));
        if (!sellerId.equals(reservation.getSellerId())) throw new BadRequestException("본인 예약만 처리할 수 있습니다.");
        return reservation;
    }

    private boolean belongsTo(Long sellerId, Long reservationId) {
        return reservations.findById(reservationId).map(r -> sellerId.equals(r.getSellerId())).orElse(false);
    }

    private void validateChangedSlot(Reservation reservation, LocalDate date, LocalTime time) {
        if (date == null || time == null) throw new BadRequestException("변경할 날짜와 시간이 필요합니다.");
        Product product = products.findById(reservation.getProductId()).orElseThrow(() -> new NotFoundException("상품을 찾을 수 없습니다."));
        if (!"시간제".equals(product.getProductType()) || reservation.getDurationMin() == null) throw new BadRequestException("질문제 예약은 시간 변경을 지원하지 않습니다.");
        if (availability != null) {
            availability.lockSeller(reservation.getSellerId());
            availability.requireBookable(reservation.getSellerId(), date, time, reservation.getDurationMin(),
                    reservation.getReservationId());
            return;
        }
        if (holidays.existsBySellerIdAndHolidayDateAndActiveTrue(reservation.getSellerId(), date)) {
            throw new BadRequestException("해당 날짜는 휴무일입니다.");
        }
        boolean within = schedules.findBySellerIdAndActiveTrueOrderByDayOfWeekAscStartTimeAsc(reservation.getSellerId()).stream()
                .filter(schedule -> schedule.getDayOfWeek() == (short) date.getDayOfWeek().getValue())
                .anyMatch(schedule -> !time.isBefore(schedule.getStartTime())
                        && !time.plusMinutes(reservation.getDurationMin()).isAfter(schedule.getEndTime()));
        if (!within) throw new BadRequestException("셀러 예약 가능 시간 밖입니다.");
    }

    private PublicDtos.ChangeRequest toChange(ReservationChangeRequest request) {
        return new PublicDtos.ChangeRequest(request.getId(), request.getRequestType(), request.getStatus(), request.getRequestedDate(), request.getRequestedTime(), request.getReason(), request.getResponseReason(), request.getRequestedAt());
    }

    private SellerCancellationDtos.RequestView toCancellationView(ReservationChangeRequest request) {
        Reservation reservation = reservations.findById(request.getReservationId())
                .orElseThrow(() -> new NotFoundException("예약을 찾을 수 없습니다."));
        Product product = reservation.getProductId() == null
                ? null : products.findById(reservation.getProductId()).orElse(null);
        Payment payment = payments.findTopByReservationIdOrderByCreatedAtDesc(reservation.getReservationId()).orElse(null);
        return new SellerCancellationDtos.RequestView(
                request.getId(), reservation.getReservationId(), request.getRequestType(), request.getStatus(), reservation.getStatus(),
                reservation.getCustomerName(), request.getRequestedAt(), request.getReceivedAt(), request.getReason(),
                reservation.getReservedDate(), reservation.getReservedTime(),
                reservation.getProductTypeSnapshot() != null ? reservation.getProductTypeSnapshot() : product == null ? null : product.getProductType(),
                reservation.getProductNameSnapshot() != null ? reservation.getProductNameSnapshot() : product == null ? null : product.getName(),
                reservation.getDurationMin(), reservation.getQuestionCount(), reservation.getContactMethod(),
                reservation.getContactValue(), reservation.getNotifyPhone(), payment == null ? null : payment.getPaymentId(),
                payment == null ? null : payment.getAmount(), reservation.getQuestionContents(), customerReservations.preAnswersForView(reservation),
                request.getResponseReason(), request.getRespondedAt());
    }
}
