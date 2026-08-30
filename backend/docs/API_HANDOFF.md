# Violet API 명세

프론트엔드 연동 기준 문서입니다. 기본 주소는 `http://localhost:8080`이며 Swagger UI는 `http://localhost:8080/swagger-ui/index.html`, OpenAPI JSON은 `http://localhost:8080/v3/api-docs`입니다. Riido 초기 ERD 대비 현재 DB 변경은 [`DB_SCHEMA_HANDOFF.md`](DB_SCHEMA_HANDOFF.md)를 참고하세요.

## 공통 규칙

- 요청/응답 형식은 `application/json`입니다.
- 날짜는 `yyyy-MM-dd`, 시간은 `HH:mm`입니다.
- `/api/seller/me/**`는 `Authorization: Bearer {sellerAccessToken}`이 필요합니다.
- `/api/public/**`는 고객 로그인 없이 호출합니다.
- 고객 예약의 상세·수정·취소·변경 요청에는 `?token={accessToken}`이 필요합니다.
- 에러는 HTTP 상태 코드와 `{ "message": "설명" }` 형태입니다.
- 전화번호는 예약 입력과 휴대폰 변경에서 `010-0000-0000` 형식을 사용합니다.

## 고객 화면 연계 순서

```text
셀러 공개 페이지 조회
  → 상품/옵션/질문/주제 표시
  → 날짜별 예약 가능 슬롯 조회
  → 고객 입력(주제·현재 상황·사전 답변·연락처·동의)으로 예약 생성
  → 모의 결제 세션 생성 및 승인
  → 셀러 승인/거절
  → 고객 SMS 및 익명 예약 상세 조회
```

예약 생성 응답의 `orderCode`, `accessToken`, `publicUrl`은 완료 화면과 결제 이후 화면에서 보존해야 합니다. 고객은 로그인하지 않으며, `orderCode + accessToken`으로 다른 기기에서도 예약을 조회합니다.

### 공개 셀러 페이지

```http
GET /api/public/sellers/{sellerKey}/page
```

응답에는 `profileImageUrl`, `bookingNotice`, `cancelPolicy`, `tags`, `channels`, `notices`, `products`가 포함됩니다. 상품에는 `options`, `questions`, `topics`, `subjectEnabled`, `currentSituationEnabled`가 포함됩니다.

### 예약 가능 시간

```http
GET /api/public/sellers/{sellerKey}/availability?productId=1&productOptionId=2&date=2026-08-30
```

서버가 주간 운영시간, 정기 휴무, 활성 임시 휴무, 상품 활성화 여부, 기존 예약을 계산합니다. 프론트는 서버가 반환한 `available`과 `reason`을 표시하고 예약 가능 여부를 자체 하드코딩하지 않습니다.

### 고객 예약 생성

```http
POST /api/public/sellers/{sellerKey}/reservations
```

```json
{
  "productId": 1,
  "productOptionId": 2,
  "customerName": "라임",
  "contactMethod": "전화",
  "contactValue": "010-2222-3333",
  "notifyPhone": "010-2222-3333",
  "reservedDate": "2026-08-30",
  "reservedTime": "10:00",
  "durationMin": 30,
  "questionCount": null,
  "questionContents": [],
  "topicCode": "LOVE",
  "topicOther": null,
  "currentSituation": "현재 상황과 고민",
  "preQuestionAnswers": [],
  "customerMemo": "추가 메모",
  "agreedTerms": true,
  "agreedPrivacy": true
}
```

`agreedTerms`와 `agreedPrivacy`는 반드시 `true`여야 합니다. `contactMethod`는 `전화` 또는 `카톡`을 사용합니다. 상품 설정이 비활성화한 입력값은 프론트에서 숨기더라도 서버가 최종 검증합니다.

응답:

