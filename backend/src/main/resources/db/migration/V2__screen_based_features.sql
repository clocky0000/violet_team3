ALTER TABLE seller ADD COLUMN IF NOT EXISTS public_slug VARCHAR(80);
ALTER TABLE seller ADD COLUMN IF NOT EXISTS booking_notice TEXT;
ALTER TABLE seller ADD COLUMN IF NOT EXISTS cancel_policy TEXT;
ALTER TABLE seller ADD COLUMN IF NOT EXISTS timezone VARCHAR(50) NOT NULL DEFAULT 'Asia/Seoul';
ALTER TABLE seller ADD COLUMN IF NOT EXISTS kakao_channel_url VARCHAR(500);

UPDATE seller SET public_slug = 'seller-' || seller_id WHERE public_slug IS NULL;
CREATE UNIQUE INDEX IF NOT EXISTS uq_seller_public_slug ON seller(public_slug) WHERE public_slug IS NOT NULL;

ALTER TABLE product ADD COLUMN IF NOT EXISTS max_question_count SMALLINT;
ALTER TABLE product ADD COLUMN IF NOT EXISTS question_price INT;

CREATE TABLE IF NOT EXISTS product_option (
    product_option_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id BIGINT NOT NULL,
    duration_min SMALLINT NOT NULL,
    unit_price INT NOT NULL,
    option_description VARCHAR(500),
    display_order SMALLINT NOT NULL DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_product_option_product FOREIGN KEY(product_id) REFERENCES product(product_id) ON DELETE CASCADE,
    CONSTRAINT uq_product_option_duration UNIQUE(product_id, duration_min),
    CONSTRAINT chk_product_option_duration CHECK(duration_min > 0),
    CONSTRAINT chk_product_option_price CHECK(unit_price > 0)
);

CREATE TABLE IF NOT EXISTS product_question (
    product_question_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id BIGINT NOT NULL,
    question_text VARCHAR(500) NOT NULL,
    is_required BOOLEAN NOT NULL DEFAULT TRUE,
    display_order SMALLINT NOT NULL DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_product_question_product FOREIGN KEY(product_id) REFERENCES product(product_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS seller_weekly_schedule (
    weekly_schedule_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    seller_id BIGINT NOT NULL,
    day_of_week SMALLINT NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_weekly_schedule_seller FOREIGN KEY(seller_id) REFERENCES seller(seller_id) ON DELETE CASCADE,
    CONSTRAINT chk_weekly_schedule_day CHECK(day_of_week BETWEEN 1 AND 7),
    CONSTRAINT chk_weekly_schedule_time CHECK(start_time < end_time)
);

CREATE TABLE IF NOT EXISTS seller_holiday (
    holiday_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    seller_id BIGINT NOT NULL,
    holiday_date DATE NOT NULL,
    reason VARCHAR(200),
    is_recurring BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_holiday_seller FOREIGN KEY(seller_id) REFERENCES seller(seller_id) ON DELETE CASCADE,
    CONSTRAINT uq_holiday_seller_date UNIQUE(seller_id, holiday_date)
);

ALTER TABLE reservation ADD COLUMN IF NOT EXISTS access_token_hash VARCHAR(128);
ALTER TABLE reservation ADD COLUMN IF NOT EXISTS access_token_created_at TIMESTAMP;
ALTER TABLE reservation ADD COLUMN IF NOT EXISTS pre_question_answers JSONB;
ALTER TABLE reservation ADD COLUMN IF NOT EXISTS customer_memo TEXT;
ALTER TABLE reservation ADD COLUMN IF NOT EXISTS product_option_id BIGINT;
ALTER TABLE reservation ADD CONSTRAINT fk_reservation_product_option FOREIGN KEY(product_option_id) REFERENCES product_option(product_option_id);
CREATE UNIQUE INDEX IF NOT EXISTS uq_reservation_access_token_hash ON reservation(access_token_hash) WHERE access_token_hash IS NOT NULL;

CREATE TABLE IF NOT EXISTS reservation_change_request (
    change_request_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    reservation_id BIGINT NOT NULL,
    request_type VARCHAR(20) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT '요청',
    requested_date DATE,
    requested_time TIME,
    reason VARCHAR(500),
    response_reason VARCHAR(500),
    requested_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    responded_at TIMESTAMP,
    CONSTRAINT fk_change_request_reservation FOREIGN KEY(reservation_id) REFERENCES reservation(reservation_id) ON DELETE CASCADE,
    CONSTRAINT chk_change_request_type CHECK(request_type IN ('취소','시간변경')),
    CONSTRAINT chk_change_request_status CHECK(status IN ('요청','승인','거절'))
);
CREATE INDEX IF NOT EXISTS idx_change_request_reservation ON reservation_change_request(reservation_id, requested_at DESC);
CREATE INDEX IF NOT EXISTS idx_change_request_seller_queue ON reservation_change_request(status, requested_at DESC);

CREATE TABLE IF NOT EXISTS notification (
    notification_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    reservation_id BIGINT,
    recipient_phone VARCHAR(20) NOT NULL,
    channel VARCHAR(20) NOT NULL DEFAULT '카카오알림톡',
    notification_type VARCHAR(30) NOT NULL,
    template_id VARCHAR(100),
    payload JSONB NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT '대기',
    provider_message_id VARCHAR(200),
    failure_message VARCHAR(500),
    attempts SMALLINT NOT NULL DEFAULT 0,
    requested_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    sent_at TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_notification_reservation FOREIGN KEY(reservation_id) REFERENCES reservation(reservation_id) ON DELETE SET NULL,
    CONSTRAINT chk_notification_status CHECK(status IN ('대기','발송완료','실패','건너뜀'))
);
CREATE INDEX IF NOT EXISTS idx_notification_status ON notification(status, requested_at);
CREATE TRIGGER trg_notification_updated_at BEFORE UPDATE ON notification FOR EACH ROW EXECUTE FUNCTION set_updated_at();
