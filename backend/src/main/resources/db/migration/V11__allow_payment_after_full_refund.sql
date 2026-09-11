DROP INDEX uq_payment_active;

CREATE UNIQUE INDEX uq_payment_active
    ON payment (reservation_id)
    WHERE status NOT IN ('결제실패', '환불완료');
