# Violet API 명세

프론트엔드 연동 기준 문서입니다. 기본 주소는 `http://localhost:8080`이며 Swagger UI는 `http://localhost:8080/swagger-ui/index.html`, OpenAPI JSON은 `http://localhost:8080/v3/api-docs`입니다. Riido 초기 ERD 대비 현재 DB 변경은 [`DB_SCHEMA_HANDOFF.md`](DB_SCHEMA_HANDOFF.md)를 참고하세요.

## 공통 규칙

- 요청/응답 형식은 `application/json`입니다.
- 날짜는 `yyyy-MM-dd`, 시간은 `HH:mm`입니다.
- `/api/seller/me/**`는 `Authorization: Bearer {sellerAccessToken}`이 필요합니다.
- `/api/public/**`는 고객 로그인 없이 호출합니다.
- 고객 예약의 상세·수정·취소·변경 요청에는 `?token={accessToken}`이 필요합니다.
- 고객 결제 세션 생성·승인·조회에는 예약 생성 응답의 값을 `X-Reservation-Token: {accessToken}` 헤더로 보냅니다.
- 직접 환불 요청(`POST /api/payments/{paymentId}/refunds`)은 해당 결제의 셀러 JWT가 필요합니다. 셀러 거절·취소 승인에서 발생하는 전액 환불은 내부 서비스가 소유권을 확인한 뒤 호출합니다.
- 에러는 HTTP 상태 코드와 `{ "message": "설명" }` 형태입니다.
- 전화번호는 예약 입력과 휴대폰 변경에서 `010-0000-0000` 형식을 사용합니다.

## 고객 화면 연계 순서

```text
셀러 공개 페이지 조회
  → 상품/옵션/질문/주제 표시
  → 날짜별 예약 가능 슬롯 조회
  → 고객 입력(주제·현재 상황·사전 답변·연락처·동의)으로 예약 생성
  → 결제 세션 생성
  → mock이면 즉시 승인 API, point3이면 P3 결제창 완료 후 승인 API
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

서버가 주간 운영시간, 정기 휴무, 활성 임시 휴무, 상품 활성화 여부, 기존 예약을 계산합니다. 각 슬롯은 호환용 `date`, `time`, `endDate`, `endTime`과 날짜를 포함한 `startsAt`, `endsAt`, `durationMin`, `available`, `reason`을 반환합니다. 익일 영업시간 때문에 날짜가 바뀔 수 있으므로 새 프론트는 `startsAt`과 `endsAt`을 우선 사용합니다. 프론트는 서버가 반환한 값으로 시작~종료 시간을 표시하고 예약 가능 여부를 자체 하드코딩하지 않습니다.

예약 시작 시간 간격은 셀러의 모든 활성 시간제 상품에 속한 활성 상담시간 옵션을 기준으로 서버가 계산합니다. 모든 시간이 15의 배수이면 15분 간격, 하나라도 15의 배수가 아니면 10분 간격입니다. 상담시간 자체는 5분 단위로 등록할 수 있지만 MVP의 시작 시간 최소 노출 간격은 10분입니다.

```json
{ "date": "2026-08-30", "time": "21:15:00", "endTime": "21:45:00", "durationMin": 30, "available": true, "reason": null }
```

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
  "status": "결제대기",
  "estimatedAmount": 30000
}
```

### 고객 예약 상세·수정·취소·변경 요청

