ALTER TABLE channel ADD COLUMN is_representative BOOLEAN NOT NULL DEFAULT FALSE;

WITH first_active_channel AS (
    SELECT channel_id,
           ROW_NUMBER() OVER (PARTITION BY seller_id ORDER BY channel_id) AS registration_order
    FROM channel
    WHERE is_active = TRUE
)
UPDATE channel
SET is_representative = TRUE
WHERE channel_id IN (
    SELECT channel_id
    FROM first_active_channel
    WHERE registration_order = 1
);

ALTER TABLE channel
    ADD CONSTRAINT chk_channel_representative_active
    CHECK (NOT is_representative OR is_active);
