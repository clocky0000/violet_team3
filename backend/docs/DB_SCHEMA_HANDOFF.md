# Violet DB 스키마 인수인계 (현재 코드 기준)

이 문서는 Riido의 초기 ERD를 기준으로 현재 Flyway migration(V1~V16)이 적용된 최종 구조를 정리한 것입니다. 프론트엔드는 DB를 직접 조회하지 않고 API만 호출하지만, JSON 필드와 화면 기능의 의미를 이해할 때 참고합니다.

## 초기 ERD에서 변경된 핵심

### 추가된 셀러 컬럼

`seller`에 다음 컬럼이 추가되었습니다.

| 컬럼 | 형식 | 용도 |
|---|---|---|
| `public_slug` | `VARCHAR(80)` | 고객 공개 페이지 URL의 셀러 key |
| `booking_notice` | `TEXT` | 예약 전 안내 |
| `cancel_policy` | `TEXT` | 취소·환불 정책 |
| `timezone` | `VARCHAR(50)` | 기본값 `Asia/Seoul` |
| `kakao_channel_url` | `VARCHAR(500)` | 기존 호환용 채널 URL 필드 |

초기 ERD의 프로필 이미지 `profile_image_url`은 그대로 유지됩니다. 현재 API는 이미지 파일 업로드가 아니라 URL 저장만 제공합니다.

### 추가된 상품 컬럼

`product`에 다음 컬럼이 추가되었습니다.

| 컬럼 | 형식 | 용도 |
|---|---|---|
| `max_question_count` | `SMALLINT` | 질문제에서 고객이 선택할 수 있는 최대 질문 수 |
| `question_price` | `INT` | 초기 설계 호환용 컬럼. 현재 금액 계산은 `unit_price`를 사용 |
| `is_active` | `BOOLEAN` | 상품 판매/노출 활성화 |
| `subject_enabled` | `BOOLEAN` | 상담 주제 입력 노출 여부 |
| `current_situation_enabled` | `BOOLEAN` | 현재 상황 입력 노출 여부 |

### 추가된 예약 컬럼

`reservation`에 다음 컬럼이 추가되었습니다.

| 컬럼 | 형식 | 용도 |
|---|---|---|
| `product_option_id` | `BIGINT` | 선택한 상담 시간 옵션 FK |
| `access_token_hash` | `VARCHAR(128)` | 고객 익명 상세 조회 토큰의 SHA-256 해시 |
| `access_token_created_at` | `TIMESTAMP` | 조회 토큰 생성 시각 |
| `pre_question_answers` | `JSONB` | 상품 사전 질문에 대한 고객 답변 |
| `customer_memo` | `TEXT` | 고객 추가 메모 |
| `rejection_reason_code` | `VARCHAR(40)` | 구조화된 셀러 거절 사유 코드 |
| `rejection_message` | `VARCHAR(500)` | 고객에게 전달할 거절 안내 메시지 |

`order_code`와 원문 `accessToken` 조합으로 고객이 로그인 없이 조회합니다. 원문 토큰은 DB에 저장하지 않습니다.

### 초기 ERD에 없던 테이블

| 테이블 | 용도 |
|---|---|
| `product_option` | 상품별 시간 옵션과 옵션 가격. 15/30/60분을 각각 한 row로 저장 |
| `product_question` | 질문제/공통 사전 질문 문항 |
| `product_topic` | 상품별 상담 주제와 활성화/순서 |
| `seller_weekly_schedule` | 요일별 예약 가능 시작/종료 시간 |
| `seller_holiday` | 특정 날짜 임시 휴무와 활성화 |
| `seller_recurring_holiday` | 요일별 정기 휴무와 활성화 |
| `reservation_change_request` | 고객 시간 변경/취소 요청과 셀러 결정 |
| `notification` | SMS 발송 시도 및 결과 이력 |
| `seller_signup_otp` | 셀러 회원가입 OTP 해시와 만료 정보 |
| `seller_phone_change_otp` | 셀러 휴대폰 변경 OTP 해시와 만료 정보 |

### 공지 종류

초기 `notice.notice_type`와 종류 CHECK 제약은 있었지만 화면 기획에서 종류를 사용하지 않게 되어 V5에서 CHECK 제약을 제거하고 기본값을 `공지`로 변경했습니다. 물리 컬럼은 기존 데이터 호환을 위해 남아 있습니다.

- 프론트 공지 등록/수정 요청에는 `notice_type`을 보내지 않습니다.
- API 응답의 기존 `type` 값이 보이더라도 화면에서 선택하거나 분기할 필요가 없습니다.
- 추후 완전히 삭제하려면 엔티티·migration·응답 DTO를 함께 바꿔야 하므로 현재는 삭제하지 않았습니다.

### 결제·환불 컬럼

P3 식별자에 종속된 컬럼명을 일반 결제 제공자 식별자명으로 정리하면서 V7에서 다음 이름을 변경했고, V10에서 각 결제가 사용한 제공자(`MOCK` 또는 `POINT3`)를 보존하는 `payment.provider`를 추가했습니다.

