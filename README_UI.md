# Body Switch Flutter Trainer - UI 구현 완료

안드로이드 앱의 UI를 Flutter로 마이그레이션했습니다.

## 완료된 화면

### ✅ 1. Splash Screen (스플래시 화면)
- Body Switch 로고 표시
- 2초 후 자동으로 로그인 화면으로 이동

### ✅ 2. Login Page (로그인 화면)
- Body Switch 텍스트 로고
- 아이디 입력 필드 (clear 버튼 포함)
- 비밀번호 입력 필드 (clear 버튼, 보기/숨기기 토글 포함)
- 로그인 버튼
- 안드로이드 앱과 동일한 스타일링 적용

### ✅ 3. Main Screen (메인 화면)
- 하단 네비게이션 바 (4개 탭)
  - 홈 (캘린더 아이콘)
  - 회원 (사람들 아이콘)
  - 메시지 (메시지 아이콘)
  - 프로필 (프로필 아이콘)
- 라벨 없이 아이콘만 표시 (안드로이드와 동일)
- 선택된 탭 색상: #0F7F85 (앱 메인 컬러)

### ✅ 4. Home Feature (홈 - 캘린더)
#### 메인 화면
- 공통 상단 바: Body Switch 로고 + 얼굴인증 버튼 + 알림 버튼
- 지점 선택 드롭다운
- 캘린더 영역 (table_calendar 패키지 추가 필요)
- 레슨 목록
- Scaffold의 FAB (일정 추가 버튼)

#### 상세 페이지
- **LessonDetailPage**: 레슨 상세 정보, 탭(예약/출석/결석), 참가 회원 목록

### ✅ 5. Members Feature (회원 관리)
#### 메인 화면
- 공통 상단 바: Body Switch 로고 + 검색 버튼 + 알림 버튼
- 지점 선택
- 회원 목록

#### 상세 페이지
- **MemberDetailPage**: 회원 정보, 메모, 사용 중인 수강권

### ✅ 6. Messages Feature (메시지)
#### 메인 화면
- 공통 상단 바: Body Switch 로고 + 알림 버튼
- 탭 바 (메시지 / 강의노트)
- 탭별 내용

#### 상세 페이지
- **ChatPage**: 1:1 채팅 화면, 메시지 입력

### ✅ 7. Profile Feature (프로필)
#### 메인 화면
- 상단 타이틀: "마이페이지"
- 프로필 이미지
- 강사명 표시
- 메뉴 리스트

#### 상세 페이지
- **ProfileDetailPage**: 인사정보 (소속 지점, 담당 직무, 재직 구분, 입사일)
- **ReviewManagementPage**: 내 리뷰 관리 (필터: 최신순/평점순)
- **SettlementPage**: 정산 내역
- **AnnouncementPage**: 공지사항 목록

## 적용된 디자인

### 색상 (안드로이드 colors.xml 기반)
```dart
primary: #0F7F85        // app_color
white: #FFFFFF
colorF8: #F8F8F8        // 배경 회색
colorF1: #F1F1F1        // 구분선
color94: #949494        // 보조 텍스트
black: #000000          // 주요 텍스트
```

### 공통 컴포넌트
- `CommonAppBar`: Body Switch 로고 + 알림 버튼
- 하단 네비게이션 바 (라벨 없음)
- RefreshIndicator (당겨서 새로고침)

## 생성된 페이지 목록

### 인증 (Auth)
- [x] SplashScreen
- [x] LoginPage

### 홈 (Home)
- [x] HomePage (캘린더 메인)
- [x] LessonDetailPage (레슨 상세)

### 회원 (Members)
- [x] MembersPage (회원 목록)
- [x] MemberDetailPage (회원 상세)

### 메시지 (Messages)
- [x] MessagesPage (메시지/강의노트 탭)
- [x] ChatPage (채팅)

### 프로필 (Profile)
- [x] ProfilePage (마이페이지)
- [x] ProfileDetailPage (인사정보)
- [x] ReviewManagementPage (내 리뷰 관리)
- [x] SettlementPage (정산 내역)
- [x] AnnouncementPage (공지사항)

## 다음 단계

### 필수 패키지 추가
```yaml
dependencies:
  table_calendar: ^3.0.9    # 캘린더 위젯
  cached_network_image: ^3.3.1  # 이미지 캐싱
  dio: ^5.4.0              # HTTP 클라이언트
```

### 기능 구현 TODO
- [ ] 실제 데이터 연동 (API)
- [ ] 캘린더 구현 (table_calendar)
- [ ] 레슨 목록 표시
- [ ] 회원 목록 표시
- [ ] 채팅 기능 (WebSocket)
- [ ] 강의노트 기능
- [ ] 강사소개 관리 페이지 (복잡)

## 실행 방법

```bash
cd body_switch_flutter_trainer
flutter pub get
flutter run
```

## 화면 흐름

```
Splash (2초)
    ↓
Login Page
    ↓ (로그인 성공)
Main Screen
    ├── Home (캘린더)
    ├── Members (회원 관리)
    ├── Messages (메시지/강의노트)
    └── Profile (프로필)
```

## 참고사항

- 안드로이드 앱의 레이아웃 파일을 기반으로 UI 복제
- 색상, 간격, 폰트 크기 등 안드로이드와 최대한 동일하게 구현
- 실제 데이터는 아직 연동되지 않음 (UI만 구현됨)

