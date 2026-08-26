CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TABLE seller (
    seller_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    phone_number VARCHAR(20) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    display_name VARCHAR(50) NOT NULL,
    profile_intro VARCHAR(255),
    profile_image_url VARCHAR(500),
    cancel_deadline_min SMALLINT NOT NULL DEFAULT 60,
    bank_name VARCHAR(30), bank_account VARCHAR(30), bank_holder_name VARCHAR(50),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_seller_phone UNIQUE (phone_number)
);

CREATE TABLE customer (
    customer_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    phone_number VARCHAR(20) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_customer_phone UNIQUE (phone_number)
);

CREATE TABLE seller_tag (
    tag_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    seller_id BIGINT NOT NULL,
    label VARCHAR(30) NOT NULL,
    display_order SMALLINT NOT NULL DEFAULT 0,
    CONSTRAINT fk_seller_tag_seller FOREIGN KEY (seller_id) REFERENCES seller (seller_id) ON DELETE CASCADE,
    CONSTRAINT uq_seller_tag UNIQUE (seller_id, label)
);

CREATE TABLE channel (
    channel_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    seller_id BIGINT NOT NULL,
    channel_type VARCHAR(20) NOT NULL,
    channel_url VARCHAR(500) NOT NULL,
    channel_label VARCHAR(100),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    display_order SMALLINT NOT NULL DEFAULT 0,
    CONSTRAINT fk_channel_seller FOREIGN KEY (seller_id) REFERENCES seller (seller_id) ON DELETE CASCADE,
    CONSTRAINT chk_channel_type CHECK (channel_type IN ('인스타그램', '유튜브', '블로그', '카카오채널', '오픈채팅', '틱톡', '기타'))
);

CREATE TABLE product (
    product_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    seller_id BIGINT NOT NULL,
    product_type VARCHAR(10) NOT NULL,
    name VARCHAR(100) NOT NULL,
    duration_min SMALLINT,
    unit_price INT NOT NULL,
    description VARCHAR(500),
    display_order SMALLINT NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_product_seller FOREIGN KEY (seller_id) REFERENCES seller (seller_id) ON DELETE CASCADE,
    CONSTRAINT chk_product_type CHECK (product_type IN ('시간제', '질문제')),
    CONSTRAINT chk_product_price CHECK (unit_price > 0)
);

CREATE TABLE notice (
    notice_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    seller_id BIGINT NOT NULL,
    notice_type VARCHAR(10) NOT NULL,
    title VARCHAR(100) NOT NULL,
    content TEXT NOT NULL,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_notice_seller FOREIGN KEY (seller_id) REFERENCES seller (seller_id) ON DELETE CASCADE,
    CONSTRAINT chk_notice_type CHECK (notice_type IN ('일정안내', '주의사항', '환불규정'))
);

CREATE TABLE reservation (
    reservation_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id BIGINT NOT NULL, seller_id BIGINT NOT NULL, product_id BIGINT NOT NULL,
    order_code VARCHAR(20) NOT NULL,
    customer_name VARCHAR(50) NOT NULL,
    contact_method VARCHAR(10) NOT NULL, contact_value VARCHAR(200) NOT NULL, notify_phone VARCHAR(20) NOT NULL,
    reserved_date DATE NOT NULL, reserved_time TIME, duration_min SMALLINT, question_count SMALLINT,
    question_contents JSONB, topic_code VARCHAR(30), topic_other VARCHAR(100), current_situation TEXT,
    status VARCHAR(10) NOT NULL DEFAULT '승인대기', rejected_reason VARCHAR(500), cancel_reason VARCHAR(500),
    agreed_terms BOOLEAN NOT NULL DEFAULT FALSE, agreed_privacy BOOLEAN NOT NULL DEFAULT FALSE,
    requested_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP, approved_at TIMESTAMP, rejected_at TIMESTAMP,
    completed_at TIMESTAMP, updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_reservation_customer FOREIGN KEY (customer_id) REFERENCES customer (customer_id),
    CONSTRAINT fk_reservation_seller FOREIGN KEY (seller_id) REFERENCES seller (seller_id),
    CONSTRAINT fk_reservation_product FOREIGN KEY (product_id) REFERENCES product (product_id),
    CONSTRAINT uq_reservation_order_code UNIQUE (order_code),
    CONSTRAINT chk_reservation_contact_method CHECK (contact_method IN ('전화', '카톡')),
    CONSTRAINT chk_reservation_status CHECK (status IN ('승인대기', '예약확정', '거절', '고객취소', '진행완료')),
    CONSTRAINT chk_reservation_positive_values CHECK ((duration_min IS NULL OR duration_min > 0) AND (question_count IS NULL OR question_count > 0)),
    CONSTRAINT chk_reservation_required_agreements CHECK (agreed_terms = TRUE AND agreed_privacy = TRUE),
    CONSTRAINT chk_reservation_service_fields CHECK ((reserved_time IS NOT NULL AND duration_min IS NOT NULL AND question_count IS NULL) OR (reserved_time IS NULL AND duration_min IS NULL AND question_count IS NOT NULL)),
    CONSTRAINT chk_reservation_question_contents CHECK ((question_count IS NULL AND question_contents IS NULL) OR (question_count IS NOT NULL AND question_contents IS NOT NULL AND jsonb_typeof(question_contents) = 'array' AND jsonb_array_length(question_contents) = question_count))
);

