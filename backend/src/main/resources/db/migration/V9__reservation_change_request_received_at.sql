ALTER TABLE reservation_change_request
    ADD COLUMN IF NOT EXISTS received_at TIMESTAMP;

UPDATE reservation_change_request
SET received_at = requested_at
WHERE received_at IS NULL;

ALTER TABLE reservation_change_request
    ALTER COLUMN received_at SET NOT NULL;
