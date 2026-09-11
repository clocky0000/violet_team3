# 결제·환불 연동 명세

이 문서는 프론트엔드가 Violet 백엔드 결제 API를 연결할 때 필요한 계약과 운영 설정을 정리합니다. 프론트엔드는 P3 결제창 SDK만 직접 사용하며, P3 REST API의 세션 생성·조회·승인·환불은 반드시 백엔드가 호출합니다. 금액은 모두 원(KRW) 단위 정수입니다.

## 1. 결제 모드 전환

결제 모드는 토큰 유무가 아니라 `PAYMENT_MODE`로 명시합니다. 환경 변수는 애플리케이션 시작 시 읽으므로 값을 바꾼 뒤 백엔드를 재시작해야 합니다.

| 환경 변수 | 필수 조건 | 기본값 | 역할 |
| --- | --- | --- | --- |
| `PAYMENT_MODE` | 항상 | 로컬/dev `mock`, prod는 필수 | 새 결제에 사용할 구현. `mock` 또는 `point3` |
| `POINT3_CLIENT_ID` | `PAYMENT_MODE=point3` | 없음 | P3 대시보드에서 발급받은 `client-...` 형식의 SDK 공개 식별값. 백엔드가 결제 응답으로 프론트에 전달 |
| `POINT3_ACCESS_TOKEN` | `PAYMENT_MODE=point3` | 없음 | P3 서버 API용 Bearer 토큰. 서버에만 저장 |
| `POINT3_API_URL` | 선택 | `https://api.point3.io` | P3 API base URL. P3가 별도 환경을 제공한 경우에만 변경 |
| `POINT3_CONNECT_TIMEOUT` | 선택 | `3s` | P3 연결 timeout |
| `POINT3_READ_TIMEOUT` | 선택 | `10s` | P3 응답 읽기 timeout |

P3의 `client_id`는 대시보드에서 발급받아 `POINT3_CLIENT_ID`에 설정합니다. P3 결제 세션 생성 응답의 `clientId`가 설정값과 정확히 같은지 백엔드가 검증한 뒤 그 응답값을 프론트엔드에 전달합니다. `clientId`는 SDK 초기화용 공개 식별값이고, `POINT3_ACCESS_TOKEN`은 외부에 공개하면 안 되는 서버 비밀입니다.

### 모의 결제 켜기

```dotenv
PAYMENT_MODE=mock
POINT3_ACCESS_TOKEN=
```

P3 호출 없이 세션 생성, 승인, 부분·전액 환불을 같은 백엔드 API로 처리합니다. 세션 응답의 `clientCheckoutRequired`가 `false`이므로 프론트엔드는 P3 SDK를 열지 않고 즉시 백엔드 승인 API를 호출합니다.

### 실제 P3 결제 켜기

```dotenv
PAYMENT_MODE=point3
POINT3_API_URL=https://api.point3.io
POINT3_CLIENT_ID=<P3 대시보드에서 발급한 client_id>
POINT3_ACCESS_TOKEN=<P3 대시보드에서 발급한 활성 토큰>
```

`point3` 모드에서 토큰이 비어 있으면 설정 오류로 애플리케이션 시작이 실패합니다. 로컬 실행은 위 환경 변수를 IDE/셸에 넣고 프로세스를 다시 시작합니다. Docker Compose는 `backend/.env`를 수정하고 `backend` 디렉터리에서 다음처럼 backend 컨테이너를 재생성해야 변경값이 반영됩니다.

`prod` 프로필과 `docker-compose.aws.yml`은 `PAYMENT_MODE` 누락 시 시작하지 않도록 구성되어 있습니다. 운영 환경에서 설정 누락 때문에 모의 결제가 켜지는 것을 방지하기 위한 동작입니다.

```bash
docker compose up -d --force-recreate backend
```

결제 생성 시 선택된 제공자(`mock` 또는 `point3`)는 결제 레코드에 저장됩니다. 이후 승인·조회·자동 환불·수동 환불은 현재 `PAYMENT_MODE`가 아니라 해당 결제가 생성된 제공자로 라우팅됩니다. 따라서 모드 변경은 **새 결제에만** 적용됩니다. `mock`으로 되돌린 뒤에도 기존 P3 결제의 조회나 환불이 남아 있다면 `POINT3_ACCESS_TOKEN`을 유지해야 합니다.

