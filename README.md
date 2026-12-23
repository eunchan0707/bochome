# 🏢 박스집 탈출: 건물주 키우기 — Android 앱 패키지 (Capacitor 9 + Firebase Firestore)

이 폴더는 정은찬 님의 게임 **「박스집 탈출: 건물주 키우기」**를 안드로이드 앱(APK / AAB)으로 만들고, **Firebase Firestore**로 아래 네 가지를 할 수 있게 해 주는 **Capacitor 9 프로젝트 + 연동 뼈대 + 운영자 콘솔**입니다.

1. **닉네임 중복 차단** — 전 세계 누구도 같은 닉네임을 두 번 쓸 수 없음
2. **원격 개인 우편** — 운영자 콘솔에서 특정 닉네임에게 돈·루비 지급
3. **원격 쿠폰** — 앱 업데이트 없이 쿠폰 추가·삭제 (1회 제한 / 무제한 / 만료일)
4. **실시간 리더보드** — 닉네임을 등록한 플레이어끼리 누적 자산 순위 공유 (`leaderboard` 컬렉션 · 앱이 자동 제출 · 운영자 콘솔에서 TOP 50 미리보기)

> ※ 게임 화면 안의 "랭킹 보기" UI는 아직 들어 있지 않습니다. 지금은 앱이 점수를 자동 제출하고 운영자 콘솔 **⑤ 🏆 리더보드 미리보기**에서 순위를 보며, 게임 안에 보여 주고 싶을 때는 `BB_CLOUD.fetchLeaderboard(50)`을 호출해 목록을 그리면 됩니다.

`www/`에는 최신 게임 코드(`index.html`)와 **반실사 WebP 이미지 80장 전부**가 들어 있고, 게임 코드에는 **최소한의 Firebase 훅만** 추가돼 있습니다. `firebase-config.js`를 넣지 않으면 앱은 **아무 오류 없이 예전처럼 100% 로컬(오프라인) 모드**로 동작합니다.

---

## 📁 폴더 구성

```
box-to-billionaire-android/
├─ www/
│   ├─ index.html                  ← 게임 본체 (원본 복사 + Firebase 최소 훅 + 로더 태그)
│   ├─ firebase-config.example.js  ← Firebase 설정 6개 값 예시 (복사해서 firebase-config.js 로 저장)
│   ├─ firebase-bridge.js          ← Firestore 연동 뼈대 (window.BB_CLOUD)
│   └─ *.webp                      ← 반실사 누끼 이미지 80장 전부 (건물 55 + 대륙 10 + 알바 7 + 자산 8)
├─ admin/
│   └─ send-reward.html            ← 운영자 보상 발송 · 원격 쿠폰 관리 · 리더보드 미리보기 콘솔 (PC 브라우저용, 한국어 UI)
├─ scripts/
│   └─ build-android.mjs           ← `npm run build:android` 디버그 APK 빌드 도우미
├─ firestore.rules                 ← Firestore 보안 규칙 (개발·테스트용 + 출시 전 Auth 예시 주석)
├─ package.json                    ← Capacitor 9 의존성 (@capacitor/core·cli·android ^9.2.0)
├─ capacitor.config.json           ← 앱 ID · 이름 · webDir=www · SystemBars 설정
├─ .gitignore
├─ README.md                       ← 이 문서
└─ FIREBASE_SETUP_KR.md            ← Firebase 연동 상세 단계별 가이드
```

| 항목 | 값 |
|---|---|
| 앱 이름 | 박스집 탈출: 건물주 키우기 |
| 앱 ID (패키지명) | `com.myammi.boxtobillionaire` |
| Capacitor 버전 | 9.2.x (2026년 12월 최신 안정판) |
| Firebase | Firestore (웹 SDK compat 12.9.0, 필요 시 자동 로드) |
| 필요 환경 | Node.js **24.0.0 이상** (LTS), Android Studio **2026.1.4 이상** |
| 게임 이미지 | WebP 80장 (약 1.9MB) |

> `android/` 폴더는 아래 **2단계의 `npx cap add android` 명령으로 PC에서 처음 한 번** 생성됩니다. (이 압축 파일에는 포함되어 있지 않습니다.)
>
> ⚠️ **원본 `box-to-billionaire/index.html`과 원본 WebP 파일은 이 패키지를 만들 때 한 글자도 건드리지 않았습니다.** 이 패키지의 `www/`는 별도의 복사본입니다.

