# Sellune

## 개발 서버 실행

```sh
flutter pub get
flutter run -d web-server --web-port 8090
```

기본 API 주소는 `http://43.201.80.37:8080`, 공개 셀러 key는 `dev-seller`입니다.
[Swagger UI](http://43.201.80.37:8080/swagger-ui/index.html)에서 배포 명세를 확인할 수 있습니다.

다른 서버나 셀러를 사용하려면 실행 시 설정을 덮어씁니다.

```sh
flutter run -d web-server --web-port 8090 \
  --dart-define=SELLUNE_API_BASE_URL=http://localhost:8080 \
  --dart-define=SELLUNE_PUBLIC_SELLER_KEY=dev-seller
```

`dart-define` 변경 후에는 앱을 다시 실행하거나 빌드해야 합니다.
결제 인증·계좌 입력은 모의 UI이며 입력값을 서버에 전송하지 않습니다. 예약 생성 및 mock 결제 승인은 서버 API를 사용하고, 승인 응답 후 완료 화면을 표시합니다. 서버가 point3 모드이면 P3 SDK 연동 필요 메시지를 표시하며 자동 승인하지 않습니다.