```json
{
  "reservationId": 101,
  "orderCode": "VLT-NGZIZJJINTUTZM",
  "accessToken": "일회용_조회토큰",
  "publicUrl": "http://localhost:3000/reservation/VLT-NGZIZJJINTUTZM?token=일회용_조회토큰",
  "status": "승인대기",
  "estimatedAmount": 30000
}
```

### 고객 예약 상세·수정·취소·변경 요청

```http
GET  /api/public/reservations/{orderCode}?token={accessToken}
PUT  /api/public/reservations/{orderCode}?token={accessToken}
POST /api/public/reservations/{orderCode}/cancel?token={accessToken}
POST /api/public/reservations/{orderCode}/change-requests?token={accessToken}
```

수정 요청 body는 생성 요청과 같은 `UpdateRequest` 구조를 사용합니다. 결제가 시작된 뒤에는 수정할 수 없습니다.

```json
{ "reason": "개인 사정" }
```

취소 body 예시입니다.

```json
{ "type": "시간변경", "requestedDate": "2026-08-31", "requestedTime": "14:00", "reason": "일정 변경" }
```

상세 응답에는 상품 정보, 예약일시, `questions`, `preQuestionAnswers`, `topicCode`, `topicOther`, `currentSituation`, 연락처, 거절·취소 사유, 변경 요청 이력이 포함됩니다.

## 인증 API

```http
POST /api/auth/sellers/signup/otp
POST /api/auth/sellers/signup
POST /api/auth/sellers/login
```

```json
{ "phoneNumber": "010-1234-5678" }
```

OTP 요청 후 응답의 유효시간 안에 다음 회원가입을 호출합니다.

```json
{
  "phoneNumber": "010-1234-5678",
  "otpCode": "123456",
  "password": "Password123!",
  "displayName": "상담사 이름",
  "agreedTerms": true,
  "agreedPrivacy": true
}
```

```json
{ "phoneNumber": "010-1234-5678", "password": "Password123!" }
```

마지막 JSON은 로그인 body입니다. 기본 `logging` 모드에서는 OTP가 실제 SMS로 발송되지 않고 backend 로그에 개발용으로 출력됩니다.

## 모의 결제·환불 API

P3 client ID, token, iframe은 사용하지 않습니다. 금액과 상태는 DB에 기록되는 모의 데이터입니다.

```http
POST /api/payments/sessions
POST /api/payments/{paymentId}/capture
GET  /api/payments/{paymentId}
POST /api/payments/{paymentId}/refunds
GET  /api/payments/{paymentId}/refunds
GET  /api/payments/{paymentId}/refund-summary
```

```json
{ "reservationId": 101 }
```

```json
{ "sessionId": "응답의sessionId", "payerId": "mock-payer" }
```

```json
{ "amount": null, "vat": null, "taxFreeAmount": null, "reason": "셀러 예약 거절" }
```

`amount: null`은 남은 금액 전액 환불입니다. 결제 완료 예약을 셀러가 거절하면 서버가 자동으로 전액 모의 환불한 뒤 거절 상태와 거절 사유를 저장하고, 고객 알림 내용을 한 건으로 생성합니다. 자동 환불 실패 시 예약은 거절되지 않습니다. 고객 취소에는 현재 자동 환불을 연결하지 않았습니다.

## 셀러 계정 API

```http
GET  /api/seller/me
GET  /api/seller/me/account
POST /api/seller/me/account/phone-change/request
POST /api/seller/me/account/phone-change/verify
PUT  /api/seller/me/account/password
```

휴대폰 변경 요청 예시: `{ "newPhone": "010-3333-4444" }`

휴대폰 변경 OTP 검증 예시: `{ "newPhone": "010-3333-4444", "code": "123456" }`

비밀번호 변경 예시: `{ "currentPassword": "Password123!", "newPassword": "NewPassword123!" }`

## 셀러 프로필·정책·채널·공지 API