## 2. 인증과 공통 규칙

고객용 결제 API는 예약 생성 응답에서 받은 원문 `accessToken`을 다음 헤더로 보냅니다.

```http
X-Reservation-Token: <reservation accessToken>
```

예약 토큰을 query string에 넣지 않습니다. `X-Reservation-Token`은 필수이며, 전달된 토큰이 해당 결제의 예약과 맞지 않으면 존재 여부를 노출하지 않도록 `404`가 반환됩니다. P3는 성공 URL에 `payerId`를 추가할 수 있으므로 이를 분석 도구나 로그로 재전송하지 말고 승인 요청에 사용합니다. 백엔드는 P3 세션과 대조한 값만 결제 기록에 저장합니다.

셀러 환불 API는 로그인 응답의 JWT를 사용합니다.

```http
Authorization: Bearer <seller accessToken>
```

JSON 요청에는 `Content-Type: application/json`을 사용합니다. 백엔드 오류 본문은 다음 형태입니다.

```json
{
  "timestamp": "2026-09-10T12:34:56.789",
  "message": "사용자에게 표시할 수 있는 오류 설명"
}
```

주요 HTTP 상태는 `400`(입력값/현재 상태 오류), `401` 또는 `403`(셀러 인증 오류), `404`(리소스 없음·예약 토큰 불일치·소유권 불일치), `502`(결제 제공자의 확정 오류), `503`(제공자 결과 미확정)입니다. `503`을 받은 승인 요청은 같은 결제를 조회해 최종 상태를 확인합니다.

## 3. 프론트엔드용 백엔드 API

| 기능 | 메서드와 경로 | 인증 |
| --- | --- | --- |
| 결제 세션 생성 | `POST /api/payments/sessions` | `X-Reservation-Token` |
| 결제 승인 | `POST /api/payments/{paymentId}/capture` | `X-Reservation-Token` |
| 결제 상태 조회/복구 | `GET /api/payments/{paymentId}` | `X-Reservation-Token` |
| 오늘의 카드 뽑기 | `POST /api/payments/{paymentId}/fortune` | `X-Reservation-Token` |
| 환불 요청 | `POST /api/payments/{paymentId}/refunds` | 셀러 Bearer JWT |
| 환불 이력 조회/복구 | `GET /api/payments/{paymentId}/refunds` | 셀러 Bearer JWT |
| 환불 가능 금액 조회 | `GET /api/payments/{paymentId}/refund-summary` | 셀러 Bearer JWT |

### 3.1 결제 세션 생성

```http
POST /api/payments/sessions
X-Reservation-Token: <reservation accessToken>
Content-Type: application/json

{
  "reservationId": 42
}
```

백엔드는 예약과 상품에서 금액·상품명을 다시 계산합니다. 프론트엔드가 결제 금액을 보내거나 수정하지 않습니다. 같은 예약에 `결제실패` 또는 `환불완료`가 아닌 활성 결제가 있으면 기존 세션을 반환해 중복 생성을 막습니다. 전액 환불된 승인 대기 예약은 새 결제 세션을 만들 수 있습니다.

응답 예시는 다음과 같습니다.

```json
{
  "paymentId": 10,
  "reservationId": 42,
  "paymentMode": "point3",
  "clientCheckoutRequired": true,
  "sessionId": "pymt_sess-...",
  "clientId": "client-...",
  "payerId": null,
  "productName": "상담 상품",
  "amount": 33000,
  "supplyAmount": 30000,
  "vat": 3000,
  "taxFreeAmount": 0,
  "taxationType": "TAXABLE",
  "tradeOpt": "GENERAL",
  "status": "생성",
  "outcomeCode": null,
  "outcomeMessage": null,
  "capturedAt": null
}
```

`paymentMode`는 이 결제에 고정된 제공자이며 `mock` 또는 `point3`입니다. 프론트엔드 분기는 환경 변수를 추측하지 말고 반드시 `clientCheckoutRequired`를 기준으로 합니다.

