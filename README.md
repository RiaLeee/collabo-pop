# CollaboPop

> 브랜드 오프라인 콜라보 & 한정 이벤트를 빠르게 정리해주는 앱

---

## 프로젝트 구조

```
collabo-pop/
├── docs/                          # 기획/설계 문서
│   ├── 1.plan.md                  # 서비스 기획문서
│   ├── 2.ui.md                    # UI 상세 구성
│   └── 3.dev.md                   # 기술스택 & 구현 가이드
│
├── app/                           # Flutter 앱 (Android + iOS)
│   └── lib/
│       ├── main.dart
│       ├── firebase_options.dart
│       ├── app.dart               # MaterialApp + GoRouter + 테마
│       ├── ui/
│       │   ├── theme/
│       │   │   ├── app_theme.dart
│       │   │   └── app_colors.dart
│       │   ├── home/
│       │   │   ├── home_screen.dart
│       │   │   └── widgets/
│       │   │       ├── event_card.dart
│       │   │       ├── section_header.dart
│       │   │       └── filter_chips.dart
│       │   ├── detail/
│       │   │   └── detail_screen.dart
│       │   ├── search/
│       │   │   └── search_screen.dart
│       │   ├── notification/
│       │   │   └── notification_screen.dart
│       │   ├── map/
│       │   │   └── map_screen.dart
│       │   ├── saved/
│       │   │   └── saved_screen.dart
│       │   ├── my/
│       │   │   └── my_screen.dart
│       │   ├── onboarding/
│       │   │   └── onboarding_screen.dart
│       │   └── common/
│       │       ├── skeleton_loader.dart
│       │       ├── empty_state.dart
│       │       └── dday_badge.dart
│       ├── data/
│       │   ├── models/
│       │   │   ├── event.dart
│       │   │   ├── user.dart
│       │   │   └── notification.dart
│       │   ├── repositories/
│       │   │   ├── event_repository.dart
│       │   │   ├── user_repository.dart
│       │   │   └── notification_repository.dart
│       │   └── services/
│       │       ├── firestore_service.dart
│       │       └── push_service.dart
│       └── providers/
│           ├── event_provider.dart
│           ├── auth_provider.dart
│           └── user_provider.dart
│
├── admin/                         # 관리자 웹 (React + Vite)
│   ├── src/
│   │   ├── pages/
│   │   │   ├── Login.tsx
│   │   │   ├── Dashboard.tsx
│   │   │   ├── EventCreate.tsx
│   │   │   ├── EventEdit.tsx
│   │   │   ├── EventList.tsx
│   │   │   ├── PushManage.tsx
│   │   │   └── Settings.tsx
│   │   ├── components/
│   │   │   ├── EventForm.tsx
│   │   │   ├── ImageUploader.tsx
│   │   │   ├── EventTable.tsx
│   │   │   └── StatusBadge.tsx
│   │   ├── lib/
│   │   │   ├── firebase.ts
│   │   │   ├── gemini.ts
│   │   │   └── auth.ts
│   │   └── styles/
│   │       └── globals.css
│   ├── package.json
│   ├── vite.config.ts
│   └── tailwind.config.js
│
├── functions/                     # Cloud Functions (Firebase)
│   ├── src/
│   │   ├── index.ts
│   │   ├── analyzeArticle.ts      # Gemini API 호출
│   │   ├── sendPush.ts            # FCM 푸시 발송
│   │   ├── autoEndEvents.ts       # 종료 이벤트 자동 처리
│   │   └── generateThumbnail.ts   # 이미지 리사이징
│   ├── package.json
│   └── tsconfig.json
│
├── firebase.json
├── firestore.rules
└── README.md
```

---

## 기술 스택

### Flutter 앱 (Android + iOS)

| 영역 | 기술 | 비고 |
|------|------|------|
| 프레임워크 | Flutter 3.x | Android + iOS 동시 개발 |
| 언어 | Dart | |
| 상태관리 | Riverpod | 타입 안전, 보일러플레이트 적음 |
| 라우팅 | GoRouter | 하단 탭 + 딥링크 |
| Firebase | FlutterFire | Firestore, Auth, FCM, Storage |
| 지도 | flutter_naver_map | 국내 매장 위치 표시 |
| 이미지 | cached_network_image | 캐싱 + placeholder |
| 로컬 DB | shared_preferences + Hive | 검색어, 캐시 |
| 푸시 | firebase_messaging | FCM |
| 공유 | share_plus | 카카오톡/링크 |
| 결제 | in_app_purchase | 2단계 |
| 광고 | google_mobile_ads | AdMob |