```http
GET  /api/public/reservations/{orderCode}?token={accessToken}
PUT  /api/public/reservations/{orderCode}?token={accessToken}
PUT  /api/public/reservations/{orderCode}/schedule?token={accessToken}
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

결제 완료 후 `승인대기` 상태에서는 아래 전용 API로 셀러 승인 없이 일정을 바로 변경합니다. 시간제는 날짜와 시간을 모두 보내고, 질문제는 날짜만 보내며 `reservedTime`은 생략합니다. 시간제 변경은 셀러 영업시간·휴무일·기존 예약과의 중복을 서버가 검증합니다. 상품, 옵션, 결제 금액, 결제 세션은 변경하지 않습니다.

```http
PUT /api/public/reservations/{orderCode}/schedule?token={accessToken}
```

시간제 body:

```json
{ "reservedDate": "2026-08-31", "reservedTime": "14:00" }
```

질문제 body:

```json
{ "reservedDate": "2026-08-31" }
```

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

## 결제·환불 API

서버의 `PAYMENT_MODE=mock|point3` 설정만 바꾸면 같은 API가 모의 결제 또는 P3 실결제로 동작합니다. P3 Access Token은 백엔드 환경변수 `POINT3_ACCESS_TOKEN`에만 보관합니다. P3 `client_id`는 백엔드 환경변수 `POINT3_CLIENT_ID`에 설정하며, 백엔드는 결제 세션 생성 응답의 `clientId`와 일치하는지 확인한 뒤 프론트에 전달합니다.

```http
POST /api/payments/sessions
POST /api/payments/{paymentId}/capture
GET  /api/payments/{paymentId}
POST /api/payments/{paymentId}/fortune
POST /api/payments/{paymentId}/refunds
GET  /api/payments/{paymentId}/refunds
GET  /api/payments/{paymentId}/refund-summary
```

```json
{ "reservationId": 101 }
```

위 세션 생성과 아래 승인·조회 요청에는 `X-Reservation-Token` 헤더가 필수입니다. 세션 응답에는 `paymentMode`(`mock` 또는 `point3`)와 `clientCheckoutRequired`가 포함됩니다. `false`이면 P3 화면 없이 승인 API를 즉시 호출하고, `true`이면 응답의 `sessionId`와 `clientId`로 P3 결제창을 완료한 뒤 승인 API를 호출합니다.

point3 세션 응답의 `payerId`가 `null`이면 첫 결제로 보고 SDK `customerKey`에 `ANONYMOUS`를, 값이 있으면 재결제로 보고 그 값을 사용합니다. 이 값은 예약 시 입력한 알림 전화번호로 기존 `customer`를 찾은 결과입니다. 결제 완료 후에는 기존 저장값이 없는 고객에게만 P3 세션에서 검증한 `payerId`를 저장하며, 기존 값과 다르면 자동으로 덮어쓰지 않고 승인을 중단합니다.

```json
{
  "paymentId": 10,
  "reservationId": 101,
  "paymentMode": "mock",
  "clientCheckoutRequired": false,
  "sessionId": "mock-session-...",
  "clientId": "violet-mock",
  "status": "생성"
}
```

P3 SDK 방식에서는 `orderId=sessionId`, `orderName=productName`을 사용합니다. 결제창의 성공 URL 이동만으로 결제 성공 처리하면 안 됩니다.

```json
{ "sessionId": "응답의sessionId", "payerId": "P3 결제창에서 받은 payerId" }
```

mock에서는 `sessionId`만 보내면 즉시 모의 승인됩니다. point3에서는 프론트가 결제창에서 받은 `orderId/sessionId`와 필수 `payerId`를 보내면 백엔드가 저장된 세션 및 P3 조회값과 대조한 뒤 승인 API를 호출합니다. SDK 성공 콜백의 세션이 `committed`이면 승인하고, 이미 `processing`이면 같은 세션으로 멱등 승인 재호출을 허용합니다. `payerId`는 P3 승인 API 본문에는 전달하지 않습니다.

결제 완료 화면에서 오늘의 카드를 선택할 때는 아래 API를 호출합니다. `selectedPosition`은 화면의 왼쪽부터 `1`, `2`, `3`이며 `X-Reservation-Token` 헤더가 필수입니다. 서버는 `결제완료` 상태에서만 카드 1장을 무작위로 확정하고 결제 건당 1개만 저장합니다. 같은 결제로 다시 요청하면 위치나 결과를 바꾸지 않고 최초 결과를 그대로 반환하므로 네트워크 재시도에 안전합니다. 이 API는 문자 링크의 예약 정보 확인 화면이 아니라 결제 직후 완료 화면에서만 사용합니다.

```http
POST /api/payments/10/fortune
X-Reservation-Token: <reservation accessToken>
Content-Type: application/json

