# Violet 백엔드 테스트 인수인계

## 1. 시작

```powershell
cd "C:\Users\lyjin\바탕 화면\violet_team3\backend"
docker compose up --build
```

`http://localhost:8080/swagger-ui/index.html`이 열리면 서버가 정상입니다. 오류가 있으면 `docker compose logs --tail=120 backend`를 확인합니다. Postman에서는 `docs/violet-backend-handoff.postman_collection.json`을 Import합니다.

## 2. 회원가입·로그인

1. `Auth / signup otp`를 실행합니다.
2. 기본 `logging` 모드에서는 실제 문자가 가지 않으며 backend 로그에 개발용 OTP가 출력됩니다.
3. OTP를 복사해 `Auth / signup` body의 `otpCode`에 넣습니다.
4. 로그인 응답의 `accessToken`을 Collection 변수 `sellerToken`에 저장합니다.
5. `Seller / account`를 실행해 토큰을 확인합니다.

## 3. 셀러 관리

1. 프로필 수정 후 `Seller / me`에서 저장값을 확인합니다.
2. 정책 수정 후 공개 셀러 페이지 응답의 `bookingNotice`, `cancelPolicy`를 확인합니다.
3. 외부 채널과 공지를 각각 등록 → 수정 → 조회 → 삭제합니다.
4. 시간제 상품의 `options`에 15분·30분 가격이 각각 저장되는지 확인합니다.
5. 질문제 상품의 `questions`, `maxQuestionCount`, `topics`를 확인합니다.
6. `PATCH /products/{id}/activation`에 `{ "active": false }`를 보내고 목록에서 false인지 확인한 뒤 true로 복구합니다.
7. 주간 운영시간, 정기 휴무, 임시 휴무를 등록합니다.
8. 휴무 활성화를 false/true로 바꾸면서 공개 availability 결과가 달라지는지 확인합니다.

## 4. 고객 예약

1. 공개 셀러 페이지에서 실제 상품/옵션 ID를 확인합니다.
2. availability에서 `available=true`인 슬롯을 선택합니다.
3. 예약 생성 body에 사전 질문 답변, 주제, 현재 상황, 전화번호, 동의값을 넣습니다.
4. 응답의 `reservationId`, `orderCode`, `accessToken`이 저장됐는지 확인합니다.
5. 익명 상세 조회에서 `questions`, `preQuestionAnswers`, 주제, 현재 상황이 반환되는지 확인합니다.
6. 결제 전에는 예약 수정이 가능하고 결제 시작 후에는 400이 정상입니다.
7. `01022224444`처럼 잘못된 번호는 400이어야 합니다. 프론트는 입력 즉시 안내하고 서버는 최종 방어 검증을 합니다.

## 5. 결제·승인

1. `Payment / create session`으로 세션을 생성합니다.
2. 응답의 `paymentId`, `sessionId`를 변수에 넣습니다.
3. `Payment / capture`에 같은 sessionId를 보내 상태를 `결제완료`로 만듭니다.
4. 셀러 승인 후 예약 상태가 `예약확정`인지 확인합니다.
5. 기본 로깅 모드에서는 SMS 대신 알림 이력과 backend 로그를 확인합니다.

이 결제는 P3가 아닌 DB 기반 모의 결제입니다. 실제 카드 결제, P3 token, iframe은 사용하지 않습니다.

## 6. 거절·자동 환불

결제 완료된 별도 예약을 준비한 후 다음을 실행합니다.

1. 거절 body에 `{ "reason": "일정상담 불가" }`를 넣습니다.
2. 예약 상태가 `거절`, `rejectionReason`이 입력 사유인지 확인합니다.
3. 응답의 refund 상태가 `완료`인지 확인합니다.
4. payment 조회 상태가 `환불완료`인지 확인합니다.
5. refund 목록/요약에서 환불 금액이 결제 금액과 같은지 확인합니다.
6. 알림 이력에서 거절·환불 내용이 한 건으로 생성됐는지 확인합니다.

자동 환불 실패 시 예약을 거절하지 않는 것이 정상입니다. 고객 취소는 현재 자동 환불하지 않습니다.

## 7. 시간 변경·취소

1. 고객 링크로 시간 변경 요청을 생성합니다.
2. 셀러 변경 요청 목록에서 요청을 확인합니다.
3. 승인 또는 거절한 뒤 고객 상세에서 상태와 responseReason을 확인합니다.
4. 별도 예약으로 고객 취소를 실행하고 상태 변경을 확인합니다.

## 8. 실제 Solapi 테스트

실제 문자 확인이 필요할 때만 `.env`에 다음을 넣고 backend를 재시작합니다.

```env
SOLAPI_SMS_ENABLED=true
SOLAPI_SMS_PROVIDER=solapi
SOLAPI_SMS_API_KEY=본인키
SOLAPI_SMS_API_SECRET=본인시크릿
SOLAPI_SMS_SENDER_PHONE=사전등록발신번호
SOLAPI_SMS_AUTO_TYPE_DETECT=true
```

본인 번호로 OTP 또는 승인 테스트를 하고, 알림 이력의 `발송완료`, `providerMessageId`를 확인합니다. SMS/LMS 비용이 발생할 수 있으므로 테스트 후 `SOLAPI_SMS_ENABLED=false`로 되돌립니다. 키·시크릿·실제 전화번호는 Git에 올리지 않습니다.
