ALTER TABLE reservation
    ALTER COLUMN product_id DROP NOT NULL;

ALTER TABLE reservation
    DROP CONSTRAINT IF EXISTS fk_reservation_product;

ALTER TABLE reservation
    ADD CONSTRAINT fk_reservation_product
        FOREIGN KEY (product_id) REFERENCES product(product_id) ON DELETE SET NULL;

ALTER TABLE reservation
    DROP CONSTRAINT IF EXISTS fk_reservation_product_option;

ALTER TABLE reservation
    ADD CONSTRAINT fk_reservation_product_option
        FOREIGN KEY (product_option_id) REFERENCES product_option(product_option_id) ON DELETE SET NULL;
