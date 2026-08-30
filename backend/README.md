# Violet Backend

Spring Boot 3.4 + Java 21 + PostgreSQL + JPA + Gradle + Spring Security + Docker 백엔드입니다.

## 실행

Docker Desktop을 켠 뒤 backend 폴더에서 실행합니다.

```powershell
docker compose up --build
```

백엔드는 `http://localhost:8080`, Swagger UI는 `http://localhost:8080/swagger-ui/index.html`, OpenAPI JSON은 `http://localhost:8080/v3/api-docs`입니다. 종료는 `Ctrl+C`, 백그라운드 실행은 `docker compose up -d --build`입니다.

Docker Compose는 기본적으로 `dev` 프로필로 실행되며, 최초 실행 시 개발용 seed가 한 번 생성됩니다. 테스트 셀러 로그인은 `010-9999-0000` 또는 `01099990000`, 비밀번호는 `Password123!`입니다. 공개 셀러 key는 `dev-seller`입니다. seed 예약의 `orderCode`·`accessToken`·공개 URL은 백엔드 시작 로그에서 확인할 수 있습니다. 같은 seed 셀러가 이미 있으면 중복 생성하지 않습니다. 운영에서는 반드시 `SPRING_PROFILES_ACTIVE=prod`와 `APP_SEED_ENABLED=false`를 사용해야 하며, `prod` 프로필에서는 seed 컴포넌트가 로드되지 않습니다.

기본 DB는 로컬 테스트용입니다. Flyway가 ERD와 화면 연계용 migration을 순서대로 적용합니다. P3 실결제 연동은 사용하지 않으며 결제·환불은 DB 기반 모의 결제입니다.

## 최신 프론트엔드 전달 문서

 - [`docs/API_HANDOFF.md`](docs/API_HANDOFF.md): 현재 코드 기준 API, 요청 body, 상태 흐름, 화면 연계 순서
 - [`docs/DB_SCHEMA_HANDOFF.md`](docs/DB_SCHEMA_HANDOFF.md): Riido 초기 ERD 대비 현재 테이블·컬럼 변경 내역
- [`docs/TESTING_HANDOFF.md`](docs/TESTING_HANDOFF.md): 초보자용 기능별 테스트 절차
- [`docs/violet-backend-handoff.postman_collection.json`](docs/violet-backend-handoff.postman_collection.json): 기본 예약→모의결제→셀러 처리 Postman Collection
- [`.env.example`](.env.example): 비밀값을 제외한 실행 환경변수 예시

기존 `docs/API.md`, `docs/TESTING.md`는 작업 중간 초안입니다. 프론트엔드 전달 시에는 위 `*_HANDOFF` 문서를 기준으로 사용합니다.

## 초보자용 테스트 순서

1. `docs/violet-backend-handoff.postman_collection.json`을 Postman에서 Import한다.
2. `Auth - Seller signup otp`를 실행하고 backend 로그에서 개발용 OTP를 확인한다. 그 값을 넣어 `Auth - Seller signup`을 실행한다. 이미 가입된 번호면 `Auth - Seller login`만 실행한다.
3. 로그인 응답의 `accessToken`을 컬렉션 변수 `sellerToken`에 붙여넣는다.
4. 셀러 API로 상품과 옵션을 만들고, 주간 운영시간을 등록한다. 예를 들어 월요일 `09:00~18:00`을 등록한다.
5. `Public - Seller page`에서 `productId`, `productOptionId`를 확인하고 컬렉션 변수에 넣는다.
6. `Public - Availability`에서 원하는 날짜의 슬롯을 확인한다.
7. `Customer - Create time reservation`을 실행한다. 응답의 `reservationId`, `orderCode`, `accessToken`을 각각 변수에 저장한다.
8. 결제 기능은 `/api/payments/sessions` → `/api/payments/{paymentId}/capture` 순서로 실행한다. P3 토큰 없이 DB 기반 모의 결제로 동작한다.
9. 결제 상태가 `결제완료`가 되면 `Seller - Timetable`에서 예약을 확인하고 `Seller - Approve reservation`을 실행한다. Solapi가 비활성화된 기본 설정에서는 실제 발송 대신 notification 이력 저장과 로그만 남는다.
10. `Customer - Reservation detail`로 고객 화면을 확인한다. 이 요청에는 로그인 토큰이 아니라 예약 생성 응답의 `orderCode`와 `accessToken`만 필요하다.
11. 예약 확정 후 고객이 `Customer - Request time change` 또는 취소 요청을 실행하면 셀러가 `Seller - Change request decision`에서 처리한다.

