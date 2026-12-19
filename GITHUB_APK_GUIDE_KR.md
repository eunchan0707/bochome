# GitHub으로 Android Studio 없이 무료 APK 뽑는 법 (4단계)

Windows 10 PC에 Android Studio를 설치하지 않아도, GitHub 서버가 자동으로 `.apk` 파일을 만들어 줍니다!

## 1. GitHub 저장소 만들기
1. [github.com](https://github.com) 로그인 → 오른쪽 위 **`+` → `New repository`**
2. 아무 이름이나 입력 (예: `box-to-billionaire`) → **`Private`(비공개)** 추천 → **`Create repository`**

## 2. zip 압축 푼 내용 전부 올리기
- 이 폴더 안의 **모든 파일과 폴더**(`.github/workflows/build-apk.yml`, `www/`, `package.json`, `capacitor.config.json` 등)를 저장소에 업로드합니다.
- 웹에서 **`uploading an existing file`**을 누를 때 **`.github` 숨김 폴더**가 빠지지 않도록 주의하세요! (폴더가 안 보이면 탐색기 상단 `보기 → 숨긴 항목` 체크, 또는 `GitHub Desktop` 앱 사용 추천)
- Firebase를 연결할 경우: `www/firebase-config.example.js`를 `www/firebase-config.js`로 복사하고 6개 값을 채운 뒤 같이 올리면 됩니다. (안 넣어도 로컬 모드로 정상 실행!)

## 3. 자동 빌드 확인
1. 업로드(`Commit changes`)가 끝나면 저장소 상단 **`Actions`** 탭 클릭!
2. **`Build Android APK`**가 자동으로 돌아갑니다 (약 3~5분 소요).
   - 만약 안 돌면 왼쪽 `Build Android APK` → 오른쪽 **`Run workflow`** 버튼 클릭!

## 4. 완성 `.apk` 다운로드 & 친구 전달
1. 초록색 체크(✅)가 뜨면 그 실행 항목 클릭
2. 맨 아래 **`Artifacts`** → **`box-to-billionaire-debug-apk`** 클릭해 zip 다운로드
3. 압축 풀면 안에 **`app-debug.apk`**가 나옵니다! 이 파일을 카톡·구글 드라이브로 친구에게 보내면 바로 설치·플레이할 수 있어요!

> **참고**: 정식 구글 플레이스토어 출시 전에는 `README.md`의 테스트 쿠폰(`은찬`·`1조`) 삭제 체크리스트와 `aab` 서명 빌드 안내를 확인하세요.