point3 모드에서는 예약의 알림용 전화번호로 연결된 `customer`에 이전 결제의 P3 `payerId`가 있으면 세션 응답의 `payerId`로 함께 반환합니다. 첫 결제라서 값이 없으면 SDK의 `Point3Payments.ANONYMOUS`, 값이 있으면 SDK `customerKey`로 사용합니다. 결제 성공 콜백의 `payerId`는 P3 세션 조회값과 다시 대조합니다. 기존 고객에게 저장된 값과 다르면 승인 전에 중단하며 자동으로 덮어쓰지 않습니다. 처음 확인된 고객의 값만 결제 완료 후 `customer.p3_payer_id`에 저장합니다.

### 3.2 결제창과 승인

#### `clientCheckoutRequired: false` (mock)

P3 SDK를 열지 않고 세션 응답의 `paymentId`, `sessionId`로 즉시 승인 API를 호출합니다. `payerId`는 생략하거나 `null`로 보냅니다.

#### `clientCheckoutRequired: true` (point3)

프론트엔드는 [P3 JavaScript SDK 설정](https://dashboard.point3.io/app/docs/sdk-environment)과 [결제창 연동](https://dashboard.point3.io/app/docs/sdk-payment-window)을 따르며 백엔드 응답값을 다음처럼 매핑합니다.

| P3 SDK 값 | 백엔드 응답/프론트 값 |
| --- | --- |
| SDK 초기화 `clientKey` | `clientId` |
| `widgets({ customerKey })` | 저장된 P3 `payerId`, 없으면 `Point3Payments.ANONYMOUS` |
| `setAmount({ currency, value })` | `{ currency: "KRW", value: 1 }` |
| `requestPayment.orderId` | `sessionId` |
| `requestPayment.orderName` | `productName` |
| `successUrl`, `failUrl` | 프론트엔드가 소유한 절대 URL |

`setAmount`의 `1`은 토스페이먼츠 SDK 호출 순서와의 호환값일 뿐 실제 금액이 아닙니다. 실제 금액은 백엔드가 P3 세션에 저장한 `amount`로 결정합니다.

P3가 `successUrl`로 보낸 `orderId`는 `sessionId`와 같은지 확인하고, 반환된 `payerId`와 함께 백엔드 승인 API를 호출합니다. 성공 URL 도착만으로 결제 성공 처리하면 안 됩니다. `failUrl`에서는 승인 API를 호출하지 않고 P3의 `code`를 기준으로 실패/재시도 안내를 합니다. URL의 `amount`나 `payerId`도 단독으로 신뢰하지 않으며 백엔드가 P3 세션 조회 결과와 다시 대조합니다.

```http
POST /api/payments/10/capture
X-Reservation-Token: <reservation accessToken>
Content-Type: application/json

{
  "sessionId": "pymt_sess-...",
  "payerId": "payer:..."
}
```

mock 요청은 같은 형식에서 `payerId`만 생략할 수 있습니다. `sessionId`가 저장된 결제와 다르면 거절됩니다.

승인 결과가 확정되면 `200`, P3가 아직 처리 중이거나 네트워크 결과가 불확실하면 `202 Accepted`로 같은 `PaymentResponse`를 반환합니다. `202` 또는 `status: "처리중"`이면 새 세션이나 새 결제를 만들지 말고 아래 조회 API를 간격을 두고 호출합니다.

예약은 생성 직후 `결제대기`이며, mock 승인 또는 P3 결제 완료가 백엔드에서 확인되는 순간 `승인대기`로 전환됩니다. 프론트는 예약 생성 응답의 `결제대기`를 셀러 승인 대기로 표시하면 안 됩니다.

```http
GET /api/payments/10
X-Reservation-Token: <reservation accessToken>
```

백엔드 결제 상태는 다음과 같습니다.

| 상태 | 의미 | 프론트 처리 |
| --- | --- | --- |
| `생성` | 세션 생성 완료, 승인 전 | 모드에 맞춰 checkout/승인 진행 |
| `처리중` | 최종 결과 미확정 | 같은 `paymentId` 조회 |
| `결제완료` | 승인 확정 | 성공 처리 |
| `결제실패` | 실패/승인 기한 만료 | `outcomeCode`, `outcomeMessage` 안내 후 새 결제 시작 |
| `환불완료` | 원금 전액 환불 완료 | 환불 완료 표시 |

### 3.3 결제 완료 화면의 오늘의 카드

이 기능은 문자로 다시 들어오는 예약 정보 확인 화면이 아니라, `status: "결제완료"`가 확인된 직후의 결제 완료 화면에서 사용합니다.

```http
POST /api/payments/10/fortune
X-Reservation-Token: <reservation accessToken>
Content-Type: application/json

{ "selectedPosition": 1 }
```

`selectedPosition`은 왼쪽부터 `1`~`3`입니다. 서버가 카드 결과를 무작위로 정해 결제 건당 1회 저장하며, 동일 결제의 재요청에는 최초의 `selectedPosition`, 카드, 문구를 그대로 반환합니다. 결제 완료 전에는 `400`입니다. 응답의 `cardCode`는 `WHEEL_OF_FORTUNE`, `THE_STAR`, `THE_SUN` 중 하나입니다. 이미지와 카드 뒤집기 애니메이션은 프론트에서 `cardCode`에 맞춰 처리합니다.

### 3.4 셀러 환불

남은 금액 전액 환불은 `amount`, `vat`, `taxFreeAmount`를 생략하거나 `null`로 보냅니다.

```http
POST /api/payments/10/refunds
Authorization: Bearer <seller accessToken>
Content-Type: application/json

{
  "amount": null,
  "vat": null,
  "taxFreeAmount": null,
  "reason": "고객 요청"
}
```

부분 환불은 `amount`만 지정하고 두 세금 필드를 생략하면 백엔드가 남은 세금 구성에 비례해 계산합니다. 직접 지정할 경우 `vat >= 0`, `taxFreeAmount >= 0`, 두 값의 합이 `amount` 이하여야 하고 원 결제의 남은 세금 구성을 초과할 수 없습니다. `reason`은 공백이 아닌 200자 이하 문자열입니다.

```json
{
  "amount": 10000,
  "vat": null,
  "taxFreeAmount": null,
  "reason": "부분 취소"
}
```

환불 응답은 `refundId`, `paymentId`, `providerRefundId`, `amount`, `vat`, `taxFreeAmount`, `fee`, `reason`, `status`, `failureCode`, `failureMessage`, `requestedAt`, `completedAt`을 포함합니다. 환불 상태는 `처리중`, `완료`, `실패`입니다. `처리중`이면 `202 Accepted`, 그 외에는 `200`입니다.

환불 이력과 가능 금액은 다음 API로 확인합니다. 조회 시 처리 중인 P3 환불이 있으면 백엔드가 상태 조회와 처리 재개를 수행한 뒤 로컬 상태를 동기화합니다.

```http
GET /api/payments/10/refunds
Authorization: Bearer <seller accessToken>

GET /api/payments/10/refund-summary
Authorization: Bearer <seller accessToken>
```

`refund-summary`는 `paymentId`, `originalAmount`, `refundedAmount`, `refundableAmount`, `status`(`환불가능` 또는 `환불완료`)를 반환합니다.

### 3.5 자동 전액 환불

다음 예약 처리에는 별도의 프론트 환불 API 호출이 필요하지 않습니다.

- 셀러가 결제 완료된 승인 대기 예약을 거절할 때
- 고객이 결제 완료된 승인 대기 예약을 즉시 취소할 때
- 예약 확정 후 고객 취소 요청을 셀러가 승인할 때

백엔드는 원 결제에 저장된 제공자로 전액 환불을 먼저 실행합니다. 환불이 `완료`된 경우에만 예약 거절/취소 상태를 확정하므로 외부 환불 실패와 예약 상태 변경이 분리되지 않습니다. 처리 중이거나 실패하면 예약 상태는 유지되며 셀러가 상태를 확인하고 다시 처리해야 합니다.

## 4. 백엔드와 P3 간 계약

모든 P3 REST 요청의 base URL은 기본 `https://api.point3.io`이고, `Authorization: Bearer <POINT3_ACCESS_TOKEN>`이 필요합니다.

| 목적 | P3 API | 요청/판정 요점 |
| --- | --- | --- |
| 세션 생성 | `POST /payment/v3/session` | `{amount, productName}`. 성공 `200`, 응답 `id`를 `sessionId`로 저장 |
| 세션 조회 | `GET /payment/v3/session/{sessionId}` | `processing`이면 재조회, `captured`/`failed`이면 최종 |
| 결제 승인 | `POST /capture/v2/{sessionId}` | body 없음. `200` terminal, `202` processing |
| 환불 상태 | `GET /refunds/v1/{sessionId}` | 전체 상태, 환불 이력, `refundableAmount`, `canCreateRefund` 확인 |
| 환불 생성 | `POST /refunds/v1/{sessionId}` | `Idempotency-Key`와 네 개의 환불 필드 전송. 정상 `200 completed` |
| 환불 재개 | `POST /refunds/v1/{sessionId}/resume` | body 없음. 조회 결과에 processing 항목이 있을 때만 호출 |

P3 결제 세션 상태는 `created`, `identified`, `initiated`, `committed`, `processing`, `captured`, `failed`입니다. SDK 성공 콜백을 검증한 백엔드는 `committed`에서 capture를 호출하며, 이미 `processing`이면 같은 세션에 대한 멱등 승인 재호출도 허용합니다. capture terminal 상태는 `captured`, `expired`, `failed`이고 HTTP `202` 응답 상태는 `processing`입니다. capture 응답의 `id`도 결제 세션 식별값입니다.

capture는 같은 세션에 대해 멱등적이므로 timeout/5xx 또는 `processing`일 때 새 세션을 만들지 않고 같은 세션을 조회하거나 재호출합니다. `committed`가 된 날짜의 다음 날 `00:00 KST`가 승인 기한이므로 그 전에 capture해야 합니다.

P3 환불 생성 body는 다음 네 필드가 모두 필요합니다. Violet 백엔드는 프론트 요청을 검증·계산한 뒤 이 형태로 변환합니다.

```json
{
  "refundAmount": 10000,
  "refundTaxFreeAmount": 0,
  "refundVat": 909,
  "reason": "고객 요청"
}
```

P3의 세션 단위 환불 상태는 `refundable`, `processing`, `partiallyRefunded`, `fullyRefunded`, 개별 환불 항목 상태는 `processing`, `completed`, `failed`입니다. 생성 API의 정상 `200` 응답은 `completed`이며, 결과 미확정은 오류 이후 조회/재개 절차로 복구합니다.

`Idempotency-Key`는 선택 헤더이지만 백엔드는 매 환불 요청에 고유 키를 생성해 DB에 먼저 저장합니다. P3 기준 키 최대 길이는 300자이고 가맹점 범위에서 24시간 유효합니다. 같은 키의 재요청은 이전 성공 응답을 재생하지 않고 `409 REFUND_DUPLICATE_REQUEST`를 반환할 수 있습니다. 따라서 timeout, 5xx, `REFUND_TEMPORARY_UNAVAILABLE`, `REFUND_ACTIVE_REQUEST_EXISTS`에서 새 키로 환불을 다시 만들지 않고 먼저 상태를 조회하고, processing이면 resume합니다.

P3 환불은 KST `[23:30, 00:30)` EOB 구간에 `EOB_WINDOW_BLOCKED`로 막힐 수 있습니다. 정산 마감 이후에는 `SETTLEMENT_DEADLINE_EXCEEDED`가 발생할 수 있습니다. 자동 환불이 이 사유로 완료되지 않으면 예약 상태도 바뀌지 않으므로 차단 구간이 지난 뒤 다시 처리합니다.

## 5. 세금 규칙

항상 다음 식이 성립해야 합니다.

```text
amount = supplyAmount + taxFreeAmount + vat
```

결제 세션 생성에서 `vat`를 생략하면 P3는 다음과 같이 계산합니다.

```text
vat = round((amount - taxFreeAmount) / 11)
supplyAmount = amount - taxFreeAmount - vat
```

현재 백엔드는 P3 세션 생성 시 검증된 총액과 상품명을 보내고 P3가 확정해 돌려준 공급가·면세액·부가세를 저장합니다. 환불 API는 세금을 자동 계산하지 않으므로 백엔드가 `refundAmount`, `refundTaxFreeAmount`, `refundVat`을 모두 명시합니다. 프론트엔드는 서버 응답 금액을 표시하되 자체 계산값으로 결제나 환불 성공을 판정하지 않습니다.

## 6. 장애 복구 원칙

- 결제 승인 응답을 못 받았으면 `GET /api/payments/{paymentId}`로 저장된 세션 상태를 확인합니다.
- `202`/`처리중`은 실패가 아닙니다. 같은 `paymentId`를 간격을 두고 조회합니다.
- 환불 응답을 못 받았으면 새 환불을 생성하지 않고 환불 이력 조회를 호출합니다. 백엔드가 P3 조회 및 필요한 resume를 수행합니다.
- P3는 webhook을 공식 문서에 제시하지 않으므로 이 구현의 복구 기준은 명시적 상태 조회입니다.
- P3 오류 원문과 토큰은 프론트엔드로 전달하지 않습니다. 백엔드는 안전한 공통 오류 메시지와 로컬 `outcomeCode`/`failureCode`를 반환합니다.

## 7. 운영 전 체크리스트

- P3 대시보드에서 결제 모듈이 활성화되어 있는지 확인합니다.
- API credential이 활성 상태인지, 운영 서버의 고정 outbound IP가 허용 목록에 등록됐는지 확인합니다.
- `POINT3_ACCESS_TOKEN`을 비밀 저장소/배포 환경 변수에 두고 Git, 프론트 번들, 로그에 넣지 않습니다.
- 실제 결제는 `PAYMENT_MODE=point3`와 유효한 토큰을 함께 설정한 후 백엔드를 재시작합니다.
- 기존 P3 결제가 모두 최종 결제·환불 상태가 될 때까지 모드와 무관하게 P3 토큰을 유지합니다.
- 운영 프론트의 `successUrl`/`failUrl`은 HTTPS 절대 URL로 구성하고 CORS 허용 origin을 실제 도메인으로 제한합니다.
- 먼저 mock에서 세션 생성 → 승인 → 조회 → 부분 환불 → 잔액 전액 환불 → 자동 환불 세 흐름을 확인합니다.
- P3 공개 문서는 운영 API만 명시합니다. 별도 테스트 SDK/API 환경은 계약으로 제공받은 경우에만 해당 URL·자격 증명을 사용합니다.
- 실결제 전 소액으로 성공, 사용자 창 닫기, capture `202`, 중복 승인, 부분/전액 환불, EOB 차단 후 재처리를 검증합니다.

## 8. P3 공식 문서

- [소개](https://dashboard.point3.io/app/docs/introduction)
- [서버 연동](https://dashboard.point3.io/app/docs/server-integration)
- [결제 생성 흐름](https://dashboard.point3.io/app/docs/payment-creation)
- [결제 API](https://dashboard.point3.io/app/docs/api-reference/payment)
- [JavaScript SDK 설정](https://dashboard.point3.io/app/docs/sdk-environment)
- [SDK 결제창 연동](https://dashboard.point3.io/app/docs/sdk-payment-window)
- [Web 연동](https://dashboard.point3.io/app/docs/web-integration)
- [결제 취소 흐름](https://dashboard.point3.io/app/docs/payment-cancellation)
- [환불 API](https://dashboard.point3.io/app/docs/api-reference/refund)
- [세금 처리](https://dashboard.point3.io/app/docs/tax-processing)
- [보안](https://dashboard.point3.io/app/docs/security)
- [운영 전환](https://dashboard.point3.io/app/docs/operations)
- [문제 해결](https://dashboard.point3.io/app/docs/troubleshooting)
- [API 토큰 관리](https://dashboard.point3.io/app/guide/development/tokens)