---

## 🚀 한눈에 보는 순서

| 순서 | 할 일 | 자세한 안내 |
|---|---|---|
| ① | Firebase 콘솔 → 프로젝트 생성 | [FIREBASE_SETUP_KR.md ①](FIREBASE_SETUP_KR.md#-firebase-콘솔-프로젝트-만들기) |
| ② | Firestore 데이터베이스 만들기 (서울 추천) | [FIREBASE_SETUP_KR.md ②](FIREBASE_SETUP_KR.md#-firestore-데이터베이스-만들기) |
| ③ | `firestore.rules` 복사 → Firebase 콘솔 [규칙] 탭에 붙여넣고 게시 | [FIREBASE_SETUP_KR.md ③](FIREBASE_SETUP_KR.md#-firestorerules-복붙하기) |
| ④ | 웹 앱 설정값 6개 → `www/firebase-config.js`에 붙여넣기 | [FIREBASE_SETUP_KR.md ④](FIREBASE_SETUP_KR.md#-웹-앱-설정값-6개를-wwwfirebase-configjs에-붙여넣기) |
| ⑤ | `admin/send-reward.html`로 내 폰/친구 닉네임에 돈·루비 원격 지급 테스트 | [FIREBASE_SETUP_KR.md ⑤](FIREBASE_SETUP_KR.md#-adminsend-rewardhtml로-원격-지급-테스트하기) |
| ⑥ | Node + Android Studio로 APK/AAB 빌드 | 이 문서 1~2단계, 4~5단계 |

---

## 1. 사전 준비

### 1-1. Node.js LTS 설치
- <https://nodejs.org> 에서 **LTS 버전**을 설치하세요. Capacitor 9는 **Node.js 24 이상**이 필요합니다.
- 설치 확인 (Windows는 PowerShell/명령 프롬프트, macOS는 터미널):

```bash
node -v
npm -v
```

### 1-2. Android Studio 설치
- <https://developer.android.com/studio> 에서 최신 안정판을 설치하세요. Capacitor 9는 **Android Studio 2026.1.4 이상**이 필요합니다.
- 첫 실행 시 설정 마법사에서 **Standard** 설치를 진행하면 Android SDK와 JDK가 함께 설치됩니다.
- 추가 확인: Android Studio → **Tools > SDK Manager**
  - **SDK Platforms** 탭: 최신 Android 버전 설치 확인
  - **SDK Tools** 탭: Android SDK Build-Tools, Android SDK Platform-Tools, Android SDK Command-line Tools 체크

---

## 2. 프로젝트 준비 — 터미널 명령어

이 폴더(`box-to-billionaire-android`)를 연 상태에서 아래 명령을 순서대로 실행하세요. (Android Studio 하단의 **Terminal** 탭에서 바로 실행해도 됩니다.)

```bash
# 1) Capacitor 패키지 설치 (이 폴더에 node_modules 생성)
npm install

# 2) 안드로이드 네이티브 프로젝트 생성 (최초 1회만! android/ 폴더가 생김)
npx cap add android

# 3) 웹 게임(www)을 안드로이드 프로젝트에 복사·동기화
npx cap sync android

# 4) Android Studio로 프로젝트 열기
npx cap open android
```

- `npx cap add android`는 **처음 한 번만** 실행합니다. 이미 `android/` 폴더가 있으면 "android platform already exists" 오류가 나는데 정상이며, 3번(`npx cap sync android`)으로 넘어가면 됩니다.
- 같은 일을 하는 npm 스크립트도 준비돼 있습니다:
  - `npm run add:android` → `npx cap add android`
  - `npm run sync` → `npx cap sync android`
  - `npm run open:android` → `npx cap open android`
  - `npm run build:android` → 동기화 후 디버그 APK까지 한 번에 빌드
- 프로젝트 경로에 한글·공백이 없으면 Gradle 오류를 줄일 수 있습니다. 문제가 생기면 `C:\dev\box-to-billionaire-android` 같은 영문 경로로 옮겨 보세요.
- Capacitor 안드로이드 템플릿에는 인터넷 권한(`android.permission.INTERNET`)이 기본 포함되어 있어 Firebase 통신에 별도 설정이 필요 없습니다.

### (선택) 세로 방향 고정
게임은 세로 화면에 최적화되어 있습니다. 가로 회전을 막고 싶다면 `npx cap add android`로 생긴 `android/app/src/main/AndroidManifest.xml`에서 `<activity android:name=".MainActivity" ...>` 태그 안에 아래 한 줄을 추가하고 다시 빌드하세요.

```xml
android:screenOrientation="portrait"
```

---

## 3. Firebase 연동 (요약)

> 전체 순서·화면 설명·문제 해결은 **`FIREBASE_SETUP_KR.md`**에 있습니다. 여기서는 핵심만 요약합니다.

1. **① Firebase 콘솔 프로젝트 생성** — <https://console.firebase.google.com> → 프로젝트 추가 (예: `box-to-billionaire`)
2. **② Firestore 데이터베이스 만들기** — [빌드] > [Firestore Database] > 데이터베이스 만들기 → 위치 `asia-northeast3 (서울)` → 프로덕션 모드로 시작
3. **③ `firestore.rules` 복붙** — Firestore Database > **[규칙]** 탭에 이 패키지의 `firestore.rules` 내용 전체를 붙여넣고 **[게시]**
4. **④ 웹 앱 설정값 6줄 → `www/firebase-config.js`** — 프로젝트 설정(⚙️) > 일반 > 내 앱 > 웹 앱(`</>`) 등록 → "SDK 설정 및 구성"의 6개 값(`apiKey`, `authDomain`, `projectId`, `storageBucket`, `messagingSenderId`, `appId`)을 `www/firebase-config.example.js`를 복사해 만든 `www/firebase-config.js`의 `window.BB_FIREBASE_CONFIG = { ... }`에 붙여넣기
   - 파일이 없거나 값이 비어 있으면 앱은 **로컬 모드로 자동 동작** (에러 없음, 게임 100% 정상)
5. **⑤ `admin/send-reward.html`로 원격 지급 테스트** — PC에서 파일을 더블클릭 → 설정 붙여넣기 → [자동 인식] → [연결 저장] → 닉네임 검색/선택 → 돈(원)·루비·제목·메시지 입력 → **[📮 우편 발송]** → 폰 앱에서 **📬 우편**을 열어 **[받기]**
   - 쿠폰: 같은 페이지 **④ 원격 쿠폰 관리**에서 코드·보상·1회 제한/무제한·만료일을 정해 저장 → 앱 **⚙️ 설정 → 쿠폰 코드 입력**에서 사용
   - 리더보드: 앱에서 닉네임을 저장하고 플레이하면 점수가 자동 제출되고, 같은 페이지 맨 아래 **⑤ 🏆 리더보드 미리보기**에서 **[🔄 리더보드 새로고침]**으로 순위를 확인 (자세한 내용은 [FIREBASE_SETUP_KR.md 5-6](FIREBASE_SETUP_KR.md#5-6-실시간-리더보드-확인--테스트))
6. **⑥ APK/AAB 빌드** — 아래 4~5단계

> 💡 `www/firebase-config.js`를 만든 뒤에는 꼭 `npx cap sync android`를 실행해야 앱에 반영됩니다.

---

## 4. 내 안드로이드 폰에 바로 설치해서 테스트하기 (Debug APK)

### 방법 A: Android Studio에서 바로 실행 (가장 쉬움)
1. **폰에서 개발자 옵션 켜기**: 설정 > 휴대전화 정보 > 소프트웨어 정보 > **빌드번호**를 7번 연속 탭 → 설정 > **개발자 옵션** > **USB 디버깅** 켜기
2. USB 케이블로 PC와 폰을 연결하고, 폰 화면에 뜨는 "USB 디버깅 허용"에서 **허용**을 누릅니다.
3. Android Studio 상단의 기기 선택 드롭다운에서 내 폰을 고르고 **Run ▶** 클릭

### 방법 B: APK 파일로 만들기 (Android Studio 메뉴)
1. **Build > Build Bundle(s) / APK(s) > Build APK(s)** 클릭
2. 다음 경로에서 APK 파일을 찾습니다:
   ```
   android/app/build/outputs/apk/debug/app-debug.apk
   ```
3. 이 파일을 폰으로 옮겨(USB, 카카오톡 "나에게 보내기", 클라우드 등) 폰에서 눌러 설치합니다. "출처를 알 수 없는 앱 설치"를 허용해야 할 수 있습니다.

### 방법 C: 터미널 명령으로 빌드
```bash
npm run build:android
```
`npx cap sync android` 후 Gradle로 디버그 APK를 만듭니다. 결과물은 방법 B와 같은 경로입니다.

> 참고: 디버그 APK는 **테스트용**입니다. 구글 플레이 스토어 정식 출시에는 5단계의 **서명된 AAB**가 필요합니다.

---

## 5. 구글 플레이 스토어 출시 (서명된 AAB) & 체크리스트

### 5-1. 업로드용 키스토어(서명 키) 만들기 — 최초 1회
Android Studio에서:
1. **Build > Generate Signed App Bundle / APK...**
2. **Android App Bundle** 선택 → **Next**
3. **Create new...** 클릭 후 키스토어 저장 위치, 비밀번호, 키 별칭(alias), 키 비밀번호, 이름/조직 입력 → **OK**
   - 예: 파일 이름 `boxtobillionaire-release.jks` (프로젝트 폴더 **밖** 안전한 곳에 보관)
4. Module: **`app`** 선택 → **Next** → **release** 빌드 변형 선택 → **Create**
5. 생성된 AAB 경로:
   ```
   android/app/build/outputs/bundle/release/app-release.aab
   ```

> ⚠️ **키스토어 파일과 비밀번호를 잃어버리면 같은 앱을 다시 업데이트할 수 없습니다.** 파일은 절대 공유·커밋하지 말고(이미 `.gitignore`에 `*.jks`, `*.keystore` 제외됨) 비공개 클라우드 + USB 등으로 이중 백업하세요.

CLI로 빌드하는 방법(선택):
```bash
cd android
./gradlew bundleRelease        # macOS/Linux
gradlew.bat bundleRelease      # Windows
```

### 5-2. Play Console 등록·출시 체크리스트
Play Console: <https://play.google.com/console>

- [ ] **개발자 계정 가입**: 1회 등록비 **US$25** + 신분 확인(개인 계정은 신분증 제출 등)
- [ ] **앱 만들기**: 앱 이름 `박스집 탈출: 건물주 키우기`, 기본 언어 한국어, **게임** 선택, 무료 앱으로 시작
- [ ] **앱 공개 설정 > 앱 액세스 권한**: 로그인 없이 모든 기능을 사용할 수 있음("모든 기능 사용 가능")으로 선택 (Firebase Auth는 쓰지 않으므로 로그인 없음)
- [ ] **광고 포함 여부**: 현재 광고 없음 → "아니요" (나중에 AdMob을 붙이면 "예"로 변경)
- [ ] **콘텐츠 > 개인정보처리방침**: 공개 URL **필수**. 이제 Firebase Firestore를 쓰므로 "닉네임·기기 식별자·보상 우편/쿠폰 사용 기록이 Google Firebase Firestore에 저장됨"을 명시하고, 게임 진행도는 기기 `localStorage`에만 저장된다고 적으세요.
- [ ] **콘텐츠 > 데이터 보안 양식**: 로컬 모드만 쓰면 수집 "아니요"지만, **Firebase를 연결하면 닉네임·기기 ID·보상 기록을 Firestore에 저장·전송**하므로 해당 항목(앱 기능, 사용자 ID 등)을 기재해야 합니다.
- [ ] **콘텐츠 > 자체 등급 분류 설문**: 질문에 답해 등급 산정 (폭력성·광고·결제 등 없음)
- [ ] **콘텐츠 > 타깃 연령 및 대상**: 아동용 아님, 연령대 선택
- [ ] **콘텐츠 > 앱 카테고리 및 태그**: 게임 > 캐주얼(또는 시뮬레이션), 태그 입력
- [ ] **스토어 등록정보**: 앱 아이콘(512×512 PNG), 피처 그래픽(1024×500 PNG), 스크린샷 최소 2장, 짧은 설명(80자 이내), 전체 설명
- [ ] **버전 관리**: 업데이트할 때마다 `android/app/build.gradle`의 `versionCode`를 1씩 올리고 `versionName`(예: `1.0.0`)을 변경하세요.
  - 최초 출시 전에는 `applicationId "com.myammi.boxtobillionaire"`도 바꿀 수 있지만 **한 번 출시하면 패키지명은 변경 불가**입니다. (바꾸려면 `capacitor.config.json`의 `appId`를 고친 뒤 `android/` 폴더를 지우고 `npx cap add android`부터 다시)
- [ ] **비공개 테스트(필수)**: **개인 개발자 계정**은 프로덕션 출시 전에 **비공개 테스트(Closed testing)에 테스터 12명 이상이 14일 연속 참여**해야 합니다. (2026년 기준, 조직/법인 계정은 예외 규정이 있을 수 있으니 Play Console 안내 확인)
  - Play Console > **테스트 및 출시 > 테스트 > 비공개 테스트** 트랙에서 새 버전을 만들고 `app-release.aab` 업로드
  - 테스터 이메일 목록을 등록해 옵트인 링크를 공유(또는 Google 그룹/이메일 목록으로 초대). 12명 이상이 14일 동안 중간에 빠지지 않고 참여해야 조건이 채워집니다.
- [ ] **출시 검토 및 게시**: 심사는 보통 몇 시간~며칠 걸립니다. 승인되면 프로덕션 트랙으로 승격 출시합니다.
- [ ] **유료 앱/인앱 결제를 쓸 경우**: Play Console에서 상인(merchant) 계정·결제 프로필 설정이 별도로 필요합니다. (현재 게임은 무료·결제 없음)

> Play Console 정책과 요구 사항(타깃 API 레벨, 테스터 수 등)은 수시로 바뀝니다. 업로드 시점에 Play Console이 표시하는 최신 요구사항을 확인하세요.

---

## 6. 🧹 출시 전 테스트 쿠폰(`은찬`·`1조`) 삭제 체크리스트

은찬 님이 **"모든 쿠폰 이름은 나중에 다 삭제 예정"**이라고 해 둔 테스트 쿠폰입니다. 출시 전에 아래를 **모두** 끝내세요.

- [ ] **1. 게임 코드의 로컬 쿠폰 삭제** — `www/index.html`을 열고 `const COUPONS = {` 를 찾습니다(약 3,000번째 줄 부근, `🎟️ 쿠폰 시스템` 주석 아래). `은찬`·`1조` 두 항목이 들어 있는 객체를 아래처럼 **빈 객체**로 바꿉니다:
  ```js
  const COUPONS = {};
  ```
  - `'은찬'` → 루비 1,000개(무제한), `'1조'` → 1조 원(무제한) 두 줄이 사라졌는지 확인하세요.
  - 고친 뒤 `npx cap sync android` → APK/AAB 다시 빌드.
  - (참고: `원본 box-to-billionaire/index.html`은 건드리지 말고, 이 패키지의 `www/index.html`만 고쳐 출시 빌드에 반영하세요. 다음에 원본을 다시 복사할 때도 같은 작업이 필요합니다.)
- [ ] **2. 기존 기기에 남은 쿠폰 우편 정리** — 이미 쿠폰을 써 본 기기에는 `bb_custom_mails`(우편함)와 `bb_cpn_은찬`·`bb_cpn_1조`(사용 기록)가 남아 있습니다. 테스트 기기는 **설정 → 게임 초기화**로 비우거나 앱을 삭제 후 재설치하세요. (쿠폰 코드가 없어지면 새 사용은 불가)
- [ ] **3. 원격 테스트 쿠폰 삭제** — 운영자 콘솔(`admin/send-reward.html`)의 **④ 원격 쿠폰 관리** 목록에서 테스트 쿠폰을 **[삭제]**, 또는 Firebase 콘솔 > Firestore Database 에서 `coupons` 컬렉션의 테스트 문서를 모두 삭제. (삭제하면 사용 기록 `uses`도 함께 정리)
- [ ] **4. 테스트 우편·닉네임·리더보드 정리** — Firestore 콘솔에서 `mails`·`nicknames`·`leaderboard` 컬렉션의 테스트 데이터를 삭제(또는 운영자 콘솔의 [명부에서 해제]·우편 [삭제]·리더보드 [삭제]).
- [ ] **5. 운영자 콘솔 분리** — `admin/send-reward.html`이 `www/` 안에 들어가지 않았는지 확인(이 패키지에서는 `www/` 밖에 있어 APK에 포함되지 않습니다). 서버·스토어에 올리지 마세요.
- [ ] **6. Firestore 규칙 잠그기** — `firestore.rules` 맨 아래의 **"출시 전(Auth 전환) 예시"**로 교체하고 Firebase 콘솔 [규칙] 탭에 게시. (지금 규칙은 누구나 우편·쿠폰을 쓸 수 있는 테스트용)
- [ ] **7. 새 빌드로 최종 검증** — 새 기기/새 설치에서: 닉네임 중복 차단 동작, 운영자 우편 수령, 원격 쿠폰 1회 제한/무제한/만료, 리더보드 자동 제출·순위 표시, `은찬`·`1조` 입력 시 "없는 쿠폰 코드예요." 표시 확인.
- [ ] **8. 버전 올리기** — `android/app/build.gradle`의 `versionCode`/`versionName` 갱신 후 서명된 AAB 생성.

---

## 7. 광고(AdMob) · 인앱결제(Play Billing) 네이티브 플러그인 추가 위치

현재 게임에는 광고·결제 SDK가 전혀 없고, 인앱 결제 버튼은 "스토어 출시 후 열려요!" 안내만 띄웁니다. 나중에 붙일 때의 위치와 방법입니다. **붙이는 즉시 Play Console의 "광고 포함 여부"·"데이터 보안" 양식을 다시 작성해야 합니다.**

### 7-1. 설치(플러그인) 위치 — 프로젝트 폴더에서 실행
```bash
# AdMob 광고 (Capacitor 9 호환 커뮤니티 플러그인)
npm install @capacitor-community/admob
npx cap sync android

# 구글 플레이 빌링(인앱 결제) — 둘 중 하나 선택
npm install cordova-plugin-purchase                          # 직접 제어 (내부적으로 Play Billing 사용)
# 또는
npm install @revenuecat/purchases-capacitor                  # RevenueCat 래퍼(계정 필요)
npx cap sync android
```
- AdMob 앱 ID는 `npx cap add android`로 생긴 **`android/app/src/main/AndroidManifest.xml`**의 `<application>` 태그 안에 추가합니다:
  ```xml
  <meta-data
      android:name="com.google.android.gms.ads.APPLICATION_ID"
      android:value="ca-app-pub-...~..."/>
  ```
- 개발 중에는 반드시 **테스트 광고 단위 ID**를 사용하세요. 실제 광고 ID를 직접 누르면 정책 위반으로 계정이 정지될 수 있습니다.
- Play Console > **수익 창출 > 제품 > 인앱 상품**에서 상품 ID를 등록해야 하며, 테스트하려면 AAB를 내부/비공개 테스트 트랙에 최소 한 번 업로드해야 합니다. 상인 계정도 필요합니다.

### 7-2. 게임 코드에서 연결할 위치 — `www/index.html`
| 기능 | 찾을 위치 | 연결 방법 |
|---|---|---|
| 💎 루비 충전 팩 4종 | `function renderRubyShop()` (주석 `💎 루비 충전 모달 (인앱 구매 패키지 — 현재 연동 대기)`) | 각 팩 버튼의 `showToast('인앱 결제는 스토어 출시 후 열려요! ...')` 부분을 플러그인 구매 호출로 바꾸고, 결제 성공 콜백에서 `state.ruby += 개수; saveAll(); renderHeader();` |
| 👑 영구 자동터치 + 광고 제거 (14,900원) | `function renderShopTabInto()` 안 `id: 'perm_auto'` 항목의 `isIAP: true` 버튼(`showToast('스토어 출시 후 14,900원 인앱 결제로 열려요!')`) | 결제 성공 시 `writeKey('bb_autotap_perm', '1'); autoTapPerm = true; updateAutoTapUI(); saveAll();` |
| 🎫 황금 로또 복권 열기 | 같은 함수의 `id: 'lotto_ticket'` 항목(`customClick: () => openLottoModal()`) | 광고 시청 보상(보상형 광고)으로 복권 1장 지급 등 |
| 👑 영구 자동터치 루비(💎300) 버튼 | `$autoTapPermBtn` 클릭 리스너 (`updateAutoTapUI()` 근처) | 루비로 해금하는 기존 경로 유지 또는 광고 보상 연결 |

- 결제·광고 플러그인은 `window.Capacitor.Plugins.AdMob` / `Capacitor.Plugins.Purchases` 같은 전역으로 접근하므로, 게임 스크립트 안에서 `if (window.Capacitor && Capacitor.Plugins) { ... }` 처럼 확인 후 호출하세요. (웹 미리보기에서는 버튼이 기존 안내 토스트를 띄우도록 유지)
- Play Console에서 **"광고 포함"을 "예"**로, 데이터 보안 양식에 **광고 ID(AD_ID)·구매 내역** 수집을 반영하세요.

---

## 8. 게임을 수정할 때

1. 보통은 **원본 `box-to-billionaire/index.html`에서 게임을 고친 뒤**, 이 패키지의 `www/index.html`에 반영합니다.
   - ⚠️ 이 패키지의 `www/index.html`에는 **Firebase 최소 훅(`☁️` 주석이 붙은 여러 곳)**과 `</body>` 직전 **로더 `<script>`**가 들어 있습니다. 원본 파일을 그대로 덮어쓰면 훅이 사라져 클라우드 기능(닉네임 중복 확인·원격 우편·원격 쿠폰·리더보드 자동 제출)이 조용히 멈춥니다.
   - 원본을 덮어쓴 경우 아래 **9번의 훅 위치 목록**을 보고 다시 넣거나, 원본과 `www/index.html`을 diff 해서 Firebase 훅 부분만 병합하세요.
2. WebP 이미지를 바꾸거나 추가할 때는 `box-to-billionaire/*.webp`와 `www/*.webp`를 함께 맞추세요. (파일 이름은 `index.html`의 `STAGE_VISUAL_SRC`·`JOB_ICON_SRC`·`ASSET_ICON_SRC` 매핑을 따름)
3. `www/firebase-config.js`(내 설정)는 이 zip에 들어 있지 않으니, 덮어쓰기와 무관하게 유지됩니다.
4. 동기화 후 다시 빌드:
   ```bash
   npx cap sync android
   # 또는 npm run sync
   ```
5. 이미 출시했다면 `android/app/build.gradle`의 `versionCode`를 올려 새 AAB를 업로드하세요.

---

## 9. Firebase 연동 훅 위치 (수정·병합용)

`www/index.html`에서 **`☁️`** 를 검색하면 전부 찾을 수 있습니다.

| 위치(검색어) | 하는 일 |
|---|---|
| `markRemoteClaimed(m)` (우편 1개 받기 / 모두 받기, 2곳) | 받은 우편이 원격 우편이면 서버에 `claimed:true` 표시 |
| `$mailBtn.addEventListener('click'...)` 안 `pullRemoteMails()` | 우편함을 열 때 원격 우편 새로고침 |
| `====== ☁️ Firebase 원격 우편·닉네임 연동 훅 ======` 블록 | `getDeviceUid`, `cloudReady`, `pushRemoteMailToLocal`, `markRemoteClaimed`, `pullRemoteMails`, `syncLeaderboard` 함수와 `bb-cloud-ready` 이벤트 리스너, 30초 리더보드 제출 타이머 |
| `$couponBtn.addEventListener('click'...)` 안 `redeemRemoteCoupon` | 로컬 쿠폰(`COUPONS`)에 없으면 원격 쿠폰 검증·지급 |
| `const __keepUid = getDeviceUid()` (게임 초기화) | 초기화해도 기기 ID는 유지 |
| `$saveNickBtn.addEventListener('click'...)` 안 `claimUniqueNickname` | 클라우드 모드에서 닉네임 중복 검사 후 저장 |
| `visibilitychange` 리스너의 `else pullRemoteMails()` | 앱으로 돌아오면 원격 우편 확인 (앱을 나갈 때·돌아올 때 `syncLeaderboard()`로 리더보드 점수도 제출) |
| 부팅부의 `pullRemoteMails();` 와 `syncLeaderboard();` | 앱 시작 시 원격 우편 확인 / 리더보드 점수 제출 (클라우드 준비 전이면 건너뜀) |
| `</body>` 직전 로더 `<script>` | `firebase-config.js`(선택) → `firebase-bridge.js` → `BB_CLOUD.autoInit()` 안전 로드 |

> 로컬 모드(`firebase-config.js` 없음/빈 값)에서는 `cloudReady()`가 항상 `false`라서 위 훅은 전부 아무 일도 하지 않고, 게임은 원본과 똑같이 동작합니다.

---

## 10. ⚠️ 주의사항 (중요)

- 이 패키지는 **피클(Pickle) 앱 안의 미니앱 저장 데이터와 자동으로 동기화되지 않는 독립 빌드용 사본**입니다.
- 게임 진행도·우편함은 그 폰의 WebView `localStorage`(키 이름 `bb_*`)에만 저장됩니다. 앱을 삭제하면 함께 사라지며, 다른 폰이나 피클 앱과 자동으로 공유되지 않습니다. (Firestore에는 닉네임 명부·원격 우편·쿠폰만 저장)
- 원본 `box-to-billionaire/index.html`과 WebP 원본은 이 패키지를 만들 때 **변경하지 않았습니다.** 수정은 항상 이 패키지의 `www/` 사본에서 하세요.
- `admin/send-reward.html`은 PC용 도구입니다. `www/`에 넣거나 배포하지 마세요.
- 업로드용 키스토어(`*.jks` / `*.keystore`)와 비밀번호는 절대 외부에 공개·커밋하지 마세요. 잃어버리면 업데이트가 불가능합니다.
- 앱 이름·아이콘·패키지명은 Play 스토어에 한 번 출시하면 바꾸기 어렵습니다. (패키지명은 변경 불가)
- Firestore **무료(Spark) 요금제**는 저장 1GiB, 하루 읽기 5만·쓰기 2만·삭제 2만 회입니다. 사용자가 늘면 Blaze(종량제) 전환과 예산 알림 설정을 검토하세요.
- **리더보드 점수**(`totalMoney`·`tierIdx`·`rebirth`)는 앱이 보내는 클라이언트 값이라 이론적으로 조작이 가능합니다. 친구끼리 가볍게 보는 랭킹 용도로 쓰고, 출시 후 공신력 있는 순위가 필요하면 서버 검증(Cloud Functions 등)을 검토하세요.

---

## 11. 참고: `window.BB_CLOUD` API 요약

| 함수 | 설명 |
|---|---|
| `autoInit()` / `init(cfg)` | 설정 확인 후 Firestore 준비. 설정이 비면 로컬 모드. 준비되면 `window`에 `bb-cloud-ready` 이벤트 발생 |
| `isCloudReady()` / `getMode()` / `getStatus()` | 현재 모드 확인 |
| `claimUniqueNickname(nickname, uid)` | 트랜잭션으로 `nicknames/{키}` 중복 확인 후 유일 등록 |
| `fetchRemoteMails(nickname, { markClaimed })` | `mails/{키}/items`의 미수령 우편 조회 (+ 선택적 수령 완료 표시) |
| `markRemoteMailClaimed(nickname, mailId)` | 우편 수령 완료 표시 |
| `redeemRemoteCoupon(code, nickname)` | `coupons/{code}` 조회·검증(활성·만료·1회 제한/무제한) 후 보상 정보 반환 |
| `submitLeaderboardScore({ nickname, totalMoney, tierIdx, rebirth, uid? })` | `leaderboard/{키}`에 내 최신 점수·단계·환생 저장 (없으면 생성, 있으면 덮어씀 · 로컬 모드면 no-op) |
| `fetchLeaderboard(limit = 50)` | `leaderboard`를 `totalMoney` 내림차순 TOP N으로 조회 (`{ ok, entries:[{rank, nickname, totalMoney, tierIdx, rebirth, updatedAtMs}] }`) |
| `nickKey(nickname)` / `normalizeNickname(nickname)` | 닉네임 문서 키 계산 / 정규화 |

자세한 데이터 구조와 문제 해결은 **`FIREBASE_SETUP_KR.md`**를 보세요.
