# Violet Backend

Spring Boot 3.4 + Java 21 + PostgreSQL + JPA + Gradle + Spring Security + Docker 백엔드입니다.

## 실행

Docker Desktop을 켠 뒤 backend 폴더에서 실행합니다.

```powershell
docker compose up --build
```
// 서버 종료는 docker compose down

백엔드는 `http://localhost:8080`, Swagger UI는 `http://localhost:8080/swagger-ui/index.html`, OpenAPI JSON은 `http://localhost:8080/v3/api-docs`입니다. 종료는 `Ctrl+C`, 백그라운드 실행은 `docker compose up -d --build`입니다.
자세한 API 명세서는 'docs/API_HANDOFF.md'와 뤼이도 - 노션링크 참고

Docker Compose는 기본적으로 `dev` 프로필로 실행되며, 최초 실행 시 개발용 seed가 한 번 생성됩니다. 테스트 셀러 로그인은 `010-9999-0000` 또는 `01099990000`, 비밀번호는 `Password123!`입니다. 공개 셀러 key는 `dev-seller`입니다. 서버 실행 시 db에 자동 저장됩니다.
자세한 내용은 뤼이도 - 노션 참고

## 프론트엔드 API 명세서
- 새로 추가한 부분은 뤼이도 - 노션에도 적어놨습니다
- [`docs/API_HANDOFF.md`](docs/API_HANDOFF.md): 현재 코드 기준 API, 요청 body, 상태 흐름, 화면 연계 순서
- [`docs/PAYMENT_INTEGRATION.md`](docs/PAYMENT_INTEGRATION.md): mock/P3 전환, 결제·환불 계약, P3 운영 체크리스트
- [`docs/DB_SCHEMA_HANDOFF.md`](docs/DB_SCHEMA_HANDOFF.md): 초기 ERD 대비 현재 테이블·컬럼 변경 내역
- [`docs/violet-backend-handoff.postman_collection.json`](docs/violet-backend-handoff.postman_collection.json): 기본 예약→모의결제→셀러 처리 Postman Collection
- [`.env.example`](.env.example): 비밀값을 제외한 실행 환경변수 예시

## 결제 모드

`.env`의 `PAYMENT_MODE=mock`은 모의 결제, `PAYMENT_MODE=point3`은 P3 실결제입니다. 실결제에는 `POINT3_ACCESS_TOKEN`도 필요하며, 값을 바꾼 뒤 backend를 재시작해야 합니다. 토큰 유무로 모드를 추측하지 않습니다.

## Solapi SMS

기본값은 `SOLAPI_SMS_ENABLED=false`, `SOLAPI_SMS_PROVIDER=logging`. 실제 발송에는 Solapi API Key, API Secret, Solapi에서 사전 등록·인증한 발신번호를 넣어서 배포 예정 

## AWS EC2 + RDS 개발·검증 배포

- `docker-compose.yml`: 로컬 PostgreSQL 컨테이너를 사용하는 로컬 실행용
- `docker-compose.aws.yml`: AWS RDS PostgreSQL을 사용하는 EC2 실행용

API Base URL: http://EC2_PUBLIC_IP:8080 이니, 이에 맞춰 API 넣으면 될것같습니다

