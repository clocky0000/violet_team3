package com.violet.backend.notification;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ObjectNode;
import com.violet.backend.config.SolapiProperties;
import com.violet.backend.notification.domain.Notification;
import com.violet.backend.notification.repository.NotificationRepository;
import com.violet.backend.reservation.ReservationLinkService;
import com.violet.backend.reservation.domain.Reservation;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class NotificationService {
    private static final Logger log = LoggerFactory.getLogger(NotificationService.class);
    private final NotificationRepository notifications;
    private final SolapiSmsGateway gateway;
    private final SolapiProperties properties;
    private final ReservationLinkService links;
    private final ObjectMapper mapper;

    public NotificationService(NotificationRepository notifications, SolapiSmsGateway gateway,
                               SolapiProperties properties, ReservationLinkService links, ObjectMapper mapper) {
        this.notifications = notifications;
        this.gateway = gateway;
        this.properties = properties;
        this.links = links;
        this.mapper = mapper;
    }

    @Transactional
    public Notification approved(Reservation reservation) { return send(reservation, "예약승인", "예약이 확정되었습니다."); }

    @Transactional
    public Notification rejected(Reservation reservation) { return rejected(reservation, reservation.getRejectedReason()); }

    @Transactional
    public Notification rejected(Reservation reservation, String reason) {
        String message = "예약이 거절되었습니다.";
        if (reason != null && !reason.isBlank()) message += "\n거절 사유: " + reason;
        return send(reservation, "예약거절", message);
    }

    @Transactional
    public Notification rejectedWithRefund(Reservation reservation, Integer amount, String reason) {
        String message = "예약이 거절되었습니다.\n"
                + "환불금액: " + amount + "원\n"
                + "거절 사유: " + reason;
        return send(reservation, "예약거절_환불완료", message);
    }

    @Transactional
    public Notification changed(Reservation reservation) { return send(reservation, "시간변경승인", "예약 시간이 변경되었습니다."); }

    @Transactional
    public Notification cancelled(Reservation reservation) { return send(reservation, "예약취소", "예약이 취소되었습니다."); }

    @Transactional
    public Notification cancelledWithRefund(Reservation reservation, Integer amount, String reason) {
        String message = "예약이 취소되었습니다.\n"
                + "환불금액: " + amount + "원\n"
                + "취소 사유: " + reason;
        return send(reservation, "예약취소_환불완료", message);
    }

    private Notification send(Reservation reservation, String type, String message) {
        String detailUrl = links.publicUrl(reservation);
        String text = message + "\n예약번호: " + reservation.getOrderCode() + "\n상세조회: " + detailUrl;
        ObjectNode payload = mapper.createObjectNode();
        payload.put("message", message);
        payload.put("text", text);
        payload.put("orderCode", reservation.getOrderCode());
        payload.put("reservationId", reservation.getReservationId());
        payload.put("status", reservation.getStatus());
        payload.put("detailUrl", detailUrl);
        Notification notification = notifications.save(Notification.create(reservation.getReservationId(), reservation.getNotifyPhone(), type, null, payload));
        try {
            if (!properties.enabled() || properties.provider() == null || properties.provider().isBlank() || "logging".equalsIgnoreCase(properties.provider())) {
                notification.skipped();
                log.info("SMS 발송을 건너뜁니다. type={}, phone={}, order={}", type, reservation.getNotifyPhone(), reservation.getOrderCode());
            } else {
                notification.sent(gateway.send(reservation.getNotifyPhone(), text));
            }
        } catch (Exception e) {
            notification.failed(e.getMessage());
            log.warn("SMS 발송에 실패했습니다. order={}", reservation.getOrderCode(), e);
        }
        return notifications.save(notification);
    }
}
