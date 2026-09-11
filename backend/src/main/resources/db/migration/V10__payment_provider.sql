ALTER TABLE payment ADD COLUMN provider VARCHAR(20);

UPDATE payment
SET provider = CASE
    WHEN session_id LIKE 'mock-session-%' THEN 'MOCK'
    ELSE 'POINT3'
END;

ALTER TABLE payment ALTER COLUMN provider SET NOT NULL;
ALTER TABLE payment ADD CONSTRAINT chk_payment_provider CHECK (provider IN ('MOCK', 'POINT3'));
CREATE INDEX idx_payment_provider ON payment (provider);
