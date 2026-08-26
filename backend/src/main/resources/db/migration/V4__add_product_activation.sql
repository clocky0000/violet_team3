ALTER TABLE product
    ADD COLUMN IF NOT EXISTS is_active BOOLEAN NOT NULL DEFAULT TRUE;

CREATE INDEX IF NOT EXISTS idx_product_seller_active
    ON product (seller_id, is_active, display_order);
