ALTER TABLE payment RENAME COLUMN p3_session_id TO session_id;
ALTER TABLE payment RENAME COLUMN p3_client_id TO client_id;
ALTER TABLE payment RENAME COLUMN p3_payer_id TO payer_id;
ALTER TABLE payment_refund RENAME COLUMN p3_refund_id TO provider_refund_id;
