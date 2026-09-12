package com.violet.backend.reservation;

import com.violet.backend.auth.SellerPrincipal;
import com.violet.backend.publicapi.PublicDtos;
import com.violet.backend.notification.domain.Notification;
import jakarta.validation.Valid;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.List;

@RestController
@RequestMapping("/api/seller/me")
public class SellerReservationController {
    private final SellerReservationService service;

    public SellerReservationController(SellerReservationService service) { this.service = service; }
    private Long sellerId() { return ((SellerPrincipal) SecurityContextHolder.getContext().getAuthentication().getPrincipal()).sellerId(); }

    @GetMapping("/timetable")
    public List<PublicDtos.ReservationView> timetable(@RequestParam(required = false) LocalDate from, @RequestParam(required = false) LocalDate to, @RequestParam(required = false) String status) { return service.timetable(sellerId(), from, to, status); }
    @GetMapping("/questions")
    public List<PublicDtos.ReservationView> questions(@RequestParam(required = false) LocalDate from, @RequestParam(required = false) LocalDate to, @RequestParam(required = false) String status) { return service.questions(sellerId(), from, to, status); }
    @GetMapping("/reservations/{reservationId}")
    public PublicDtos.ReservationView detail(@PathVariable Long reservationId) { return service.detail(sellerId(), reservationId); }
    @GetMapping("/reservation-applications")
    public SellerInboxDtos.ApplicationPage applications(
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String productType,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return service.applications(sellerId(), status, productType, page, size);
    }
    @GetMapping("/request-summary")
    public SellerInboxDtos.RequestSummary requestSummary() { return service.requestSummary(sellerId()); }
    @GetMapping("/reservations/{reservationId}/notifications")
    public List<Notification> notifications(@PathVariable Long reservationId) { return service.notifications(sellerId(), reservationId); }
    @PostMapping("/reservations/{reservationId}/approve")
    public PublicDtos.ReservationView approve(@PathVariable Long reservationId, @Valid @RequestBody com.violet.backend.reservation.ReservationDtos.SellerDecision request) { return service.approve(sellerId(), reservationId, request.reason()); }
    @PostMapping("/reservations/{reservationId}/reject")
    public PublicDtos.ReservationView reject(@PathVariable Long reservationId, @Valid @RequestBody ReservationDtos.SellerRejectRequest request) { return service.reject(sellerId(), reservationId, request); }
    @PostMapping("/reservations/{reservationId}/complete")
    public PublicDtos.ReservationView complete(@PathVariable Long reservationId) { return service.complete(sellerId(), reservationId); }
    @GetMapping("/change-requests")
    public List<PublicDtos.ChangeRequest> changeRequests() { return service.changeRequests(sellerId()); }
    @PostMapping("/change-requests/{changeRequestId}/decision")
    public PublicDtos.ReservationView decide(@PathVariable Long changeRequestId, @Valid @RequestBody ReservationDtos.RequestDecision request) { return service.decideChange(sellerId(), changeRequestId, request.decision(), request.reason()); }
    @GetMapping("/cancellation-requests")
    public List<SellerCancellationDtos.RequestView> cancellationRequests(@RequestParam(required = false) String status) {
        return service.cancellationRequests(sellerId(), status);
    }
    @GetMapping("/cancellation-requests/{changeRequestId}")
    public SellerCancellationDtos.RequestView cancellationDetail(@PathVariable Long changeRequestId) {
        return service.cancellationDetail(sellerId(), changeRequestId);
    }
    @PostMapping("/cancellation-requests/{changeRequestId}/decision")
    public SellerCancellationDtos.DecisionResponse decideCancellation(
            @PathVariable Long changeRequestId,
            @Valid @RequestBody ReservationDtos.RequestDecision request) {
        return service.decideCancellation(sellerId(), changeRequestId, request.decision(), request.reason());
    }
}
