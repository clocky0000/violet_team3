CREATE TABLE IF NOT EXISTS seller_signup_otp (
    seller_signup_otp_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    target_phone VARCHAR(20) NOT NULL,
    code_hash VARCHAR(128) NOT NULL,
    expires_at TIMESTAMP NOT NULL,
    attempts SMALLINT NOT NULL DEFAULT 0,
    is_used BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_seller_signup_otp_lookup
    ON seller_signup_otp(target_phone, is_used, created_at DESC);
