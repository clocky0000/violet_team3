package com.violet.backend.payment.service;

import com.violet.backend.common.BadRequestException;
import com.violet.backend.common.NotFoundException;
import com.violet.backend.payment.domain.FortuneCard;
import com.violet.backend.payment.domain.Payment;
import com.violet.backend.payment.domain.PaymentFortune;
import com.violet.backend.payment.dto.PaymentDtos;
import com.violet.backend.payment.repository.PaymentFortuneRepository;
import com.violet.backend.payment.repository.PaymentRepository;
import com.violet.backend.reservation.ReservationAccessService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.security.SecureRandom;

@Service
public class PaymentFortuneService {
    private static final FortuneCard[] CARDS = FortuneCard.values();

    private final PaymentRepository payments;
    private final PaymentFortuneRepository fortunes;
    private final ReservationAccessService reservationAccess;
    private final SecureRandom random = new SecureRandom();

    public PaymentFortuneService(PaymentRepository payments, PaymentFortuneRepository fortunes,
                                 ReservationAccessService reservationAccess) {
        this.payments = payments;
        this.fortunes = fortunes;
        this.reservationAccess = reservationAccess;
    }

    @Transactional
    public PaymentDtos.FortuneResponse draw(Long paymentId, String reservationToken,
                                             PaymentDtos.FortuneDrawRequest request) {
        Long reservationId = payments.findReservationIdByPaymentId(paymentId)
                .orElseThrow(() -> new NotFoundException("결제 정보를 찾을 수 없습니다."));
        reservationAccess.verify(reservationId, reservationToken);

        Payment payment = payments.findByIdForUpdate(paymentId)
                .orElseThrow(() -> new NotFoundException("결제 정보를 찾을 수 없습니다."));

        PaymentFortune fortune = fortunes.findByPaymentId(paymentId).orElse(null);
        if (fortune != null) return response(fortune);

        if (!"결제완료".equals(payment.getStatus())) {
            throw new BadRequestException("결제가 완료된 뒤에만 오늘의 카드를 뽑을 수 있습니다.");
        }

        FortuneCard card = CARDS[random.nextInt(CARDS.length)];
        fortune = fortunes.save(PaymentFortune.draw(paymentId, request.selectedPosition(), card));
        return response(fortune);
    }

    private PaymentDtos.FortuneResponse response(PaymentFortune fortune) {
        FortuneCard card = fortune.getCard();
        return new PaymentDtos.FortuneResponse(
                fortune.getPaymentId(),
                fortune.getSelectedPosition(),
                card.name(),
                card.getNameKo(),
                card.getNameEn(),
                card.getMessage(),
                card.getKeywords(),
                fortune.getDrawnAt()
        );
    }
}