```http
PUT    /api/seller/me/profile
PUT    /api/seller/me/policy
GET    /api/seller/me/channels
POST   /api/seller/me/channels
PUT    /api/seller/me/channels/{channelId}
DELETE /api/seller/me/channels/{channelId}
GET    /api/seller/me/notices
POST   /api/seller/me/notices
PUT    /api/seller/me/notices/{noticeId}
DELETE /api/seller/me/notices/{noticeId}
```

```json
{
  "displayName": "라임 상담소",
  "profileIntro": "차분하게 상담합니다.",
  "profileImageUrl": "https://cdn.example.com/profile.png",
  "publicSlug": "lime",
  "tags": ["연애", "타로"]
}
```

```json
{ "bookingNotice": "예약 전 안내", "cancelPolicy": "취소·환불 정책", "cancelDeadlineMin": 1440 }
```

```json
{ "channelType": "INSTAGRAM", "channelUrl": "https://instagram.com/example", "channelLabel": "인스타그램", "displayOrder": 1, "active": true }
```

```json
{ "title": "휴무 안내", "content": "8월 15일은 휴무입니다." }
```

공지 종류 필드는 현재 사용하지 않습니다. 공지·외부채널 팝업은 프론트 UI이고, 실제 수정/저장은 위 PUT API가 처리합니다.

채널 type은 인스타그램, 유튜브, 블로그, 카카오채널, 오픈채팅, 틱톡, 기타 중 하나를 사용합니다. 상품 topics는 최대 3개이며, subjectEnabled가 true이면 topics를 하나 이상 보내야 합니다.

## 셀러 상품 API

```http
GET    /api/seller/me/products
POST   /api/seller/me/products
PUT    /api/seller/me/products/{productId}
PATCH  /api/seller/me/products/{productId}/activation
DELETE /api/seller/me/products/{productId}
```

```json
{
  "productType": "시간제",
  "name": "기본 상담",
  "unitPrice": 15000,
  "durationMin": 15,
  "description": "상품 설명",
  "maxQuestionCount": 0,
  "active": true,
  "options": [
    { "durationMin": 15, "unitPrice": 15000, "description": "15분 상담", "displayOrder": 1, "active": true },
    { "durationMin": 30, "unitPrice": 30000, "description": "30분 상담", "displayOrder": 2, "active": true }
  ],
  "questions": [],
  "subjectEnabled": true,
  "currentSituationEnabled": true,
  "topics": [
    { "topicCode": "LOVE", "label": "연애운", "displayOrder": 1, "active": true },
    { "topicCode": "ETC", "label": "기타", "displayOrder": 2, "active": true }
  ]
}
```

15/30/60분은 JSON 문자열 하나가 아니라 `options` 배열의 개별 DB row입니다. 질문제는 `questions` 배열과 `maxQuestionCount`를 사용합니다. 질문 항목 구조는 `{ "questionText": "질문", "required": true, "displayOrder": 1, "active": true }`입니다.

상품 활성화/비활성화:

```http
PATCH /api/seller/me/products/1/activation
```

```json
{ "active": false }
```

## 셀러 예약 시간·휴무 API

```http
GET    /api/seller/me/availability/weekly
PUT    /api/seller/me/availability/weekly
GET    /api/seller/me/availability/regular-holidays
PUT    /api/seller/me/availability/regular-holidays
DELETE /api/seller/me/availability/regular-holidays/{dayOfWeek}
GET    /api/seller/me/availability/holidays?from=2026-08-01&to=2026-08-31
POST   /api/seller/me/availability/holidays
PATCH  /api/seller/me/availability/holidays/{holidayId}/activation
DELETE /api/seller/me/availability/holidays/{holidayId}
```

```json
[
  { "dayOfWeek": 1, "startTime": "09:00", "endTime": "18:00" },
  { "dayOfWeek": 2, "startTime": "09:00", "endTime": "18:00" }
]
```

```json
{ "dayOfWeek": 7, "reason": "매주 일요일 휴무", "active": true }
```