CREATE TABLE payment (
    payment_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    reservation_id BIGINT NOT NULL, p3_session_id VARCHAR(64) NOT NULL, p3_client_id VARCHAR(64), p3_payer_id VARCHAR(64),
    product_name_snapshot VARCHAR(100) NOT NULL,
    amount INT NOT NULL, supply_amount INT, vat INT, tax_free_amount INT, taxation_type VARCHAR(20), trade_opt VARCHAR(20),
    status VARCHAR(10) NOT NULL DEFAULT '생성', outcome_code VARCHAR(50), outcome_message VARCHAR(255), captured_at TIMESTAMP,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_payment_reservation FOREIGN KEY (reservation_id) REFERENCES reservation (reservation_id) ON DELETE CASCADE,
    CONSTRAINT uq_payment_session UNIQUE (p3_session_id), CONSTRAINT chk_payment_amount CHECK (amount > 0),
    CONSTRAINT chk_payment_status CHECK (status IN ('생성', '처리중', '결제완료', '결제실패', '환불완료')),
    CONSTRAINT chk_payment_taxation_type CHECK (taxation_type IS NULL OR taxation_type IN ('TAXABLE', 'NON_TAXABLE')),
    CONSTRAINT chk_payment_trade_opt CHECK (trade_opt IS NULL OR trade_opt IN ('GENERAL', 'BOOK_CULTURE', 'PUBLIC_TRANSPORT'))
);

CREATE TABLE payment_refund (
    refund_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    payment_id BIGINT NOT NULL, p3_refund_id VARCHAR(64), idempotency_key VARCHAR(300) NOT NULL,
    amount INT NOT NULL, vat INT, tax_free_amount INT, fee INT, reason VARCHAR(200) NOT NULL,
    status VARCHAR(10) NOT NULL DEFAULT '처리중', failure_code VARCHAR(40), failure_message VARCHAR(255),
    requested_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP, completed_at TIMESTAMP, updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_refund_payment FOREIGN KEY (payment_id) REFERENCES payment (payment_id) ON DELETE CASCADE,
    CONSTRAINT uq_refund_p3_id UNIQUE (p3_refund_id), CONSTRAINT uq_refund_idempotency_key UNIQUE (idempotency_key),
    CONSTRAINT chk_refund_amount CHECK (amount > 0), CONSTRAINT chk_refund_status CHECK (status IN ('처리중', '완료', '실패'))
);

CREATE UNIQUE INDEX uq_payment_active ON payment (reservation_id) WHERE status <> '결제실패';
CREATE INDEX idx_seller_tag_label ON seller_tag (label);
CREATE INDEX idx_reservation_customer ON reservation (customer_id, requested_at DESC);
CREATE INDEX idx_reservation_seller_date ON reservation (seller_id, reserved_date);
CREATE INDEX idx_reservation_seller_status ON reservation (seller_id, status, requested_at DESC);
CREATE INDEX idx_payment_reservation ON payment (reservation_id);
CREATE INDEX idx_refund_payment ON payment_refund (payment_id);

CREATE TRIGGER trg_seller_updated_at BEFORE UPDATE ON seller FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_customer_updated_at BEFORE UPDATE ON customer FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_product_updated_at BEFORE UPDATE ON product FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_notice_updated_at BEFORE UPDATE ON notice FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_reservation_updated_at BEFORE UPDATE ON reservation FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_payment_updated_at BEFORE UPDATE ON payment FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_payment_refund_updated_at BEFORE UPDATE ON payment_refund FOR EACH ROW EXECUTE FUNCTION set_updated_at();
