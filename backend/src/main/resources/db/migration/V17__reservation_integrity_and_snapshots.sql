ALTER TABLE reservation
    ADD COLUMN IF NOT EXISTS product_type_snapshot VARCHAR(10),
    ADD COLUMN IF NOT EXISTS product_name_snapshot VARCHAR(100),
    ADD COLUMN IF NOT EXISTS product_option_description_snapshot VARCHAR(500),
    ADD COLUMN IF NOT EXISTS price_snapshot INTEGER,
    ADD COLUMN IF NOT EXISTS payment_expires_at TIMESTAMP;

-- V2 이전 데이터처럼 시간제 상품에 옵션이 없으면 기존 상품 가격/시간을 기본 옵션으로 승격한다.
INSERT INTO product_option(product_id, duration_min, unit_price, option_description, display_order, is_active)
SELECT p.product_id, p.duration_min, p.unit_price, '기존 상담 옵션', 0, p.is_active
FROM product p
WHERE p.product_type = '시간제'
  AND p.duration_min BETWEEN 5 AND 1440
  AND MOD(p.duration_min, 5) = 0
  AND NOT EXISTS (SELECT 1 FROM product_option po WHERE po.product_id = p.product_id);

-- 기존 시간제 예약도 동일 시간 옵션과 연결해 이후 상품 변경과 무관하게 해석할 수 있게 한다.
UPDATE reservation r
SET product_option_id = (
    SELECT po.product_option_id
    FROM product_option po
    WHERE po.product_id = r.product_id
      AND po.duration_min = r.duration_min
    ORDER BY po.is_active DESC, po.display_order ASC, po.product_option_id ASC
    LIMIT 1
)
WHERE r.product_option_id IS NULL
  AND r.duration_min IS NOT NULL
  AND EXISTS (
      SELECT 1 FROM product_option po
      WHERE po.product_id = r.product_id AND po.duration_min = r.duration_min
  );

UPDATE reservation r
SET product_type_snapshot = COALESCE(r.product_type_snapshot, p.product_type),
    product_name_snapshot = COALESCE(r.product_name_snapshot, p.name),
    product_option_description_snapshot = COALESCE(r.product_option_description_snapshot,
        (SELECT po.option_description FROM product_option po WHERE po.product_option_id = r.product_option_id)),
    price_snapshot = COALESCE(
        r.price_snapshot,
        CASE WHEN p.product_type = '질문제'
             THEN p.unit_price * COALESCE(r.question_count, 1)
             ELSE COALESCE(
                 (SELECT po.unit_price FROM product_option po WHERE po.product_option_id = r.product_option_id),
                 p.unit_price)
        END
    ),
    payment_expires_at = CASE
        WHEN r.status = '결제대기' THEN COALESCE(r.payment_expires_at, r.requested_at + INTERVAL '15 minutes')
        ELSE r.payment_expires_at
    END
FROM product p
WHERE p.product_id = r.product_id;

ALTER TABLE reservation
    ADD CONSTRAINT chk_reservation_price_snapshot_positive
    CHECK (price_snapshot IS NULL OR price_snapshot > 0) NOT VALID;

CREATE INDEX IF NOT EXISTS idx_reservation_payment_expiry
    ON reservation(payment_expires_at)
    WHERE status = '결제대기';
