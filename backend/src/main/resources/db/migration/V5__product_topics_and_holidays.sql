-- 공지 종류는 화면에서 사용하지 않으므로 기존 데이터 호환을 위해 기본값만 유지한다.
ALTER TABLE notice ALTER COLUMN notice_type SET DEFAULT '공지';
ALTER TABLE notice DROP CONSTRAINT IF EXISTS chk_notice_type;

ALTER TABLE product ADD COLUMN IF NOT EXISTS subject_enabled BOOLEAN NOT NULL DEFAULT FALSE;
ALTER TABLE product ADD COLUMN IF NOT EXISTS current_situation_enabled BOOLEAN NOT NULL DEFAULT FALSE;

CREATE TABLE IF NOT EXISTS product_topic (
    product_topic_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id BIGINT NOT NULL,
    topic_code VARCHAR(50) NOT NULL,
    label VARCHAR(100) NOT NULL,
    display_order SMALLINT NOT NULL DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_product_topic_product FOREIGN KEY(product_id) REFERENCES product(product_id) ON DELETE CASCADE,
    CONSTRAINT uq_product_topic_code UNIQUE(product_id, topic_code),
    CONSTRAINT chk_product_topic_order CHECK(display_order >= 0)
);

ALTER TABLE seller_holiday ADD COLUMN IF NOT EXISTS is_active BOOLEAN NOT NULL DEFAULT TRUE;

CREATE TABLE IF NOT EXISTS seller_recurring_holiday (
    recurring_holiday_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    seller_id BIGINT NOT NULL,
    day_of_week SMALLINT NOT NULL,
    reason VARCHAR(200),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_recurring_holiday_seller FOREIGN KEY(seller_id) REFERENCES seller(seller_id) ON DELETE CASCADE,
    CONSTRAINT uq_recurring_holiday_seller_day UNIQUE(seller_id, day_of_week),
    CONSTRAINT chk_recurring_holiday_day CHECK(day_of_week BETWEEN 1 AND 7)
);

CREATE INDEX IF NOT EXISTS idx_product_topic_product_active ON product_topic(product_id, is_active, display_order);
CREATE INDEX IF NOT EXISTS idx_recurring_holiday_seller_active ON seller_recurring_holiday(seller_id, is_active, day_of_week);
