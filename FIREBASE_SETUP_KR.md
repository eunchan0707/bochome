# 🔥 Firebase 연동 단계별 가이드 — 박스집 탈출: 건물주 키우기

이 문서는 **「박스집 탈출: 건물주 키우기」** 안드로이드 앱에 **Firebase Firestore**를 연결해서

1. **닉네임 중복 차단** (전 세계 누구도 같은 닉네임을 두 번 쓸 수 없음)
2. **특정 닉네임에게 원격으로 돈·루비 우편 지급** (`admin/send-reward.html` 운영자 콘솔)
3. **앱 업데이트 없이 원격 쿠폰 추가·삭제** (1회 제한 / 무제한 / 만료일)
4. **실시간 리더보드** — 닉네임을 등록한 플레이어끼리 누적 자산(`totalMoney`) 순위를 공유 (앱이 자동 제출, `leaderboard` 컬렉션)

을 쓰기 위한 순서를 처음부터 끝까지 안내합니다. **PC 브라우저와 Google 계정만 있으면 10~15분**이면 됩니다.

> 💡 **가장 중요한 성질**: `www/firebase-config.js` 파일이 없거나 6개 값이 비어 있으면, 앱은 **아무 오류 없이 "로컬 모드"**로 동작합니다. 게임은 예전처럼 100% 오프라인으로 돌아가고, 우편·쿠폰은 기기 안에만 저장돼요. Firebase 설정을 넣는 순간부터 클라우드 기능이 살아납니다.

---

## 📋 목차