### 관리자 웹 (React + Vite)

| 영역 | 기술 | 비고 |
|------|------|------|
| 프레임워크 | React + Vite | SPA |
| 스타일 | Tailwind CSS | 다크 테마 |
| 상태관리 | Zustand | 경량 |
| 라우팅 | React Router | |
| 에디터 | React Quill | 이벤트 설명 편집 |
| 배포 | Firebase Hosting | |

### 백엔드 (Firebase)

| 서비스 | 용도 |
|--------|------|
| Firestore | 이벤트 데이터 (실시간 반영) |
| Firebase Auth | 관리자: 이메일/비번, 사용자: 익명 → Google |
| Cloud Functions | Gemini API, 푸시, 자동 상태 변경 |
| Cloud Storage | 이벤트 이미지 |
| FCM | 푸시 알림 |

### AI

| 서비스 | 용도 |
|--------|------|
| Gemini API | 기사 URL/본문 → 이벤트 구조화 데이터 추출 |

---

## 인증 전략

- 앱 첫 실행 → Firebase 익명 로그인 (자동)
- 저장/알림 등 개인화 기능 → Google 원탭 로그인 유도
- 익명 → Google 전환 시 `linkWithCredential`로 uid + 데이터 유지
- 관리자 웹: 이메일 + 비밀번호 (Firebase 콘솔에서 수동 생성)

---

## 수익 모델

**1단계 — 광고 (MVP)**
- AdMob: 배너 / 네이티브 / 전면 광고
- 프리미엄 구독 시 광고 제거

**2단계 — 프리미엄 구독 (1,900원/월)**
- 광고 제거, 종료 임박 푸시, 테마 변경, 브랜드 즐겨찾기 무제한

---

## 디자인 컨셉

- 다크 기반, 미니멀, 힙한 톤
- 배경: `#0D0D0D` / 카드: `#1A1A1A` / 포인트: `#C8FF00` (네온 라임)
- 폰트: Pretendard
- D-day 뱃지: D-3 이상 네온 라임, D-2 이하 빨간 pulse 애니메이션

---

## 사전 준비 (필수)

| # | 항목 | 설명 | 발급 방법 |
|---|------|------|-----------|
| 1 | **Firebase 프로젝트** | Firestore, Auth, Hosting 등 백엔드 전체 | [Firebase Console](https://console.firebase.google.com) → 프로젝트 만들기 |
| 2 | **Gemini API 키** | 기사/키워드 → 이벤트 정보 자동 추출 | [Google AI Studio](https://aistudio.google.com) → Get API Key → Create API Key |
| 3 | **Flutter SDK** | 앱 빌드 및 실행 | [flutter.dev](https://flutter.dev) 설치 |
| 4 | **Node.js 18+** | 관리자 웹 실행 및 Cloud Functions | [nodejs.org](https://nodejs.org) 설치 |

### 환경변수 설정

**관리자 웹** (`admin/.env`):
```env
VITE_FIREBASE_API_KEY=...
VITE_FIREBASE_AUTH_DOMAIN=...
VITE_FIREBASE_PROJECT_ID=...
VITE_FIREBASE_STORAGE_BUCKET=...
VITE_FIREBASE_MESSAGING_SENDER_ID=...
VITE_FIREBASE_APP_ID=...
VITE_GEMINI_API_KEY=...
```

**Flutter 앱**: `app/lib/firebase_options.dart` (FlutterFire CLI로 자동 생성)

---

## MVP 개발 순서

1. Firebase 프로젝트 생성 + Firestore 규칙 설정
2. Flutter 프로젝트 생성 + Firebase 연결
3. Flutter 다크 테마 + 하단 탭 + Home 화면
4. Flutter 상세 페이지 + 저장 기능
5. 관리자 웹 — 로그인 + 이벤트 등록 폼
6. 관리자 웹 — Gemini API 연결
7. Flutter 검색 + 알림센터
8. Flutter Map 화면
9. Cloud Functions — 푸시 + 자동 종료
10. 테스트 + 디자인 다듬기
11. Google Play + App Store 출시

---

## 실행 방법

### 관리자 웹
```bash
cd admin
npm run dev
# → http://localhost:5173
```

### Flutter 앱
```bash
cd app
flutter run
# 에뮬레이터 또는 실기기 연결 필요
```