```json
{ "holidayDate": "2026-08-15", "reason": "임시 휴무", "recurring": false, "active": true }
```

`dayOfWeek`는 월요일 1부터 일요일 7입니다. 활성 정기 휴무와 활성 임시 휴무는 공개 슬롯에서 서버가 자동 차단합니다.

## 셀러 예약·타임테이블·알림 API

```http
GET  /api/seller/me/timetable?from=2026-08-01&to=2026-08-31&status=승인대기
GET  /api/seller/me/questions?from=2026-08-01&to=2026-08-31&status=승인대기
GET  /api/seller/me/reservations/{reservationId}
GET  /api/seller/me/timetable
POST /api/seller/me/reservations/{reservationId}/approve
POST /api/seller/me/reservations/{reservationId}/reject
POST /api/seller/me/reservations/{reservationId}/complete
GET  /api/seller/me/reservations/{reservationId}/notifications
GET  /api/seller/me/change-requests
POST /api/seller/me/change-requests/{changeRequestId}/decision
```

승인 body: `{ "reason": null }`

거절 body: `{ "reason": "일정상담 불가" }`

변경 요청 결정 body: `{ "decision": "승인", "reason": "변경 가능합니다." }`

예약 상태와 금액은 응답을 그대로 사용합니다. 알림 이력은 상태 변경 시 서버가 기록한 발송 시도이며 `발송완료`, `실패`, `건너뜀` 등이 표시될 수 있습니다.

## SMS 설정

기본값은 안전한 로깅 모드입니다.

```env
SOLAPI_SMS_ENABLED=false
SOLAPI_SMS_PROVIDER=logging
```

실제 발송이 필요할 때만 다음을 설정합니다.

```env
SOLAPI_SMS_ENABLED=true
SOLAPI_SMS_PROVIDER=solapi
SOLAPI_SMS_API_KEY=본인키
SOLAPI_SMS_API_SECRET=본인시크릿
SOLAPI_SMS_SENDER_PHONE=Solapi에_등록한_발신번호
SOLAPI_SMS_AUTO_TYPE_DETECT=true
```

발신번호는 Solapi 사전 등록·인증이 필요합니다. 예약 URL이 포함된 메시지는 90byte를 넘을 수 있으므로 자동 타입 판별을 사용합니다. API Key와 Secret은 `.env`에만 넣고 Git에 올리지 않습니다.

## 상태 요약

- 예약: 생성 직후 `승인대기`, 이후 `예약확정`, `거절`, `고객취소`, `진행완료` 또는 변경/취소 요청 이력
- 결제: `결제대기`, `결제중`, `결제완료`, `결제실패`, `환불완료`
- 환불: `처리중`, `완료`, `실패`
- 변경 요청: `요청`, `승인`, `거절`

상세 응답 schema는 Swagger에서 확인하세요. 프론트는 서버가 내려준 상품 가격, 예약 가능 여부, 상태, 질문과 답변을 기준으로 화면을 구성해야 합니다.

## 전체 엔드포인트 체크리스트

아래 목록이 현재 컨트롤러에 구현된 공개 엔드포인트 전체입니다.

### 인증

| Method | Path |
|---|---|
| POST | /api/auth/sellers/signup/otp |
| POST | /api/auth/sellers/signup |
| POST | /api/auth/sellers/login |

### 고객 공개

| Method | Path |
|---|---|
| GET | /api/public/sellers/{key}/page |
| GET | /api/public/sellers/{key}/availability |
| POST | /api/public/sellers/{key}/reservations |
| GET | /api/public/reservations/{orderCode} |
| PUT | /api/public/reservations/{orderCode} |
| POST | /api/public/reservations/{orderCode}/cancel |
| POST | /api/public/reservations/{orderCode}/change-requests |

### 셀러 관리

