ALTER TABLE reservation DROP CONSTRAINT chk_reservation_status;
ALTER TABLE reservation ALTER COLUMN status SET DEFAULT '결제대기';
ALTER TABLE reservation ADD CONSTRAINT chk_reservation_status
    CHECK (status IN ('결제대기', '승인대기', '예약확정', '거절', '고객취소', '진행완료'));

UPDATE reservation r
SET status = '결제대기'
WHERE r.status = '승인대기'
  AND NOT EXISTS (
      SELECT 1
      FROM payment p
      WHERE p.reservation_id = r.reservation_id
        AND p.status = '결제완료'
  );
