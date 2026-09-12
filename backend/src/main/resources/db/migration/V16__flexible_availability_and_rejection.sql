ALTER TABLE seller_weekly_schedule
    ADD COLUMN IF NOT EXISTS end_next_day BOOLEAN NOT NULL DEFAULT FALSE;

ALTER TABLE seller_weekly_schedule
    DROP CONSTRAINT IF EXISTS chk_weekly_schedule_time;

ALTER TABLE seller_weekly_schedule
    ADD CONSTRAINT chk_weekly_schedule_time
    CHECK (
        (end_next_day = FALSE AND start_time < end_time)
        OR
        (end_next_day = TRUE AND start_time > end_time)
    );

ALTER TABLE reservation
    ADD COLUMN IF NOT EXISTS rejection_reason_code VARCHAR(40);

ALTER TABLE reservation
    ADD COLUMN IF NOT EXISTS rejection_message VARCHAR(500);

UPDATE reservation
SET rejection_reason_code = 'LEGACY',
    rejection_message = rejected_reason
WHERE status = '거절'
  AND rejection_reason_code IS NULL;

ALTER TABLE product_option
    DROP CONSTRAINT IF EXISTS chk_product_option_duration;

-- NOT VALID keeps old deployments migratable even if legacy rows used arbitrary minutes.
-- PostgreSQL still enforces this constraint for every new or updated row.
ALTER TABLE product_option
    ADD CONSTRAINT chk_product_option_duration
    CHECK (duration_min BETWEEN 5 AND 1440 AND MOD(duration_min, 5) = 0) NOT VALID;

ALTER TABLE product
    ADD CONSTRAINT chk_product_duration_five_minute
    CHECK (duration_min IS NULL OR (duration_min BETWEEN 5 AND 1440 AND MOD(duration_min, 5) = 0)) NOT VALID;

CREATE INDEX IF NOT EXISTS idx_change_request_type_status_requested
    ON reservation_change_request(request_type, status, requested_at DESC);
