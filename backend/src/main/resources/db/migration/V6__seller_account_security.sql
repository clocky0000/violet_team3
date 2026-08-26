CREATE TABLE IF NOT EXISTS seller_phone_change_otp (
    seller_phone_change_otp_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    seller_id BIGINT NOT NULL,
    target_phone VARCHAR(20) NOT NULL,
    code_hash VARCHAR(128) NOT NULL,
    expires_at TIMESTAMP NOT NULL,
    attempts SMALLINT NOT NULL DEFAULT 0,
    is_used BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_phone_change_otp_seller FOREIGN KEY(seller_id) REFERENCES seller(seller_id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_phone_change_otp_lookup
    ON seller_phone_change_otp(seller_id, target_phone, is_used, created_at DESC);