{ "selectedPosition": 2 }
```

```json
{
  "paymentId": 10,
  "selectedPosition": 2,
  "cardCode": "THE_STAR",
  "cardNameKo": "별",
  "cardNameEn": "THE STAR",
  "message": "천천히 좋은 흐름이 열리고 있어요. 지금 품고 있는 기대와 가능성을 믿고 한 걸음 더 나아가보세요.",
  "keywords": ["희망", "회복", "영감"],
  "drawnAt": "2026-09-11T12:34:56"
}
```

카드 이미지와 선택·뒤집기 애니메이션은 프론트 정적 자산/화면 책임입니다. 프론트는 `cardCode`를 `WHEEL_OF_FORTUNE`, `THE_STAR`, `THE_SUN` 이미지에 매핑합니다.

```json
{ "amount": null, "vat": null, "taxFreeAmount": null, "reason": "셀러 예약 거절" }
```

`amount: null`은 남은 금액 전액 환불입니다. 환불은 현재 서버 모드가 아니라 결제 생성 시 저장된 `paymentMode`로 라우팅되므로 모드 전환 후에도 과거 결제를 올바른 제공자로 환불합니다. P3 처리 결과가 불명확하면 같은 idempotency key를 보존하고 조회·재개로 복구합니다. 결제 완료 예약을 셀러가 거절하거나 승인 대기 고객이 취소하면 서버가 전액 환불을 먼저 완료한 뒤 예약 상태와 알림을 변경합니다. 자동 환불이 완료되지 않으면 예약 상태를 바꾸지 않습니다.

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
{ "channelType": "인스타그램", "channelUrl": "https://instagram.com/example", "channelLabel": "인스타그램", "displayOrder": 1, "active": true, "representative": true }
```

`representative`는 대표 문의 채널 여부입니다. 활성 채널 중 최대 2개까지 설정할 수 있으며, 대표 채널을 별도로 지정하지 않은 첫 등록 시 첫 활성 채널이 자동으로 대표가 됩니다. 대표 채널을 삭제하거나 비활성화해 대표가 없어지면 남은 활성 채널 중 가장 먼저 등록한 채널이 자동 승계합니다. 고객 페이지의 `channels`에도 `representative`가 포함되므로 채널 바로가기의 대표 표식과 예약 화면의 문의 플로팅 버튼에서 같은 응답을 사용할 수 있습니다.

셀러 채널 조회·등록·수정 응답에는 `channelId`, `sellerId`, `channelType`, `channelUrl`, `channelLabel`, `active`, `representative`, `displayOrder`가 포함됩니다. 기존 연동은 요청 body와 응답 모델에 `representative`를 추가해야 합니다.

```json
{ "title": "휴무 안내", "content": "8월 15일은 휴무입니다." }
```

공지 종류 필드는 현재 사용하지 않습니다. 공지·외부채널 팝업은 프론트 UI이고, 실제 수정/저장은 위 PUT API가 처리합니다.

채널 type은 인스타그램, 유튜브, 블로그, 카카오채널, 오픈채팅, 틱톡, 기타 중 하나를 사용합니다. 문의 채널은 최대 5개, 대표 문의 채널은 최대 2개입니다. 상품 topics는 최대 3개이며, subjectEnabled가 true이면 topics를 하나 이상 보내야 합니다.

## 셀러 상품 API

```http
GET    /api/seller/me/products
POST   /api/seller/me/products
PUT    /api/seller/me/products/{productId}
PATCH  /api/seller/me/products/{productId}/activation
DELETE /api/seller/me/products/{productId}
```

상품 삭제는 진행 중인 예약이 없을 때 실제 삭제합니다. 취소·거절·진행완료 및 결제기한이 지난 미결제 예약은 상품/옵션 FK만 해제하고 예약·결제 이력과 예약 당시 스냅샷을 보존합니다. 결제기한이 남은 `결제대기`, `승인대기`, `예약확정`이 하나라도 있으면 400과 함께 삭제 불가 사유를 반환합니다.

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
    { "id": null, "durationMin": 15, "unitPrice": 15000, "description": "15분 상담", "displayOrder": 1, "active": true },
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

