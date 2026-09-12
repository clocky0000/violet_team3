package com.violet.backend.reservation;

import com.violet.backend.common.NotFoundException;
import com.violet.backend.config.AppProperties;
import com.violet.backend.reservation.domain.Reservation;
import com.violet.backend.reservation.repository.ReservationRepository;
import org.springframework.stereotype.Service;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.HexFormat;

@Service
public class ReservationAccessService {
    private final ReservationRepository reservations;
    private final AppProperties app;

    public ReservationAccessService(ReservationRepository reservations, AppProperties app) {
        this.reservations = reservations;
        this.app = app;
    }

    public Reservation require(String orderCode, String token) {
        Reservation reservation = reservations.findByOrderCode(orderCode).orElseThrow(this::notFound);
        verifyToken(reservation, token);
        verifyNotExpired(reservation);
        return reservation;
    }

    public Reservation require(Long reservationId, String token) {
        verify(reservationId, token);
        return reservations.findById(reservationId).orElseThrow(this::notFound);
    }

    public void verify(Long reservationId, String token) {
        Reservation reservation = reservations.findById(reservationId).orElseThrow(this::notFound);
        verifyToken(reservation, token);
        verifyNotExpired(reservation);
    }

    public Long requireId(String orderCode, String token) {
        return require(orderCode, token).getReservationId();
    }

    public java.time.LocalDateTime expiresAt(Reservation reservation) {
        java.time.LocalDateTime issuedAt = reservation.getAccessTokenCreatedAt() == null
                ? reservation.getRequestedAt() : reservation.getAccessTokenCreatedAt();
        return issuedAt == null ? null : issuedAt.plusMinutes(app.accessTokenTtlMinutes());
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

    private void verifyToken(Reservation reservation, String token) {
        String expected = reservation.getAccessTokenHash();
        String actual = hash(token);
        if (expected == null || !MessageDigest.isEqual(expected.getBytes(StandardCharsets.UTF_8), actual.getBytes(StandardCharsets.UTF_8))) {
            throw notFound();
        }
    }

    private void verifyNotExpired(Reservation reservation) {
        java.time.LocalDateTime expiresAt = expiresAt(reservation);
        if (expiresAt != null && !expiresAt.isAfter(java.time.LocalDateTime.now())) throw notFound();
    }
}
