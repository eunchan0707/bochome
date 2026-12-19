/* ============================================================================
 *  박스집 탈출: 건물주 키우기 — Firebase 웹 앱 설정 예시 파일
 *  파일: www/firebase-config.example.js
 * ----------------------------------------------------------------------------
 *  사용 방법
 *    1) 이 파일을 같은 폴더(www/)에 `firebase-config.js` 라는 이름으로 복사하세요.
 *       (Windows: 파일 복사 후 이름 바꾸기 / macOS·Linux: cp firebase-config.example.js firebase-config.js)
 *    2) Firebase 콘솔(https://console.firebase.google.com) →
 *       프로젝트 설정(⚙️) → 일반 → 내 앱 → 웹 앱(`</>` 아이콘) →
 *       "SDK 설정 및 구성"에서 아래 6개 값을 복사해 따옴표 안에 붙여넣으세요.
 *    3) 6개 값이 그대로 비어 있거나 firebase-config.js 파일이 없으면,
 *       앱은 아무 오류 없이 "로컬 모드"로 동작합니다.
 *       (인터넷·Firebase 없이도 게임은 100% 그대로 돌아갑니다. 우편·쿠폰은 기존처럼 기기 안에만 저장)
 * ----------------------------------------------------------------------------
 *  ※ 아래 값들은 Firebase "웹 앱 설정값"이라 앱에 들어가면 누구나 볼 수 있는 공개 정보입니다.
 *     (비밀번호가 아닙니다. 실제 보안은 Firestore 규칙 firestore.rules 로 합니다.)
 * ----------------------------------------------------------------------------
 *  (선택) Firebase SDK를 CDN 대신 앱 안에 번들로 넣고 싶다면:
 *    - https://www.gstatic.com/firebasejs/12.9.0/firebase-app-compat.js
 *    - https://www.gstatic.com/firebasejs/12.9.0/firebase-firestore-compat.js
 *    두 파일을 www/vendor/ 폴더에 내려받고 아래 주석을 해제하세요.
 *    → 오프라인에서도 SDK 로딩이 실패하지 않습니다. (Firestore 통신 자체는 인터넷 필요)
 * ========================================================================== */

// window.BB_FIREBASE_SDK_BASE = 'vendor/';   // (선택) 로컬 vendor 폴더에서 SDK 불러오기

window.BB_FIREBASE_CONFIG = {
  apiKey: "",              // 예: "AIzaSyD-xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
  authDomain: "",          // 예: "box-to-billionaire.firebaseapp.com"
  projectId: "",           // 예: "box-to-billionaire"
  storageBucket: "",       // 예: "box-to-billionaire.firebasestorage.app" (또는 .appspot.com)
  messagingSenderId: "",   // 예: "123456789012"
  appId: ""                // 예: "1:123456789012:web:abcdef1234567890abcdef"
};
