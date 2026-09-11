package com.violet.backend.reservation;

import com.violet.backend.auth.SellerPrincipal;
import jakarta.validation.Valid;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/reservations")
public class ReservationController {
    private final ReservationService reservationService;

    public ReservationController(ReservationService reservationService) {
        this.reservationService = reservationService;
    }

    @PostMapping("/{reservationId}/reject")
    public ReservationRejectResponse reject(@PathVariable Long reservationId,
                                             @Valid @RequestBody RejectReservationRequest request) {
        SellerPrincipal principal = (SellerPrincipal) SecurityContextHolder.getContext()
                .getAuthentication().getPrincipal();
        return reservationService.reject(reservationId, principal.sellerId(), request);
    }
}
