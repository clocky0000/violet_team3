package com.violet.backend.reservation;

import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/api/reservations")
public class ReservationController {
    private final ReservationService reservationService;

    public ReservationController(ReservationService reservationService) {
        this.reservationService = reservationService;
    }

    @PostMapping("/{reservationId}/reject")
    public ReservationRejectResponse reject(@PathVariable Long reservationId,
                                             @RequestHeader(value = "X-Seller-Id", required = false) Long sellerId,
                                             @Valid @RequestBody RejectReservationRequest request) {
        if (sellerId == null) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "셀러 인증이 필요합니다.");
        }
        return reservationService.reject(reservationId, sellerId, request);
    }
}
