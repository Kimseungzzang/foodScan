# foodScan

음식 사진 및 포장 음식 사진을 카메라로 스캔해서 **음식명 + 칼로리**를 표시하는 Flutter 앱입니다.

## 주요 기능
- 일반 음식 스캔 (이미지 라벨 기반)
- 포장 음식 스캔 (바코드 + OCR 기반)
- 스캔 결과 표시: 이름, 칼로리, 분석 방식, 신뢰도
- 스캔 이력 로컬 저장(보안 저장소, 실패 시 저장 중단)
- 하단 배너 광고 삽입 (`google_mobile_ads` 테스트 광고)
- 서버 미사용(온디바이스 분석 + 로컬 데이터)

## 기술 스택
- Flutter / Dart
- `image_picker`
- `google_mlkit_barcode_scanning`
- `google_mlkit_text_recognition`
- `google_mlkit_image_labeling`
- `shared_preferences`
- `google_mobile_ads`

## 실행 방법
### 1) 의존성 설치
```bash
flutter pub get
```

### 2) 실행
```bash
flutter run
```

> WSL 환경에서는 `flutter.bat`로 실행해야 할 수 있습니다.

예시:
```bash
cmd.exe /c "cd /d D:\\foodScan && C:\\Users\\DesignPC\\Downloads\\flutter_windows_3.38.5-stable\\flutter\\bin\\flutter.bat run"
```

## 프로젝트 구조
```text
lib/
  app.dart
  main.dart
  models/
  repositories/
  services/
  ui/
assets/data/
  food_map.json
  packaged_foods.json
docs/
  architecture.md
  privacy.md
  test-checklist.md
```

## 권한
- Android: `CAMERA`, `INTERNET`
- iOS: `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`

## 광고 설정
앱 최초 실행 시 **광고 표시 동의**를 받으며, 동의한 경우에만 광고 SDK를 초기화합니다.

현재 테스트 광고 ID를 사용합니다.
- Android App ID: `ca-app-pub-3940256099942544~3347511713`
- Android Banner: `ca-app-pub-3940256099942544/6300978111`
- iOS App ID: `ca-app-pub-3940256099942544~1458002511`
- iOS Banner: `ca-app-pub-3940256099942544/2934735716`

실서비스 배포 시 본인 AdMob ID로 교체하세요.

## 한계
- 칼로리는 로컬 샘플 데이터 기반 추정치입니다.
- 로컬 데이터에 없는 제품/음식은 인식 실패할 수 있습니다.
- 광고는 네트워크 상태에 따라 미노출될 수 있습니다.

## 문서
- [아키텍처 문서](docs/architecture.md)
- [개인정보/데이터 처리 문서](docs/privacy.md)
- [테스트 체크리스트](docs/test-checklist.md)

## 보안 참고
- Android Manifest에 `allowBackup=false`를 적용했습니다.
- Release 서명은 별도 keystore 설정이 필요합니다(디버그 키 사용 금지).