| Method | Path |
|---|---|
| GET | /api/seller/me |
| PUT | /api/seller/me/profile |
| POST | /api/seller/me/profile/image |
| PUT | /api/seller/me/policy |
| GET/POST | /api/seller/me/channels |
| PUT/DELETE | /api/seller/me/channels/{channelId} |
| GET/POST | /api/seller/me/notices |
| PUT/DELETE | /api/seller/me/notices/{noticeId} |
| GET/POST | /api/seller/me/products |
| PUT/DELETE | /api/seller/me/products/{productId} |
| PATCH | /api/seller/me/products/{productId}/activation |
| GET/PUT | /api/seller/me/availability/weekly |
| GET/POST | /api/seller/me/availability/holidays |
| PATCH/DELETE | /api/seller/me/availability/holidays/{holidayId}/activation |
| GET/PUT | /api/seller/me/availability/regular-holidays |
| DELETE | /api/seller/me/availability/regular-holidays/{dayOfWeek} |
| GET | /api/seller/me/timetable |
| GET | /api/seller/me/questions |
| GET | /api/seller/me/reservations/{reservationId} |
| GET | /api/seller/me/reservations/{reservationId}/notifications |
| POST | /api/seller/me/reservations/{reservationId}/approve |
| POST | /api/seller/me/reservations/{reservationId}/reject |
| POST | /api/seller/me/reservations/{reservationId}/complete |
| GET | /api/seller/me/change-requests |
| POST | /api/seller/me/change-requests/{changeRequestId}/decision |
| GET | /api/seller/me/cancellation-requests |
| GET | /api/seller/me/cancellation-requests/{changeRequestId} |
| POST | /api/seller/me/cancellation-requests/{changeRequestId}/decision |

### 셀러 계정

| Method | Path |
|---|---|
| GET | /api/seller/me/account |
| POST | /api/seller/me/account/phone-change/request |
| POST | /api/seller/me/account/phone-change/verify |
| PUT | /api/seller/me/account/password |

### 모의 결제·환불

| Method | Path |
|---|---|
| POST | /api/payments/sessions |
| POST | /api/payments/{paymentId}/capture |
| GET | /api/payments/{paymentId} |
| POST | /api/payments/{paymentId}/refunds |
| GET | /api/payments/{paymentId}/refunds |
| GET | /api/payments/{paymentId}/refund-summary |

### 호환용 레거시 거절 API

POST /api/reservations/{reservationId}/reject도 남아 있습니다. 이 경로는 JWT가 아니라 X-Seller-Id 헤더를 사용하는 이전 호환 API이므로 새 프론트는 사용하지 말고 셀러 전용 거절 API를 사용하세요. 두 경로 모두 거절 사유 저장·자동 모의 환불·통합 알림을 수행합니다.

## DTO 필드 기준

### 셀러 상품 요청

productType, name, unitPrice, durationMin, description, maxQuestionCount, active, options, questions, subjectEnabled, currentSituationEnabled, topics

- options[]: durationMin, unitPrice, description, displayOrder, active
- questions[]: questionText, required, displayOrder, active
- topics[]: topicCode, label, displayOrder, active
- 상품 수정은 전체 상품 PUT입니다. 옵션/질문/주제 개별 수정 endpoint는 없고 상품 PUT의 배열로 함께 저장합니다.

### 프로필 이미지 업로드

셀러 인증 토큰으로 multipart 요청을 보냅니다.

```http
POST /api/seller/me/profile/image
Authorization: Bearer {sellerToken}
Content-Type: multipart/form-data
```

form-data의 필드명은 `file`이며 JPG, PNG, WEBP, GIF 형식과 5MB 이하 파일을 지원합니다.

```json
{
  "profileImageUrl": "http://localhost:8080/uploads/profile/1/7d0...png",
  "originalFilename": "profile.png",
  "contentType": "image/png",
  "size": 123456
}
```

