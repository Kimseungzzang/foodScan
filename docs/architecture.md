# foodScan Architecture

## 1. 목표
- 서버 없이 음식 인식 및 칼로리 표시
- 일반 음식/포장 음식 모두 대응
- 광고 배너를 UI 하단에 삽입

## 2. 계층 구조
- `models`: 도메인 데이터 모델
- `repositories`: 로컬 데이터 조회 및 이력 저장(보안 저장소 우선)
- `services`: 이미지 분석(바코드/OCR/라벨) 오케스트레이션
- `ui`: 화면 및 위젯

## 3. 데이터 흐름
1. 사용자가 사진 촬영 또는 갤러리 이미지 선택
2. `ScanAnalyzer`가 모드에 맞는 인식 파이프라인 실행
   - 포장 모드: 바코드 -> OCR
   - 일반 모드: 이미지 라벨 -> OCR fallback
3. `LocalFoodRepository`가 로컬 JSON 데이터에서 음식/칼로리 매칭
4. 결과를 화면에 표시하고 `ScanHistoryRepository`에 저장

## 4. 저장 전략
- 스캔 이력: `SharedPreferences`
- 음식/포장 데이터: `assets/data/*.json`

## 5. 광고 전략
- `ConsentRepository`로 사용자 광고 동의 상태를 저장
- 동의한 경우에만 `BannerAdPanel`에서 광고 SDK 초기화 및 배너 로딩
- 광고 실패 시 핵심 기능에 영향 없음

## 6. 확장 포인트
- 더 큰 로컬 데이터셋 추가
- 바코드 DB 자동 업데이트(앱 번들 교체 방식)
- 이미지 분류 정확도 개선(TFLite 모델 도입)