전체 엔드포인트, JSON 예시, 화면 순서, 익명 예약 링크 정책은 [`docs/API_HANDOFF.md`](docs/API_HANDOFF.md)를 참고한다.

## 구현 범위

- 고객 화면: 셀러 페이지, 상품/옵션/질문 조회, 시간 슬롯 조회, 시간제·질문제 예약 생성, 예약 상세 조회, 대기 중 취소, 확정 후 취소·시간변경 요청
- 셀러 화면: 회원가입/로그인/OTP, 계정·휴대폰·비밀번호 변경, 프로필·정책·채널·공지·상품·주간 일정·정기/임시 휴무 관리, 예약 타임테이블, 질문제 전용 예약 목록, 승인·거절·완료, 변경 요청 처리
- 연결 기능: 결제 완료 후 셀러 승인, 예약 상태 전이, 익명 예약 조회 링크, Solapi SMS 발송 이력
- 프로필 이미지: `POST /api/seller/me/profile/image`로 이미지를 업로드하고 반환된 `profileImageUrl`을 프로필 저장 API에 전달한다. 현재는 `APP_UPLOAD_DIR` 로컬 저장소를 사용하며, Docker 실행 시 `violet-backend-uploads` 볼륨에 보존된다.
- 취소 요청: 취소 요청 전용 목록·상세·승인·거절 API를 제공하며, 결제완료 예약의 취소 승인 시 모의 전액 환불과 환불 금액 포함 알림 이력을 함께 처리한다.
- 결제·환불: P3 없이 모의 세션·승인·부분/전액 환불·환불 요약을 제공한다. 결제 완료 예약을 셀러가 거절하면 자동 모의 전액 환불 후 거절 사유와 환불 금액을 합친 알림 한 건을 만든다.

## Solapi SMS

기본값은 `SOLAPI_SMS_ENABLED=false`, `SOLAPI_SMS_PROVIDER=logging`이다. 실제 발송에는 Solapi API Key, API Secret, Solapi에서 사전 등록·인증한 발신번호가 필요하다. 설정값은 `.env` 또는 Docker Compose 환경변수로 넣는다. 승인·거절·시간변경·취소 시 SMS 본문에 예약번호와 `publicUrl`이 포함된다. URL까지 포함하면 90byte를 넘을 수 있어 `SOLAPI_SMS_AUTO_TYPE_DETECT=true`로 두었으며, 이 경우 Solapi가 SMS/LMS를 자동 판별한다.

## 별도 검증용 프론트

실제 화면 검증 프론트는 백엔드와 분리된 형제 폴더 `../frontend`에 있다. 프론트엔드 팀에 백엔드만 전달할 때는 이 폴더를 제외하면 된다.

```powershell
cd ..\frontend
npm start
```

브라우저에서 `http://localhost:3000`을 열고 백엔드 주소를 입력한다. 고객 예약 → mock 결제 → 셀러 승인 → SMS 이력 → 고객 익명 상세 조회 → 시간 변경 승인 → 완료 처리를 실제 화면에서 확인할 수 있다. 상세 실행 순서는 [`../frontend/README.md`](../frontend/README.md)에 적어두었다.

## 배포 참고

운영에서는 `APP_ACCESS_TOKEN_SECRET`, DB 비밀번호, Solapi 키를 반드시 변경한다. AWS에서는 PostgreSQL을 RDS로 분리하고 이미지/프로필 파일은 S3에 저장하며, Nginx는 HTTPS 종료와 `/api` reverse proxy 역할로 배치할 수 있도록 `APP_PUBLIC_BASE_URL`을 환경변수로 분리했다.
