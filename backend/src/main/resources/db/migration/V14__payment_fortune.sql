CREATE TABLE payment_fortune (
    payment_fortune_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    payment_id BIGINT NOT NULL,
    selected_position INT NOT NULL,
    card_code VARCHAR(30) NOT NULL,
    drawn_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_payment_fortune_payment
        FOREIGN KEY (payment_id) REFERENCES payment (payment_id) ON DELETE CASCADE,
    CONSTRAINT uq_payment_fortune_payment UNIQUE (payment_id),
    CONSTRAINT chk_payment_fortune_position CHECK (selected_position BETWEEN 1 AND 3),
    CONSTRAINT chk_payment_fortune_card
        CHECK (card_code IN ('WHEEL_OF_FORTUNE', 'THE_STAR', 'THE_SUN'))
);