초기 Riido ERD에 없던 결제 관련 구현 컬럼도 현재 스키마에 포함되어 있습니다: payment.product_name_snapshot(결제 당시 상품명), payment_refund.failure_message(환불 실패 상세).

| 초기 ERD | 현재 컬럼 | 의미 |
|---|---|---|
| `payment.p3_session_id` | `payment.session_id` | 결제 제공자 세션 ID |
| `payment.p3_client_id` | `payment.client_id` | 결제 제공자 클라이언트 식별자 |
| `payment.p3_payer_id` | `payment.payer_id` | 결제 제공자 결제자 식별자 |
| `payment_refund.p3_refund_id` | `payment_refund.provider_refund_id` | 결제 제공자 환불 항목 식별자 |

`payment.product_name_snapshot`, 금액/세금/상태/결과 컬럼은 유지됩니다. `payment_refund`의 환불 이력과 idempotency key도 유지됩니다. 환불은 `payment.provider`를 기준으로 원 결제 제공자에 전달합니다. P3 Access Token은 DB가 아닌 서버 환경변수에 보관합니다.

V11은 같은 예약에서 `결제실패`뿐 아니라 `환불완료` 결제도 이력으로 남긴 채 새 결제를 만들 수 있도록 활성 결제 유일 인덱스를 조정합니다.

## 현재 테이블·컬럼 요약

### `seller`
`seller_id`, `phone_number`, `password_hash`, `display_name`, `profile_intro`, `profile_image_url`, `cancel_deadline_min`, `bank_name`, `bank_account`, `bank_holder_name`, `created_at`, `updated_at`, `public_slug`, `booking_notice`, `cancel_policy`, `timezone`, `kakao_channel_url`

### `customer`
`customer_id`, `phone_number`, `p3_payer_id`, `created_at`, `updated_at`

`phone_number`는 고객 예약의 알림 전화번호를 하이픈 제거한 숫자로 저장합니다. 고객 계정 로그인/인증을 의미하지 않습니다. `p3_payer_id`는 P3 결제가 완료된 뒤 제공자 세션에서 검증된 값만 저장하며, 다음 예약의 point3 세션 응답에 재결제 식별값으로 반환됩니다.

### `seller_tag`
`tag_id`, `seller_id`, `label`, `display_order`

### `channel`
`channel_id`, `seller_id`, `channel_type`, `channel_url`, `channel_label`, `is_active`, `is_representative`, `display_order`

`is_representative`는 고객 문의에 우선 노출할 대표 채널 여부입니다. 대표 채널은 활성 채널에만 설정할 수 있으며 서비스에서 셀러별 최대 2개를 보장합니다.

### `product`
`product_id`, `seller_id`, `product_type`, `name`, `duration_min`, `unit_price`, `description`, `display_order`, `created_at`, `updated_at`, `max_question_count`, `question_price`, `is_active`, `subject_enabled`, `current_situation_enabled`

### `product_option`
`product_option_id`, `product_id`, `duration_min`, `unit_price`, `option_description`, `display_order`, `is_active`

시간제 상품의 상담 시간과 가격은 이 테이블의 여러 row로 저장됩니다. 시간은 5~1440분 범위에서 5분 단위이며 JSON 문자열 한 칸에 저장하지 않습니다. 삭제된 옵션은 과거 예약의 FK 보존을 위해 row를 지우지 않고 비활성화합니다.

### `product_question`
`product_question_id`, `product_id`, `question_text`, `is_required`, `display_order`, `is_active`

### `product_topic`
`product_topic_id`, `product_id`, `topic_code`, `label`, `display_order`, `is_active`

### `notice`
`notice_id`, `seller_id`, `notice_type`, `title`, `content`, `updated_at`

`notice_type`은 레거시 호환용이며 현재 등록/수정 API의 입력값이 아닙니다.

### `reservation`
`reservation_id`, `customer_id`, `seller_id`, `product_id`, `product_option_id`, `question_count`, `order_code`, `customer_name`, `contact_method`, `contact_value`, `notify_phone`, `reserved_date`, `reserved_time`, `duration_min`, `question_contents`, `topic_code`, `topic_other`, `current_situation`, `agreed_terms`, `agreed_privacy`, `requested_at`, `approved_at`, `completed_at`, `access_token_hash`, `access_token_created_at`, `pre_question_answers`, `customer_memo`, `status`, `rejected_reason`, `rejection_reason_code`, `rejection_message`, `rejected_at`, `cancel_reason`, `product_type_snapshot`, `product_name_snapshot`, `product_option_description_snapshot`, `price_snapshot`, `payment_expires_at`, `updated_at`

서비스 유형별 저장 규칙:

- 시간제: `reserved_time`, `duration_min`, `product_option_id` 사용. `question_count`는 `NULL`.
- 질문제: `question_count`, `question_contents` 사용. `reserved_time`, `duration_min`은 `NULL`.
- `question_contents`는 질문 개수와 길이가 같은 JSON 배열입니다. 예: [{"no":1,"content":"첫 번째 질문"}]
- `pre_question_answers`는 예약 당시 문항까지 보존한 사전 질문 답변 배열입니다. 예: [{"no":1,"questionId":3,"questionText":"현재 상황을 설명해 주세요.","answer":"답변 내용"}]
- 예약 상태는 생성 직후 `결제대기`, 결제 완료 확인 후 `승인대기`, 셀러 승인 후 `예약확정` 순서입니다. `결제대기`는 `payment_expires_at`까지 슬롯을 점유합니다.
- 상품/옵션 편집과 무관하게 과거 예약 및 결제 금액을 유지하도록 상품 유형·이름·옵션 설명·금액을 예약 시점에 스냅샷으로 저장합니다.
- `product_id`, `product_option_id`는 V18부터 nullable이며 상품 삭제 시 `ON DELETE SET NULL`로 연결만 해제됩니다. 취소·거절·진행완료·결제기한이 지난 미결제 예약의 화면과 결제 이력은 스냅샷으로 유지됩니다.

### `payment`
`payment_id`, `reservation_id`, `provider`, `session_id`, `client_id`, `payer_id`, `product_name_snapshot`, `amount`, `supply_amount`, `vat`, `tax_free_amount`, `taxation_type`, `trade_opt`, `status`, `outcome_code`, `outcome_message`, `captured_at`, `created_at`, `updated_at`

### `payment_refund`
`refund_id`, `payment_id`, `provider_refund_id`, `idempotency_key`, `amount`, `vat`, `tax_free_amount`, `fee`, `reason`, `status`, `failure_code`, `failure_message`, `requested_at`, `completed_at`, `updated_at`

### `payment_fortune`
`payment_fortune_id`, `payment_id`, `selected_position`, `card_code`, `drawn_at`

결제 완료 화면의 오늘의 카드 결과를 저장합니다. `payment_id`는 유일값이라 결제 건당 한 번만 결과가 생성되며, 같은 요청을 재시도해도 최초 결과를 반환합니다. 카드 이미지는 DB에 저장하지 않고 프론트가 `card_code`로 정적 이미지를 선택합니다.

### `seller_weekly_schedule`
`weekly_schedule_id`, `seller_id`, `day_of_week`, `start_time`, `end_time`, `end_next_day`, `is_active`

`day_of_week`는 월요일 1부터 일요일 7입니다. `end_next_day=true`이면 `end_time`은 다음 날 시각이므로 `20:00`~익일 `01:00` 같은 운영시간을 저장할 수 있습니다.

### `seller_holiday`
`holiday_id`, `seller_id`, `holiday_date`, `reason`, `is_recurring`, `is_active`

### `seller_recurring_holiday`
`recurring_holiday_id`, `seller_id`, `day_of_week`, `reason`, `is_active`

### `reservation_change_request`
`change_request_id`, `reservation_id`, `request_type`, `status`, `requested_date`, `requested_time`, `reason`, `response_reason`, `requested_at`, `received_at`, `responded_at`

`received_at`은 서버가 요청을 접수한 시각입니다. 현재는 고객 요청이 서버에 접수되는 순간 `requested_at`과 함께 기록됩니다.

### `notification`
`notification_id`, `reservation_id`, `recipient_phone`, `channel`, `notification_type`, `template_id`, `payload`, `status`, `provider_message_id`, `failure_message`, `attempts`, `requested_at`, `sent_at`, `updated_at`

`channel` 기본값은 V3에서 `카카오알림톡`에서 `SMS`로 변경되었습니다.

### OTP 테이블

`seller_signup_otp`와 `seller_phone_change_otp`는 원문 OTP가 아니라 `code_hash`, `expires_at`, `attempts`, `is_used` 등을 저장합니다. OTP 원문을 DB에 저장하지 않습니다.

## migration 순서

`V1__init_schema.sql` → `V2__screen_based_features.sql` → `V3__switch_notification_channel_to_sms.sql` → `V4__add_product_activation.sql` → `V5__product_topics_and_holidays.sql` → `V6__seller_account_security.sql` → `V7__mock_payment_provider.sql` → `V8__seller_signup_sms_otp.sql` → `V9__reservation_change_request_received_at.sql` → `V10__payment_provider.sql` → `V11__allow_payment_after_full_refund.sql` → `V12__customer_point3_payer.sql` → `V13__representative_channels.sql` → `V14__payment_fortune.sql` → `V15__reservation_payment_pending.sql` → `V16__flexible_availability_and_rejection.sql` → `V17__reservation_integrity_and_snapshots.sql` → `V18__allow_safe_product_deletion.sql`

DB를 새로 만들 때는 Flyway가 이 순서대로 자동 적용합니다. 기존 DB에서 V1만 수동 실행하지 말고 애플리케이션을 통해 전체 migration을 적용해야 합니다.