- [준비물](#준비물)
- [① Firebase 콘솔 프로젝트 만들기](#-firebase-콘솔-프로젝트-만들기)
- [② Firestore 데이터베이스 만들기](#-firestore-데이터베이스-만들기)
- [③ firestore.rules 복붙하기](#-firestorerules-복붙하기)
- [④ 웹 앱 설정값 6개를 www/firebase-config.js에 붙여넣기](#-웹-앱-설정값-6개를-wwwfirebase-configjs에-붙여넣기)
- [⑤ admin/send-reward.html로 원격 지급 테스트하기](#-adminsend-rewardhtml로-원격-지급-테스트하기)
- [⑥ 앱에서 확인하는 동작 (닉네임 중복 · 우편 · 쿠폰)](#-앱에서-확인하는-동작)
- [🗂️ Firestore 데이터 구조](#-firestore-데이터-구조)
- [🧩 앱 속 연동 방식 (firebase-bridge.js)](#-앱-속-연동-방식-firebase-bridgejs)
- [🛠️ 자주 겪는 문제와 해결](#-자주-겪는-문제와-해결)
- [🔐 보안 · 출시 전 꼭 바꿔야 할 것](#-보안--출시-전-꼭-바꿔야-할-것)

---

## 준비물

- Google 계정 (Firebase 무료 **Spark 요금제**면 충분: Firestore 저장 1GiB, 하루 읽기 5만·쓰기 2만·삭제 2만 회)
- PC 브라우저 (Chrome / Edge / Safari 아무거나)
- 이 패키지 폴더(`box-to-billionaire-android/`)가 풀려 있는 PC
- 테스트할 안드로이드 폰 (앱 설치본 — `README.md`의 빌드 방법 참고)

---

## ① Firebase 콘솔 프로젝트 만들기

1. <https://console.firebase.google.com> 에 접속해 Google 계정으로 로그인합니다.
2. **프로젝트 추가** (또는 **프로젝트 만들기**) 클릭.
3. 프로젝트 이름을 입력합니다. 예: `box-to-billionaire` (이름은 나중에 바꿀 수 있어요. 내부 프로젝트 ID는 자동 생성됩니다.)
4. **Google 애널리틱스**: 켜도 되고 꺼도 됩니다. (지금은 안 써도 됨. 껐다면 선택 단계가 줄어듭니다.)
5. **프로젝트 만들기** → 잠시 기다린 뒤 **계속**을 누르면 콘솔 메인 화면이 나옵니다.

---

## ② Firestore 데이터베이스 만들기

1. 왼쪽 메뉴에서 **[빌드] > [Firestore Database]** 클릭.
2. **데이터베이스 만들기** 클릭.
3. **보안 규칙으로 시작 / 프로덕션 모드로 시작** 중 무엇을 골라도 괜찮습니다. 바로 다음 단계에서 우리가 만든 `firestore.rules`로 덮어쓸 거예요.
   - 기본 선택은 **프로덕션 모드로 시작**입니다. 그대로 두고 진행하세요.
4. **데이터베이스 위치**: `asia-northeast3 (서울)`을 추천합니다. (위치는 나중에 바꿀 수 없으니 한국 사용자가 많으면 서울로!)
5. **만들기** → 1분 정도 기다리면 데이터베이스가 준비됩니다.

---

## ③ firestore.rules 복붙하기

1. Firestore Database 화면 상단의 **[규칙]** 탭 클릭.
2. 편집기가 열리면 안에 있던 기본 규칙을 **전부 지우고**, 이 패키지의 **`firestore.rules` 파일 내용 전체**를 복사해 붙여넣습니다.
3. 오른쪽 위 **[게시]** 클릭 → "규칙이 게시됨" 메시지가 나오면 성공. (보통 1분 안에 앱에 적용됩니다.)

> ⚠️ `firestore.rules`는 **개발·테스트용** 설정이에요. 우편 발송·쿠폰 관리는 누구나 쓸 수 있게 열려 있고, 닉네임만 "처음 등록한 기기"가 지키도록 해 둔 상태입니다. 출시 전에는 파일 맨 아래에 주석으로 적어 둔 **"출시 전(Auth 전환) 예시"**로 바꿔야 합니다. ([보안 · 출시 전 꼭 바꿔야 할 것](#-보안--출시-전-꼭-바꿔야-할-것) 참고)

---

## ④ 웹 앱 설정값 6개를 www/firebase-config.js에 붙여넣기

### 4-1. 콘솔에서 설정값 복사

1. Firebase 콘솔 왼쪽 위 **⚙️ 톱니바퀴 > 프로젝트 설정** 클릭.
2. **일반** 탭 → 아래로 스크롤 → **내 앱** 영역 → **웹 앱** 아이콘 **`</>`** 클릭.
3. 앱 닉네임을 입력합니다. 예: `건물주 키우기 웹` → **앱 등록**.
4. **SDK 설정 및 구성** 영역이 나오면 **구성** 라디오 버튼을 선택하고, 아래처럼 생긴 코드를 복사합니다:

```js
const firebaseConfig = {
  apiKey: "AIzaSyD-xxxxxxxxxxxxxxxxxxxxxxxx",
  authDomain: "box-to-billionaire.firebaseapp.com",
  projectId: "box-to-billionaire",
  storageBucket: "box-to-billionaire.firebasestorage.app",
  messagingSenderId: "123456789012",
  appId: "1:123456789012:web:abcdef1234567890abcdef"
};
```

### 4-2. 파일 만들기

1. 패키지 폴더의 `www/` 안에서 **`firebase-config.example.js`** 파일을 복사합니다.
2. 같은 `www/` 폴더에 이름을 **`firebase-config.js`** 로 바꿔 저장합니다.
   - Windows: 파일 선택 → `Ctrl+C` → `Ctrl+V` → 이름 바꾸기를 `firebase-config.js`로
   - macOS/Linux 터미널: `cd box-to-billionaire-android/www && cp firebase-config.example.js firebase-config.js`
3. `firebase-config.js`를 메모장/VS Code 등 텍스트 편집기로 열고, 따옴표 안 6곳에 위에서 복사한 값을 넣습니다:

```js
window.BB_FIREBASE_CONFIG = {
  apiKey: "AIzaSyD-xxxxxxxxxxxxxxxxxxxxxxxx",
  authDomain: "box-to-billionaire.firebaseapp.com",
  projectId: "box-to-billionaire",
  storageBucket: "box-to-billionaire.firebasestorage.app",
  messagingSenderId: "123456789012",
  appId: "1:123456789012:web:abcdef1234567890abcdef"
};
```

4. 저장하면 끝! (`apiKey`·`projectId`·`appId` 세 개만 채워져도 연결됩니다. 나머지는 비워도 동작해요.)

> 💡 **이 6개 값은 비밀번호가 아닙니다.** 웹 앱 설정값은 앱 안에 들어가면 누구나 볼 수 있는 공개 정보예요. 실제 보안은 ③의 **Firestore 규칙**으로 합니다.
>
> 💡 **인터넷 없이 SDK까지 앱에 넣고 싶다면(선택)**: 아래 두 파일을 내려받아 `www/vendor/` 폴더에 넣고,
> `firebase-config.js` 맨 아래 주석 `// window.BB_FIREBASE_SDK_BASE = 'vendor/';` 의 주석을 풀어 주세요.
> - <https://www.gstatic.com/firebasejs/12.9.0/firebase-app-compat.js>
> - <https://www.gstatic.com/firebasejs/12.9.0/firebase-firestore-compat.js>
>
> (기본값은 위 CDN에서 불러옵니다. Firestore 통신 자체는 어느 경우든 인터넷이 필요해요.)

---

## ⑤ admin/send-reward.html로 원격 지급 테스트하기

이제 **운영자 콘솔**로 내 폰(또는 친구 폰)에 돈·루비를 직접 보내 봅니다.

### 5-1. 앱 준비 (폰)

1. `README.md`대로 APK를 만들어 폰에 설치하고 앱을 엽니다. (이미 설치돼 있다면 `npx cap sync android` 후 다시 빌드·설치)
2. 첫 실행 때 나오는 **📝 닉네임 설정** 창에서 원하는 닉네임을 입력합니다. 예: `테스트은찬`
   - 클라우드 모드에서는 닉네임을 저장할 때 Firestore 트랜잭션으로 **중복 검사**를 해요.
   - 이미 다른 기기가 쓰는 닉네임이면 `'닉네임' 닉네임은 이미 누군가 사용 중이에요!` 토스트가 뜨고 저장되지 않습니다.
   - 방금 만든 닉네임은 Firebase 콘솔의 `nicknames` 컬렉션에 생깁니다.

### 5-2. 운영자 콘솔 열기 (PC)

1. PC에서 `admin/send-reward.html` 파일을 **더블클릭**해 브라우저(Chrome/Edge 추천)로 엽니다.
2. **① Firebase 연결** 칸의 큰 입력칸에, 아까 복사한 SDK 스니펫(또는 `firebase-config.js` 파일 내용 전체)을 붙여넣고 **[📋 자동 인식]** 클릭 → 6개 칸이 자동으로 채워집니다.
3. **[🔌 연결 저장]** 클릭 → 상태 배지가 **🟢 연결됨 · 내 프로젝트 ID**로 바뀌면 성공!
   - 설정은 이 PC 브라우저에 저장돼서, 다음에 열 때는 자동으로 연결을 시도합니다.
4. **② 닉네임 검색**에 `테스트`를 넣고 **[🔍 검색]** → 방금 폰에서 등록한 닉네임이 보입니다 → **[선택]** 클릭.

### 5-3. 돈·루비 우편 보내기

1. **③ 우편 보내기**에서:
   - **받는 닉네임**: 자동으로 채워집니다 (`테스트은찬`)
   - **돈 (원)**: `1조` 라고 입력하거나 빠른 입력 버튼 **[1조원]** 클릭 (숫자 `1000000000000`도 가능)
   - **루비**: `1000` 입력 (또는 빠른 입력 **[1,000]**)
   - **제목 / 메시지**: 원하는 대로 (기본값 그대로 OK)
2. **[📮 우편 발송]** 클릭 → `✅ '테스트은찬' 님에게 우편을 보냈어요!` 메시지가 나오면 발송 완료.
   - 아래 **우편함 목록**에 방금 보낸 우편이 **🟡 미수령** 상태로 보입니다.
3. **폰 앱에서 확인**:
   - 앱을 다시 켜거나 다른 앱에 갔다가 돌아오면 자동으로 원격 우편을 확인합니다.
   - 또는 화면 위쪽 **📬 우편** 버튼을 눌러 우편함을 엽니다.
   - `📬 운영자 우편 1통이 도착했어요!` 토스트와 함께 우편함에 우편이 나타납니다.
   - **[받기]** (또는 **[모두 받기]**) 클릭 → 돈·루비가 즉시 지급되고, 잠시 뒤 PC 콘솔의 우편함을 새로고침하면 **🟢 수령 완료**로 바뀝니다.
4. 같은 우편은 한 번 받으면 사라지고, 다시 앱을 껐다 켜도 중복 지급되지 않습니다. (수령한 우편은 기기 `localStorage`에 `bb_mc_{우편ID}=1`로 기록되고, 서버에도 `claimed: true`로 표시돼요.)

### 5-4. 원격 쿠폰 만들기 · 지우기

1. **④ 원격 쿠폰 관리**에서:
   - **쿠폰 코드**: `WELCOME2027` (앱에 박힌 로컬 쿠폰 `은찬`·`1조`와 **다른** 코드를 쓰세요!)
   - **루비**: `500` (또는 **돈**에 `1억` 등)
   - **무제한 사용**: 체크를 **풀면 1회 제한**(같은 닉네임은 딱 한 번), **체크하면 무제한**(받을 때마다 지급)
   - **만료일시**: 비우면 무기한. 날짜를 넣으면 그 시각 이후엔 `기간이 지난 쿠폰이에요.`가 뜹니다.
   - **활성**: 체크를 풀면 잠시 사용 중지(앱에서는 "없는 쿠폰 코드예요."로 보임)
2. **[💾 쿠폰 저장 / 수정]** → 아래 목록에 쿠폰이 나타납니다.
3. **폰 앱에서 사용**: **⚙️ 설정 → 🎟️ 쿠폰 코드 입력**에 `WELCOME2027` 입력 → **[등록]**
   - 성공: `쿠폰 완료! 💎 500 루비 우편함으로 보냈어요!` → 우편함에 보상이 들어오고 **[받기]**로 수령.
   - 1회 제한 쿠폰을 같은 닉네임으로 다시 입력: `이미 사용한 쿠폰이에요!`
   - 만료된 쿠폰: `기간이 지난 쿠폰이에요.`
   - 존재하지 않는 코드: `없는 쿠폰 코드예요.`
4. **삭제**: 목록에서 **[삭제]** → 확인 → 쿠폰과 사용 기록(`uses`)이 함께 지워져서, 같은 코드를 다시 만들면 처음부터 다시 쓸 수 있습니다.
   - 수정하고 싶으면 **[불러오기]**로 입력칸에 올린 뒤 값을 바꿔 저장하세요. (사용 횟수·사용 기록은 유지)

### 5-5. 닉네임 명부 관리

- **② 닉네임 검색** 목록에서 **[명부에서 해제]**를 누르면 `nicknames/{닉네임키}` 문서가 삭제됩니다.
  - 앱을 삭제·재설치해서 기기 ID가 바뀐 플레이어가 예전 닉네임을 다시 쓰고 싶을 때, 또는 테스트 닉네임을 치울 때 사용하세요.
  - 해제해도 그 닉네임의 우편함(`mails/...`)은 그대로 남습니다.
- 닉네임은 영문 대소문자를 구분하지 않습니다 (`BoxKing` = `boxking`). 앞뒤 공백은 무시해요.
- 앱에서 닉네임을 다른 이름으로 바꾸면, **예전 닉네임은 명부에 그대로 남습니다**(다른 사람이 그 이름을 쓸 수 없음). 필요 없는 예전 닉네임은 [명부에서 해제]로 지워 주세요. 같은 기기는 예전 닉네임으로 다시 돌아갈 수 있습니다.

### 5-6. 실시간 리더보드 확인 · 테스트

- 앱은 **클라우드 모드**에서 닉네임을 저장한 뒤부터 아래 시점에 내 점수를 `leaderboard/{닉네임키}` 문서로 자동 저장합니다:
  - 앱 시작(클라우드 연결 완료 시) · 닉네임 저장 직후 · 앱을 나가거나 돌아올 때 · **30초마다** (점수가 그대로면 쓰지 않음)
  - 저장 내용: `nickname` · `totalMoney`(게임의 누적 수익 `state.total`) · `tierIdx`(현재 단계) · `rebirth`(환생 횟수) · `uid`(기기 ID) · `updatedAt`
- **운영자 콘솔**(`admin/send-reward.html`)맨 아래 **⑤ 🏆 리더보드 미리보기**에서 **[🔄 리더보드 새로고침]**을 누르면 `totalMoney` 내림차순 TOP 50이 보입니다 (🥇🥈🥉 순위 · 닉네임 · 자산 · 단계 · 환생 · 업데이트 시각).
- **테스트 방법**:
  1. 폰 앱에서 닉네임을 저장하고 30초쯤 플레이(또는 앱을 껐다 켜기) → 콘솔에서 리더보드 새로고침 → 방금 닉네임이 보이면 성공.
  2. Firestore 콘솔에서 직접 테스트 항목을 만들어도 됩니다: 컬렉션 **`leaderboard`** → 문서 ID 아무거나(예: `n_test1`) → 필드 `nickname`(문자열), `totalMoney`(숫자, 예: `1000000000000`), `tierIdx`(숫자, 예: `12`), `rebirth`(숫자, 예: `0`), `uid`(문자열).
  3. 순위 바꾸기: 아무 문서의 `totalMoney`를 크게/작게 고쳐 보고 새로고침 — 내림차순으로 줄이 바뀌는지 확인.
  4. 게임 화면에서 랭킹을 직접 보여 주고 싶을 때: `BB_CLOUD.fetchLeaderboard(50).then(res => ...)` → `res.entries`(순위·닉네임·totalMoney·tierIdx·rebirth)를 그대로 그리면 됩니다. (이 패키지의 게임 화면에는 아직 랭킹 보기 UI가 없고, 운영자 콘솔 미리보기와 API만 들어 있습니다.)
- **인덱스 안내**: `leaderboard`를 `totalMoney` 내림차순으로 조회하는 것은 **단일 필드 정렬**이라 Firestore **자동 단일 필드 인덱스**로 바로 동작합니다. (별도 색인 생성 불필요. 나중에 `where` 조건을 붙여 복합 쿼리로 바꾸면 콘솔에 뜨는 링크에서 복합 색인을 만들면 됩니다.)
- `firestore.rules`를 이미 게시해 둔 상태라면, 이번에 바뀐 `firestore.rules`(leaderboard 규칙 포함)를 **[규칙]** 탭에 다시 붙여넣고 [게시]해야 리더보드가 동작합니다.

---

## ⑥ 앱에서 확인하는 동작

| 상황 | 클라우드 모드(설정값 있음) | 로컬 모드(설정값 비어 있음) |
|---|---|---|
| 닉네임 저장 | Firestore 트랜잭션으로 **중복 검사 후 등록** | 예전처럼 기기에만 저장 (중복 허용) |
| 앱 시작 / 앱으로 복귀 / 우편함 열기 | 내 닉네임의 **미수령 우편 자동 확인** | 아무 일 없음 (기존 `bb_custom_mails`만 표시) |
| 우편 [받기] / [모두 받기] | 돈·루비 지급 + 서버에 `claimed:true` 표시 | 기존과 똑같이 지급 |
| 쿠폰 입력 | 로컬 쿠폰(`은찬`·`1조`) → 없으면 **원격 쿠폰** 확인 | 로컬 쿠폰(`은찬`·`1조`)만 |
| 리더보드 | 닉네임이 있으면 점수(누적 자산·단계·환생)를 자동 제출 → `leaderboard`에 기록, 운영자 콘솔 ⑤에서 확인 | 아무 일 없음 (제출·조회 안 함) |
| 인터넷이 끊기면 | 닉네임 저장은 로컬로 계속, 우편·쿠폰 확인은 조용히 실패(게임 진행엔 지장 없음) | 원래 오프라인 |

- 게임 진행도·우편함은 예전처럼 **그 폰의 `localStorage`에 저장**됩니다. Firebase는 "닉네임 명부 · 원격 우편 · 원격 쿠폰"만 담당해요.
- 오프라인 상태에서 닉네임을 정했다면, 나중에 인터넷이 될 때 **⚙️ 설정 → 닉네임 → [저장하고 시작!]**을 한 번 더 눌러 명부에 등록해 주세요. (우편·쿠폰은 명부 등록 없이도 닉네임만 같으면 동작합니다.)
- 게임 초기화(설정 → 초기화)를 해도 기기 ID(`bb_uid`)는 유지되어, 같은 닉네임을 다시 저장할 수 있습니다.

---

## 🗂️ Firestore 데이터 구조

운영자 콘솔(Firestore Database → 데이터 탭)에서 직접 볼 수도 있는 구조입니다.

| 경로 | 필드 | 설명 |
|---|---|---|
| `nicknames/{닉네임키}` | `nickname`, `key`, `uid`, `createdAt` | 유일 닉네임 명부. `uid`는 기기 ID(`bb_uid`) |
| `mails/{닉네임키}/items/{우편ID}` | `title`, `msg`, `amount`(원), `ruby`, `claimed`(bool), `claimedAt`, `createdAt`, `sentBy` | 운영자가 보낸 우편. `claimed:false`인 것만 앱이 받음 |
| `coupons/{쿠폰코드}` | `code`, `title`, `msg`, `amount`, `ruby`, `repeatable`(bool), `active`(bool), `expiresAt`(timestamp\|null), `usedCount`, `createdAt`, `updatedAt` | 원격 쿠폰. `repeatable:true`면 무제한 |
| `coupons/{쿠폰코드}/uses/{닉네임키}` | `nickname`, `key`, `usedAt` | 1회 제한 쿠폰을 쓴 닉네임 기록 |
| `leaderboard/{닉네임키}` | `nickname`, `key`, `totalMoney`(숫자), `tierIdx`(숫자), `rebirth`(숫자), `uid`, `updatedAt` | 실시간 리더보드 내 기록. 닉네임키마다 1문서, 앱이 최신 점수로 덮어씀. 조회는 `totalMoney` 내림차순 |

**닉네임키 규칙** (앱과 운영자 콘솔이 동일하게 사용):

```js
' n_' + encodeURIComponent( 닉네임.trim().normalize('NFC').toLowerCase() )
예) "은찬"     → n_%EC%9D%80%EC%B0%AC
    "BoxKing" → n_boxking
```

---

## 🧩 앱 속 연동 방식 (firebase-bridge.js)

`www/index.html`은 `firebase-config.js`(선택)와 `firebase-bridge.js`를 `<script>`로 불러오고, `firebase-bridge.js`가 `window.BB_CLOUD`로 아래 함수를 제공합니다. `index.html`에는 **최소한의 훅만** 연결돼 있어요 (우편 동기화, 닉네임 중복 확인, 원격 쿠폰).

| 함수 | 하는 일 | 반환값(요약) |
|---|---|---|
| `BB_CLOUD.autoInit()` | 설정 확인 → 비어 있으면 로컬 모드, 있으면 SDK 로드·Firestore 준비. 준비되면 `bb-cloud-ready` 이벤트 발생 | `Promise<status>` |
| `BB_CLOUD.isCloudReady()` | 지금 Firestore를 쓸 수 있는지 | `true` / `false` |
| `BB_CLOUD.claimUniqueNickname(닉네임, uid)` | 트랜잭션으로 `nicknames/{키}` 중복 검사 후 등록 | `{ ok, created?, existing?, reason? }` (`reason:'taken'`) |
| `BB_CLOUD.fetchRemoteMails(닉네임, { markClaimed })` | `mails/{키}/items`의 미수령 우편 조회. `markClaimed:true`면 조회 즉시 수령 완료 표시 | `{ ok, mails:[{id, title, msg, amount, ruby, createdAtMs}], reason? }` |
| `BB_CLOUD.markRemoteMailClaimed(닉네임, 우편ID)` | 우편 하나를 `claimed:true`로 표시 | `{ ok, reason? }` |
| `BB_CLOUD.redeemRemoteCoupon(코드, 닉네임)` | `coupons/{코드}` 조회·검증(활성·만료·1회 제한/무제한). 성공 시 `usedCount` 증가 | `{ ok, title, msg, ruby, amount, label, reason? }` |
| `BB_CLOUD.submitLeaderboardScore({ nickname, totalMoney, tierIdx, rebirth, uid? })` | `leaderboard/{키}` 문서에 내 최신 점수·단계·환생 저장(없으면 생성, 있으면 덮어씀). 로컬 모드면 no-op | `{ ok, key, nickname, totalMoney, tierIdx, rebirth, reason? }` |
| `BB_CLOUD.fetchLeaderboard(limit = 50)` | `leaderboard` 컬렉션을 `totalMoney` 내림차순 TOP N으로 조회 (1~100명) | `{ ok, entries:[{ rank, key, nickname, totalMoney, tierIdx, rebirth, updatedAtMs }], reason? }` |
| `BB_CLOUD.nickKey(닉네임)` / `normalizeNickname(닉네임)` | 닉네임 정규화 / 문서 키 계산 | 문자열 |

**공통 오류 이유(`reason`)**: `local`(로컬 모드) · `not_initialized` · `empty` · `taken` · `used` · `expired` · `not_found` · `no_nickname` · `error`(네트워크/권한, `error` 문자열 포함)

---

## 🛠️ 자주 겪는 문제와 해결

| 증상 | 확인할 것 |
|---|---|
| 운영자 콘솔에서 연결 실패 `권한 거부(permission-denied)` | ③ `firestore.rules`를 [규칙] 탭에 붙여넣고 **[게시]**했는지 확인 → 게시 후 1분 기다렸다가 다시 시도 |
| `Firestore 데이터베이스를 찾을 수 없어요` | ② Firestore Database를 아직 안 만들었거나, 다른 프로젝트의 설정값을 넣은 경우 |
| `Firebase SDK를 불러오지 못했어요` | PC가 인터넷에 연결돼 있는지 확인. 사내망 등으로 `gstatic.com`이 막혀 있으면 [4-2의 vendor 방식](#4-2-파일-만들기) 사용 |
| 앱에서 우편이 안 보임 | ① `www/firebase-config.js`가 `www/index.html`과 **같은 폴더**에 있는지, ② 파일 안 6개 값이 채워졌는지, ③ 폰이 인터넷에 연결돼 있는지, ④ 앱에서 저장한 닉네임과 콘솔에서 보낸 닉네임이 **똑같은지**(대소문자 무시) 확인 → 앱의 **📬 우편** 버튼을 눌러 새로고침 |
| 앱에서 닉네임이 "이미 사용 중" | 다른 기기(또는 앱 재설치 전 본인)가 이미 등록한 닉네임입니다. 콘솔의 **[명부에서 해제]** 또는 다른 닉네임 사용 |
| 원격 쿠폰이 "없는 쿠폰 코드"로 나옴 | 앱이 클라우드 모드인지 확인(설정값·인터넷), 코드 앞뒤 공백·대소문자 확인(쿠폰 코드는 **대소문자를 구분**합니다), `active` 체크 확인, 로컬 쿠폰 `은찬`·`1조`와 겹치지 않는지 확인 |
| 바꾼 `index.html`이 앱에 반영 안 됨 | `npx cap sync android` 후 다시 빌드·설치. 폰에서 앱 삭제 후 재설치하면 확실 |
| 앱에서 무슨 일이 일어나는지 보고 싶다 | PC 크롬에서 `chrome://inspect` → 폰 USB 디버깅 → WebView 콘솔에서 `[BB_CLOUD]` 로그 확인 |
| `API key not valid` / `API 키 제한` 오류 | Google Cloud Console → API 및 서비스 → 사용자 인증 정보 → 브라우저 키의 **HTTP 리퍼러 제한**이 켜져 있으면 Firebase 웹 사용이 막힐 수 있어요. 기본값(제한 없음)으로 두거나 Capacitor 앱 출처를 허용하세요 |
| 리더보드가 비어 있음 | ① 앱이 클라우드 모드인지(설정값·인터넷), ② 앱에서 닉네임을 저장했는지, ③ **업데이트된 `firestore.rules`(leaderboard 규칙)를 다시 게시했는지**, ④ 앱을 30초 이상 켜 두거나 껐다 켰는지 확인 → 콘솔 ⑤에서 새로고침 |
| 리더보드 조회 시 `쿼리 인덱스가 필요해요` / `failed-precondition` | 보통은 단일 필드 자동 인덱스로 동작하지만, 직접 쿼리를 바꿨다면 오류 메시지의 링크로 색인을 만드세요 (Firestore 콘솔 > 색인 탭) |
| 리더보드 점수가 이상하게 높음 | 점수는 앱(클라이언트)이 보내는 값이라 조작이 가능합니다. 테스트 단계에서는 콘솔에서 기록을 [삭제]하세요. 출시 후에는 Auth 규칙·서버 검증을 검토하세요 |

---

## 🔐 보안 · 출시 전 꼭 바꿔야 할 것

- 지금의 `firestore.rules`는 **테스트용**입니다. 설정값을 아는 사람이면 누구든 우편·쿠폰을 만들 수 있어요. 친구 테스트 단계까지는 괜찮지만 **스토어 출시 전에는 반드시** Auth 기반 규칙으로 교체하세요 (`firestore.rules` 맨 아래 주석 예시 참고).
- `admin/send-reward.html`은 **PC에만** 두세요. APK(`www/`)나 스토어에 포함하지 마세요. (포함되지 않도록 `www/` 밖 `admin/` 폴더에 있습니다.)
- 테스트용 우편·쿠폰·리더보드 기록·닉네임은 출시 전에 정리하세요. 자세한 체크리스트는 `README.md`의 **[🧹 출시 전 테스트 쿠폰 삭제 체크리스트]**를 보세요.
- 리더보드 점수는 앱(클라이언트)이 보내는 값이라 100% 조작 방지는 불가합니다. 친구끼리 가볍게 보는 랭킹 용도로 쓰고, 출시 후 서버 검증이 필요하면 Cloud Functions를 검토하세요.
- Firebase 웹 설정값(apiKey 등)은 공개 정보입니다. 비밀번호처럼 숨기지 않아도 되지만, Firestore 규칙은 꼭 잠그세요.
