# Sellune 프론트엔드 소스코드 제출본

- 제출본 작성일: 2026-10-02
- 범위: Flutter 웹 프론트엔드 소스코드 및 리소스
- 현재 작업 폴더의 저장된 최신 수정사항과 신규 파일을 포함합니다.
- 백엔드 서버 소스는 포함하지 않습니다.

## 실행 환경 및 방법

Dart 3.11.5 이상, 4.0 미만을 제공하는 Flutter SDK가 필요합니다.
ZIP을 압축 해제한 뒤 pubspec.yaml이 있는 sellune_frontend 폴더에서 실행하세요.

```sh
flutter pub get
flutter run -d web-server --web-port 8090
```

브라우저에서 http://localhost:8090 에 접속합니다.
API 설정과 결제 기능의 현재 구현 범위는 README.md를 참고하세요.
API를 사용하는 기능은 별도로 실행 중인 백엔드 서버와 연결되어야 동작합니다.

## 웹 빌드 및 테스트 명령

```sh
flutter build web
flutter test
```

위 명령은 수신자를 위한 안내이며, 제출본 생성 과정에서 새로 실행한 결과를 의미하지 않습니다.

## 포함 파일

- lib/: 애플리케이션 소스
- assets/: 이미지, 아이콘, 폰트
- web/: 웹 실행 설정 및 리소스
- test/: 테스트 소스
- hosting/, scripts/: 웹 호스팅 보조 코드 및 스크립트
- pubspec.yaml, pubspec.lock: 의존성 설정
- analysis_options.yaml, .metadata, .gitignore: 프로젝트 설정
- README.md: 기존 실행 및 API 설정 안내

빌드 결과물(build, dist), 캐시, Git 이력, IDE 개인 설정, 호스팅 계정 메타데이터 및 내부 배포 기록은 제외했습니다.
