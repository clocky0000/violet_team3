package com.violet.backend.reservation;

import com.violet.backend.config.AppProperties;
import com.violet.backend.reservation.domain.Reservation;
import org.springframework.stereotype.Service;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.util.Base64;

@Service
public class ReservationLinkService {
    private final AppProperties app;

    public ReservationLinkService(AppProperties app) { this.app = app; }

    public String token(String orderCode) {
        try {
            Mac mac = Mac.getInstance("HmacSHA256");
            mac.init(new SecretKeySpec(app.accessTokenSecret().getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
            return Base64.getUrlEncoder().withoutPadding().encodeToString(mac.doFinal(orderCode.getBytes(StandardCharsets.UTF_8)));
        } catch (Exception e) {
            throw new IllegalStateException("예약 조회 토큰을 만들 수 없습니다.", e);
        }
    }

    public String publicUrl(Reservation reservation) {
        return app.publicBaseUrl() + "/reservation/" + reservation.getOrderCode() + "?token=" + token(reservation.getOrderCode());
    }
}