상담 시간은 5~1440분 범위의 5분 단위입니다. 15/30/60분은 JSON 문자열 하나가 아니라 `options` 배열의 개별 DB row입니다. 상품 수정 시 기존 옵션은 응답으로 받은 `id`를 다시 보내야 하며, 신규 옵션만 `id: null`로 보냅니다. 삭제한 옵션은 과거 예약 참조를 위해 서버가 비활성화합니다. 질문제는 `questions` 배열과 `maxQuestionCount`를 사용합니다. 질문 항목 구조는 `{ "questionText": "질문", "required": true, "displayOrder": 1, "active": true }`입니다.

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
GET    /api/seller/me/availability/settings?from=2026-08-01&to=2026-08-31
GET    /api/seller/me/availability/slot-interval
GET    /api/seller/me/availability/regular-holidays
PUT    /api/seller/me/availability/regular-holidays
PUT    /api/seller/me/availability/regular-holidays/bulk
DELETE /api/seller/me/availability/regular-holidays/{dayOfWeek}
GET    /api/seller/me/availability/holidays?from=2026-08-01&to=2026-08-31
POST   /api/seller/me/availability/holidays
PATCH  /api/seller/me/availability/holidays/{holidayId}/activation
DELETE /api/seller/me/availability/holidays/{holidayId}
```

```json
[
  { "dayOfWeek": 1, "startTime": "09:00", "endTime": "18:00", "endNextDay": false },
  { "dayOfWeek": 2, "startTime": "20:00", "endTime": "01:00", "endNextDay": true }
]
```

```json
{ "dayOfWeek": 7, "reason": "매주 일요일 휴무", "active": true }
```

```json
{ "holidayDate": "2026-08-15", "reason": "임시 휴무", "recurring": false, "active": true }
```

`dayOfWeek`는 월요일 1부터 일요일 7입니다. 활성 정기 휴무와 활성 임시 휴무는 시간제 슬롯과 질문제 예약 날짜에서 서버가 자동 차단합니다.

정기 휴무 복수 선택은 `{ "daysOfWeek": [1, 5] }`를 `/regular-holidays/bulk`로 보내 전체 교체합니다. `availability/settings`는 주간 시간, 정기·임시 휴무와 `slotIntervalMin`을 한 번에 반환하므로 통합 설정 화면에서 사용합니다.

운영시간 축소나 휴무 활성화로 `결제대기`, `승인대기`, `예약확정` 상태의 기존 예약이 무효화될 경우 서버는 400으로 저장을 거절합니다. 프론트는 응답 메시지를 보여주고 해당 예약을 먼저 처리하도록 안내해야 합니다. 서버가 기존 예약을 자동 취소하지는 않습니다.

## 셀러 예약·타임테이블·알림 API

```http
GET  /api/seller/me/timetable?from=2026-08-01&to=2026-08-31&status=승인대기
GET  /api/seller/me/questions?from=2026-08-01&to=2026-08-31&status=승인대기
GET  /api/seller/me/reservations/{reservationId}
GET  /api/seller/me/reservation-applications?status=승인대기&productType=시간제&page=0&size=20
GET  /api/seller/me/request-summary
POST /api/seller/me/reservations/{reservationId}/approve
POST /api/seller/me/reservations/{reservationId}/reject
POST /api/seller/me/reservations/{reservationId}/complete
GET  /api/seller/me/reservations/{reservationId}/notifications
GET  /api/seller/me/change-requests
POST /api/seller/me/change-requests/{changeRequestId}/decision
```

승인 body: `{ "reason": null }`

구조화된 거절 body: `{ "reasonCode": "TIME_UNAVAILABLE", "message": "21시 이후에는 상담 가능합니다." }`

`reasonCode`는 `TIME_UNAVAILABLE`, `CANNOT_PROCEED`, `OTHER` 중 하나입니다. `OTHER`는 `message`가 필수입니다. 기존 `{ "reason": "일정상담 불가" }` 형식도 호환됩니다. 거절 사유와 메시지는 결제 여부와 관계없이 고객 알림에 포함됩니다.

`request-summary` 응답은 `{ "pendingReservationCount": 2, "pendingCancellationCount": 2 }`이고, 상단 두 탭의 배지에 사용합니다. `reservation-applications`는 `items`, `page`, `size`, `totalElements`, `totalPages`를 반환하며 기본 상태는 `승인대기`입니다. 각 item에는 `reservationId`, `status`, `statusLabel`, `productType`, `productName`, `reservedDate`, `reservedTime`, `durationMin`, `questionCount`, `contactMethod`, `requestedAt`이 포함됩니다. 상세 화면은 item의 `reservationId`로 기존 예약 상세 API를 호출합니다.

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

- 예약: 생성 직후 `결제대기`, 결제 완료 시 `승인대기`, 이후 `예약확정`, `거절`, `고객취소`, `진행완료` 또는 변경/취소 요청 이력
- 결제: `생성`, `처리중`, `결제완료`, `결제실패`, `환불완료`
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
| PUT | /api/public/reservations/{orderCode}/schedule |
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
| GET | /api/seller/me/availability/settings |
| GET | /api/seller/me/availability/slot-interval |
| GET/PUT | /api/seller/me/availability/weekly |
| GET/POST | /api/seller/me/availability/holidays |
| PATCH | /api/seller/me/availability/holidays/{holidayId}/activation |
| DELETE | /api/seller/me/availability/holidays/{holidayId} |
| GET/PUT | /api/seller/me/availability/regular-holidays |
| PUT | /api/seller/me/availability/regular-holidays/bulk |
| DELETE | /api/seller/me/availability/regular-holidays/{dayOfWeek} |
| GET | /api/seller/me/reservation-applications |
| GET | /api/seller/me/request-summary |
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

### 결제·환불

| Method | Path |
|---|---|
| POST | /api/payments/sessions |
| POST | /api/payments/{paymentId}/capture |
| GET | /api/payments/{paymentId} |
| POST | /api/payments/{paymentId}/fortune |
| POST | /api/payments/{paymentId}/refunds |
| GET | /api/payments/{paymentId}/refunds |
| GET | /api/payments/{paymentId}/refund-summary |

### 호환용 레거시 거절 API

`POST /api/reservations/{reservationId}/reject`도 남아 있습니다. 이 경로 역시 셀러 JWT가 필수이며 서버가 JWT의 sellerId로 소유권을 확인합니다. 새 프론트는 셀러 전용 거절 API를 우선 사용하세요. 두 경로 모두 거절 사유 저장·자동 환불·통합 알림을 수행합니다.

## DTO 필드 기준

### 셀러 상품 요청

productType, name, unitPrice, durationMin, description, maxQuestionCount, active, options, questions, subjectEnabled, currentSituationEnabled, topics

- options[]: id(수정 시 기존 옵션만), durationMin, unitPrice, description, displayOrder, active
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

결제 완료 후 승인 대기 중인 예약에서 고객이 취소하면 셀러 승인 없이 서버가 원 결제 제공자(mock 또는 P3)의 전액 환불을 먼저 완료한 뒤 예약을 즉시 `고객취소`로 변경합니다. 환불이 완료되지 않으면 예약 상태를 바꾸지 않습니다. 예약 확정 후 고객 취소는 취소 요청으로 접수되며, 셀러가 승인할 때 결제 상태가 `결제완료`이면 원 결제 제공자의 전액 환불을 먼저 완료한 뒤 예약을 `고객취소`로 변경합니다. 결제 전 `결제대기` 예약 또는 결제 실패 예약은 환불 없이 즉시 고객 취소로 처리됩니다.

### 예약 생성·수정 요청

productId, productOptionId, customerName, contactMethod, contactValue, notifyPhone, reservedDate, reservedTime, durationMin, questionCount, questionContents, topicCode, topicOther, currentSituation, preQuestionAnswers, customerMemo, agreedTerms, agreedPrivacy

- 시간제는 productOptionId, reservedTime, durationMin을 사용하고 questionCount는 null입니다.
- 질문제는 questionCount, questionContents를 사용하고 reservedTime, durationMin은 null입니다.
- questionContents는 질문 개수와 같은 길이의 배열입니다.
- questionContents 각 항목은 중복되지 않은 1부터 questionCount까지의 no와 공백이 아닌 content가 필수이며, content는 2000자 이내입니다.
- preQuestionAnswers는 사전 질문 답변 배열이며 no와 answer 또는 content를 사용할 수 있습니다.
- 생성 응답의 estimatedAmount, paymentExpiresAt, accessTokenExpiresAt은 서버가 확정한 값입니다. 프론트에서 상품 가격을 다시 계산해 결제 금액으로 사용하지 않습니다.

### 결제 요청

- 세션 생성: `X-Reservation-Token` 헤더, reservationId
- 승인: `X-Reservation-Token` 헤더, sessionId, point3에서는 필수 payerId(mock은 생략 가능)
- 결제 응답: paymentId, reservationId, paymentMode, clientCheckoutRequired, sessionId, clientId, payerId, productName, 금액·세금, status, 결과 코드·메시지, capturedAt
- 환불: amount, vat, taxFreeAmount, reason
- 환불 응답: refundId, paymentId, providerRefundId, amount, vat, taxFreeAmount, fee, reason, status, failureCode, failureMessage, requestedAt, completedAt

### 응답 주요 필드

- 상품 응답: productId, productType, name, durationMin, unitPrice, description, displayOrder, maxQuestionCount, active, subjectEnabled, currentSituationEnabled, options, questions, topics
- 예약 가능 시간: date, time, endDate, endTime, startsAt, endsAt, durationMin, available, reason
- 질문제 예약 가능 날짜: `GET /api/public/sellers/{key}/available-dates?productId={id}&from=YYYY-MM-DD&to=YYYY-MM-DD`. 응답은 date, available, reason이며 최대 63일 범위입니다.
- 공개 문의 채널: type, label, url, representative
- 예약 상세: reservationId, orderCode, status, statusLabel, 고객/상품/예약일시, questionCount, questions, preQuestionAnswers, topicCode, topicOther, currentSituation, customerMemo, 연락처, rejectedReason, rejectionReasonCode, rejectionMessage, rejectedAt, cancelReason, requestedAt, approvedAt, estimatedAmount, paymentExpiresAt, accessTokenExpiresAt, changeRequests
- 계정: sellerId, phoneNumber, displayName, joinedAt
- 알림: reservationId, recipientPhone, channel, type, templateId, payload, status, providerMessageId, failureMessage, attempts, requestedAt, sentAt

### 시간 옵션

시간제 상품의 시간과 가격은 `GET /api/seller/me/products` 및 `GET /api/public/sellers/{key}/page` 응답의 `options` 배열을 사용합니다. 각 항목은 `id`, `durationMin`, `unitPrice`, `description`, `active`를 가지며, 고객 예약 요청에서는 선택한 옵션의 `id`를 `productOptionId`로 보냅니다. 15/30/60분을 프론트에 고정하지 않습니다.

## 예약 무결성 규칙

- 과거 날짜·시간은 가능 시간 조회와 예약 생성/수정 양쪽에서 거절합니다.
- 시간제 가능 시간 API에 질문제 상품을 넣으면 400이며, 질문제는 available-dates API를 사용합니다.
- 결제 대기 슬롯은 기본 15분(`RESERVATION_PAYMENT_HOLD_MINUTES`) 동안만 점유합니다. 만료된 예약은 슬롯 충돌 계산에서 제외되고 결제 세션 생성/승인이 거절됩니다.
- 상품명·유형·옵션 설명·결제 금액은 예약 생성/수정 시 스냅샷으로 저장되므로 이후 상품 편집이 과거 예약과 결제 금액을 바꾸지 않습니다.
- 예약 링크는 `APP_ACCESS_TOKEN_TTL_MINUTES`가 지난 뒤 조회·수정·결제에 사용할 수 없습니다.