반환된 `profileImageUrl`을 기존 `PUT /api/seller/me/profile` 요청의 `profileImageUrl`에 넣어 저장합니다. 고객 공개 페이지 `GET /api/public/sellers/{key}/page`의 `profileImageUrl`에서 같은 URL이 내려옵니다. 현재는 로컬 파일 저장 방식입니다.

### 취소 요청 상세·처리

기존 `change-requests` API는 시간 변경 요청과의 호환을 위해 유지합니다. 취소 요청 화면은 아래 전용 API를 사용합니다.

```http
GET  /api/seller/me/cancellation-requests?status=요청    // 취소 요청 목록 조회
GET  /api/seller/me/cancellation-requests/{changeRequestId}  // 취소 요청 상세 조회
POST /api/seller/me/cancellation-requests/{changeRequestId}/decision  // 취소 요청 승인·거절 처리
```

결정 요청 body:

```json
{ "decision": "승인", "reason": "취소 승인" }
```

`decision`은 `승인` 또는 `거절`입니다. 상세 응답에는 고객명, 요청일시, 접수일시, 취소 사유, 예약일시, 상품 유형·명, 상담 시간·질문 개수·상담 방식, 연락처, 알림 전화번호, 결제 ID·금액, 질문제 질문 내용, 사전 질문 답변, 처리 결과와 처리일시가 포함됩니다. `receivedAt`은 서버가 요청을 접수한 시각이며 현재 고객 요청을 받은 시각과 동일한 순간에 기록됩니다.

취소 승인 시 결제 상태가 `결제완료`이면 서버가 전액 모의 환불을 먼저 완료한 뒤 예약을 `고객취소`로 변경합니다. 환불 실패 시 취소 승인도 처리되지 않습니다. 환불이 완료되면 환불 금액을 포함한 SMS 발송 이력이 생성됩니다.

### 예약 생성·수정 요청

productId, productOptionId, customerName, contactMethod, contactValue, notifyPhone, reservedDate, reservedTime, durationMin, questionCount, questionContents, topicCode, topicOther, currentSituation, preQuestionAnswers, customerMemo, agreedTerms, agreedPrivacy

- 시간제는 productOptionId, reservedTime, durationMin을 사용하고 questionCount는 null입니다.
- 질문제는 questionCount, questionContents를 사용하고 reservedTime, durationMin은 null입니다.
- questionContents는 질문 개수와 같은 길이의 배열입니다.
- preQuestionAnswers는 사전 질문 답변 배열이며 no와 answer 또는 content를 사용할 수 있습니다.

### 결제 요청

- 세션 생성: reservationId
- 승인: sessionId, payerId
- 환불: amount, vat, taxFreeAmount, reason
- 환불 응답: refundId, paymentId, providerRefundId, amount, vat, taxFreeAmount, fee, reason, status, failureCode, failureMessage, requestedAt, completedAt

### 응답 주요 필드

- 상품 응답: productId, productType, name, durationMin, unitPrice, description, displayOrder, maxQuestionCount, active, subjectEnabled, currentSituationEnabled, options, questions, topics
- 예약 상세: reservationId, orderCode, status, statusLabel, 고객/상품/예약일시, questionCount, questions, preQuestionAnswers, topicCode, topicOther, currentSituation, customerMemo, 연락처, rejectedReason, cancelReason, requestedAt, approvedAt, changeRequests
- 계정: sellerId, phoneNumber, displayName, joinedAt
- 알림: reservationId, recipientPhone, channel, type, templateId, payload, status, providerMessageId, failureMessage, attempts, requestedAt, sentAt

### 시간 옵션

시간제 상품의 시간과 가격은 `GET /api/seller/me/products` 및 `GET /api/public/sellers/{key}/page` 응답의 `options` 배열을 사용합니다. 각 항목은 `id`, `durationMin`, `unitPrice`, `description`, `active`를 가지며, 고객 예약 요청에서는 선택한 옵션의 `id`를 `productOptionId`로 보냅니다. 15/30/60분을 프론트에 고정하지 않습니다.
