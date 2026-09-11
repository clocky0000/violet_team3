package com.violet.backend.reservation;

import com.violet.backend.common.NotFoundException;
import com.violet.backend.reservation.domain.Reservation;
import com.violet.backend.reservation.repository.ReservationRepository;
import org.springframework.stereotype.Service;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.HexFormat;

@Service
public class ReservationAccessService {
    private final ReservationRepository reservations;

    public ReservationAccessService(ReservationRepository reservations) {
        this.reservations = reservations;
    }

    public Reservation require(String orderCode, String token) {
        return reservations.findByOrderCodeAndAccessTokenHash(orderCode, hash(token))
                .orElseThrow(this::notFound);
    }

    public Reservation require(Long reservationId, String token) {
        verify(reservationId, token);
        return reservations.findById(reservationId).orElseThrow(this::notFound);
    }

    public void verify(Long reservationId, String token) {
        if (!reservations.existsByReservationIdAndAccessTokenHash(reservationId, hash(token))) throw notFound();
    }

    public Long requireId(String orderCode, String token) {
        return reservations.findIdByOrderCodeAndAccessTokenHash(orderCode, hash(token))
                .orElseThrow(this::notFound);
    }

    public String hash(String token) {
        if (token == null || token.isBlank()) throw notFound();
        try {
            return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256")
                    .digest(token.getBytes(StandardCharsets.UTF_8)));
        } catch (Exception ex) {
            throw new IllegalStateException("예약 접근 토큰을 처리하지 못했습니다.", ex);
        }
    }

    private NotFoundException notFound() {
        return new NotFoundException("예약을 찾을 수 없습니다.");
    }
}
