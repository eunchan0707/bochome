/*!
 * ============================================================================
 *  박스집 탈출: 건물주 키우기 — Firebase Firestore 연동 브리지 (연동 뼈대)
 *  파일: www/firebase-bridge.js   /   버전 1.0.0
 * ----------------------------------------------------------------------------
 *  · www/firebase-config.js 의 window.BB_FIREBASE_CONFIG 가 비어 있으면
 *    아무 오류 없이 "로컬 모드"로 동작합니다.
 *    (모든 함수가 에러를 던지지 않고 { ok: false, reason: 'local' } 같은 값을 돌려줍니다.)
 *  · 6개 값(apiKey·projectId·appId 등)이 채워져 있으면 Firebase JS SDK(compat, CDN)를
 *    자동으로 불러와 Firestore 연결을 준비하고, 준비가 끝나면 window 로
 *    'bb-cloud-ready' 커스텀 이벤트를 보냅니다. (게임은 이 이벤트를 받아 우편을 동기화)
 *  · 게임(index.html)은 window.BB_CLOUD 의 함수들만 호출합니다.
 *  · 운영자 페이지(admin/send-reward.html)와 같은 데이터 구조를 씁니다.
 *
 *  Firestore 데이터 구조
 *    nicknames/{닉네임키}                  { nickname, key, uid, createdAt }
 *    mails/{닉네임키}/items/{mailId}       { title, msg, amount, ruby, createdAt, claimed, claimedAt }
 *    coupons/{쿠폰코드}                     { code, title, msg, amount, ruby, repeatable, active, expiresAt, usedCount, ... }
 *    coupons/{쿠폰코드}/uses/{닉네임키}      { nickname, key, usedAt }  ← 1회 제한 쿠폰 사용 기록
 *    leaderboard/{닉네임키}                 { nickname, key, totalMoney, tierIdx, rebirth, uid, updatedAt }  ← 실시간 리더보드
 *
 *    · 닉네임키 = 'n_' + encodeURIComponent( 닉네임.trim().normalize('NFC').toLowerCase() )
 *      예) "은찬" → "n_%EC%9D%80%EC%B0%AC",  "BoxKing" → "n_boxking"
 *      → 영문 대소문자만 다른 닉네임("BoxKing" / "boxking")은 같은 닉네임으로 취급합니다.
 *      → 운영자 페이지(admin/send-reward.html)도 똑같은 규칙을 씁니다.
 *
 *  공개 API (window.BB_CLOUD)
 *    autoInit() / init(cfg)                     : 설정 확인 후 Firestore 준비 (여러 번 불러도 안전)
 *    isCloudReady() / getMode() / getStatus()   : 현재 모드 확인 ('cloud' | 'local' | 'none')
 *    claimUniqueNickname(nickname, uid)         : 트랜잭션으로 닉네임 중복 검사 후 유일 등록
 *    fetchRemoteMails(nickname, options)        : mails/{키}/items 의 미수령 우편 조회
 *                                                 (options.markClaimed === true 면 조회 즉시 수령 완료 표시)
 *    markRemoteMailClaimed(nickname, mailId)    : 우편 하나를 '수령 완료(claimed:true)'로 표시
 *    redeemRemoteCoupon(code, nickname)         : coupons/{code} 조회·검증(만료·1회 제한·무제한)
 *    submitLeaderboardScore({ nickname, totalMoney, tierIdx, rebirth, uid? })
 *                                               : leaderboard/{키} 에 내 최신 점수·단계·환생 저장 (없으면 새로 만듦)
 *    fetchLeaderboard(limit = 50)               : leaderboard 를 totalMoney 내림차순 TOP N 으로 조회
 *    normalizeNickname(n) / nickKey(n)          : 닉네임 정규화 / Firestore 문서 키 계산
 * ============================================================================
 */
(function (global) {
  'use strict';

  var SDK_VERSION = '12.9.0';
  var CDN_BASE = 'https://www.gstatic.com/firebasejs/' + SDK_VERSION + '/';
  var APP_NAME = 'bb-cloud'; // Firebase 앱 이름 (다른 Firebase 앱과 충돌 방지)

  var _state = {
    mode: 'none',      // 'none' | 'local' | 'cloud'
    ready: false,      // Firestore 사용 가능 여부
    reason: '',        // 로컬 모드인 이유: 'no-config' | 'sdk-load-failed' 등
    db: null,
    initPromise: null
  };

  // ── 로그 ────────────────────────────────────────────────────────────────
  function log() {
    try {
      var args = Array.prototype.slice.call(arguments);
      args.unshift('[BB_CLOUD]');
      console.info.apply(console, args);
    } catch (e) {}
  }
  function warn() {
    try {
      var args = Array.prototype.slice.call(arguments);
      args.unshift('[BB_CLOUD]');
      console.warn.apply(console, args);
    } catch (e) {}
  }

  // ── 닉네임 정규화 / 문서 키 ──────────────────────────────────────────────
  function normalizeNickname(nickname) {
    var s = String(nickname == null ? '' : nickname).trim();
    try { if (s.normalize) s = s.normalize('NFC'); } catch (e) {}
    return s;
  }
  function nickKey(nickname) {
    var norm = normalizeNickname(nickname).toLowerCase();
    if (!norm) return '';
    try { return 'n_' + encodeURIComponent(norm); } catch (e) { return 'n_' + norm; }
  }

  // ── 설정 확인 ────────────────────────────────────────────────────────────
  function getConfig() {
    var cfg = global.BB_FIREBASE_CONFIG;
    return (cfg && typeof cfg === 'object') ? cfg : null;
  }
  function isConfigFilled(cfg) {
    if (!cfg) return false;
    return !!(String(cfg.apiKey || '').trim()
      && String(cfg.projectId || '').trim()
      && String(cfg.appId || '').trim());
  }
  function isCloudReady() {
    return _state.ready === true && _state.mode === 'cloud' && !!_state.db;
  }
  function getMode() { return _state.mode; }
  function getStatus() {
    return {
      mode: _state.mode,
      ready: _state.ready,
      reason: _state.reason,
      sdkVersion: SDK_VERSION
    };
  }

  // ── Firebase SDK 로더 (compat 빌드) ──────────────────────────────────────
  function sdkBase() {
    var custom = global.BB_FIREBASE_SDK_BASE;
    if (typeof custom === 'string' && custom.trim()) {
      var c = custom.trim();
      return c.charAt(c.length - 1) === '/' ? c : c + '/';
    }
    return CDN_BASE;
  }

  function loadScriptOnce(src) {
    return new Promise(function (resolve, reject) {
      try {
        var existing = document.querySelector('script[data-bb-sdk="' + src + '"]');
        if (existing) {
          if (existing.getAttribute('data-loaded') === '1') { resolve(); return; }
          existing.addEventListener('load', function () { resolve(); });
          existing.addEventListener('error', function () { reject(new Error('SDK load failed: ' + src)); });
          return;
        }
        var s = document.createElement('script');
        s.src = src;
        s.async = false;
        s.setAttribute('data-bb-sdk', src);
        s.onload = function () { s.setAttribute('data-loaded', '1'); resolve(); };
        s.onerror = function () { reject(new Error('SDK load failed: ' + src)); };
        (document.head || document.documentElement).appendChild(s);
      } catch (e) { reject(e); }
    });
  }

  async function ensureSdk() {
    if (global.firebase && typeof global.firebase.initializeApp === 'function'
        && typeof global.firebase.firestore === 'function') {
      return true;
    }
    var base = sdkBase();
    await loadScriptOnce(base + 'firebase-app-compat.js');
    await loadScriptOnce(base + 'firebase-firestore-compat.js');
    return !!(global.firebase && typeof global.firebase.initializeApp === 'function'
      && typeof global.firebase.firestore === 'function');
  }

  function getFirebaseApp() {
    var fb = global.firebase;
    if (!fb || typeof fb.app !== 'function') return null;
    try { return fb.app(APP_NAME); } catch (e) { return null; }
  }

  // ── 초기화 ───────────────────────────────────────────────────────────────
  function init(cfg) {
    if (_state.ready) return Promise.resolve(getStatus());
    if (_state.initPromise && !cfg) return _state.initPromise;

    _state.initPromise = (async function () {
      var conf = cfg || getConfig();
      if (!isConfigFilled(conf)) {
        _state.mode = 'local';
        _state.ready = false;
        _state.reason = 'no-config';
        log('firebase-config.js 설정값이 비어 있어 로컬 모드로 동작합니다. (게임은 그대로 실행)');
        return getStatus();
      }
      try {
        await ensureSdk();
        var fb = global.firebase;
        var app = getFirebaseApp();
        if (!app) app = fb.initializeApp(conf, APP_NAME);
        _state.db = fb.firestore(app);
        _state.mode = 'cloud';
        _state.ready = true;
        _state.reason = '';
        log('Firestore 연결 준비 완료 (projectId: ' + String(conf.projectId || '') + ')');
        try { global.dispatchEvent(new CustomEvent('bb-cloud-ready')); } catch (e) {}
        return getStatus();
      } catch (e) {
        _state.mode = 'local';
        _state.ready = false;
        _state.db = null;
        _state.reason = 'sdk-load-failed';
        _state.initPromise = null; // 나중에 다시 시도할 수 있게
        warn('Firebase SDK를 불러오지 못해 로컬 모드로 동작합니다:', (e && e.message) || e);
        return getStatus();
      }
    })();

    return _state.initPromise;
  }
  function autoInit() { return init(); }

  // ── 공통 에러 문자열 ─────────────────────────────────────────────────────
  function cloudError(e) {
    return String((e && e.code) || '') + ' ' + String((e && e.message) || e || '');
  }
  function fmtNum(n) {
    n = Math.floor(Number(n) || 0);
    var s = String(Math.abs(n));
    var out = '';
    while (s.length > 3) { out = ',' + s.slice(-3) + out; s = s.slice(0, -3); }
    return (n < 0 ? '-' : '') + s + out;
  }
  function notReadyResult(extra) {
    var out = { ok: false, reason: _state.mode === 'none' ? 'not_initialized' : 'local' };
    if (extra) {
      for (var k in extra) {
        if (Object.prototype.hasOwnProperty.call(extra, k)) out[k] = extra[k];
      }
    }
    return out;
  }

  // ── 1) 닉네임 유일 등록 (Firestore 트랜잭션) ─────────────────────────────
  //  · nicknames/{키} 문서가 없으면 새로 만들고 { ok:true, created:true }
  //  · 이미 있고 같은 기기(uid)의 것이면 통과 { ok:true, existing:true }
  //  · 이미 다른 기기(uid)가 쓰고 있으면 { ok:false, reason:'taken' }
  async function claimUniqueNickname(nickname, uid) {
    var clean = normalizeNickname(nickname).slice(0, 12);
    var key = nickKey(clean);
    if (!key) return { ok: false, reason: 'empty' };
    if (!isCloudReady()) return notReadyResult({ key: key });

    var db = _state.db;
    var fb = global.firebase;
    var ref = db.collection('nicknames').doc(key);
    var deviceUid = String(uid == null ? '' : uid).trim();

    try {
      var result = await db.runTransaction(async function (tx) {
        var snap = await tx.get(ref);
        if (snap.exists) {
          var data = snap.data() || {};
          if (deviceUid && data.uid === deviceUid) {
            return { ok: true, created: false, existing: true, key: key, nickname: data.nickname || clean };
          }
          return { ok: false, reason: 'taken', key: key };
        }
        tx.set(ref, {
          nickname: clean,
          key: key,
          uid: deviceUid,
          createdAt: fb.firestore.FieldValue.serverTimestamp()
        });
        return { ok: true, created: true, existing: false, key: key, nickname: clean };
      });
      return result;
    } catch (e) {
      return { ok: false, reason: 'error', error: cloudError(e), key: key };
    }
  }

  // ── 2) 원격 우편함 조회 ──────────────────────────────────────────────────
  //  · mails/{키}/items 컬렉션에서 claimed !== true 인 우편만 돌려줍니다.
  //  · options.markClaimed === true 이면 돌려준 우편들을 곧바로 수령 완료로 표시합니다.
  //    (기본값 false — 게임은 플레이어가 '받기'를 누를 때 markRemoteMailClaimed 를 호출)
  async function fetchRemoteMails(nickname, options) {
    var key = nickKey(nickname);
    if (!key) return { ok: false, reason: 'empty', mails: [] };
    if (!isCloudReady()) return notReadyResult({ mails: [], key: key });

    var db = _state.db;
    try {
      var snap = await db.collection('mails').doc(key).collection('items').limit(100).get();
      var mails = [];
      snap.forEach(function (docSnap) {
        var d = docSnap.data() || {};
        if (d.claimed === true) return;
        var createdMs = 0;
        if (d.createdAt && typeof d.createdAt.toMillis === 'function') createdMs = d.createdAt.toMillis();
        else if (typeof d.createdAt === 'number') createdMs = d.createdAt;
        mails.push({
          id: docSnap.id,
          title: d.title || '📬 운영자 선물',
          msg: d.msg || '',
          ruby: Number(d.ruby) || 0,
          amount: Number(d.amount) || 0,
          createdAtMs: createdMs
        });
      });
      mails.sort(function (a, b) { return b.createdAtMs - a.createdAtMs; });

      if (options && options.markClaimed === true && mails.length > 0) {
        for (var i = 0; i < mails.length; i++) {
          await markRemoteMailClaimed(nickname, mails[i].id);
        }
      }
      return { ok: true, key: key, mails: mails };
    } catch (e) {
      return { ok: false, reason: 'error', error: cloudError(e), mails: [], key: key };
    }
  }

  // ── 3) 우편 수령 완료 표시 ───────────────────────────────────────────────
  async function markRemoteMailClaimed(nickname, mailId) {
    var key = nickKey(nickname);
    var id = String(mailId == null ? '' : mailId).trim();
    if (!key || !id) return { ok: false, reason: 'empty' };
    if (!isCloudReady()) return notReadyResult();

    try {
      var fb = global.firebase;
      await _state.db.collection('mails').doc(key).collection('items').doc(id).update({
        claimed: true,
        claimedAt: fb.firestore.FieldValue.serverTimestamp()
      });
      return { ok: true };
    } catch (e) {
      return { ok: false, reason: 'error', error: cloudError(e) };
    }
  }

  // ── 4) 원격 쿠폰 사용 ────────────────────────────────────────────────────
  //  · coupons/{code} 조회 → active/만료(expiresAt) 검사
  //  · repeatable !== true 이면 coupons/{code}/uses/{닉네임키} 로 1회 제한
  //  · 성공 시 { ok:true, title, msg, ruby, amount, label } 을 돌려주고,
  //    게임이 그 보상을 우편함(localStorage)에 넣어 줍니다.
  async function redeemRemoteCoupon(code, nickname) {
    var cleanCode = String(code == null ? '' : code).trim();
    var key = nickKey(nickname);
    if (!cleanCode) return { ok: false, reason: 'empty' };
    if (cleanCode.indexOf('/') >= 0) return { ok: false, reason: 'not_found' };
    if (!key) return { ok: false, reason: 'no_nickname' };
    if (!isCloudReady()) return notReadyResult();

    var db = _state.db;
    var fb = global.firebase;
    var couponRef = db.collection('coupons').doc(cleanCode);
    var useRef = couponRef.collection('uses').doc(key);

    try {
      var result = await db.runTransaction(async function (tx) {
        var cSnap = await tx.get(couponRef);
        if (!cSnap.exists) return { ok: false, reason: 'not_found' };
        var c = cSnap.data() || {};
        if (c.active === false) return { ok: false, reason: 'not_found' };

        var now = Date.now();
        var expMs = 0;
        if (c.expiresAt && typeof c.expiresAt.toMillis === 'function') expMs = c.expiresAt.toMillis();
        else if (typeof c.expiresAt === 'number') expMs = c.expiresAt;
        else if (typeof c.expiresAt === 'string' && c.expiresAt) {
          var parsed = Date.parse(c.expiresAt);
          if (!isNaN(parsed)) expMs = parsed;
        }
        if (expMs > 0 && expMs < now) return { ok: false, reason: 'expired' };

        var repeatable = c.repeatable === true;
        if (!repeatable) {
          var uSnap = await tx.get(useRef);
          if (uSnap.exists) return { ok: false, reason: 'used' };
          tx.set(useRef, {
            nickname: normalizeNickname(nickname),
            key: key,
            usedAt: fb.firestore.FieldValue.serverTimestamp()
          });
        }

        // (선택) 사용 횟수 기록 — 운영자 페이지에서 확인용
        tx.set(couponRef, {
          usedCount: (Number(c.usedCount) || 0) + 1,
          lastUsedAt: fb.firestore.FieldValue.serverTimestamp()
        }, { merge: true });

        var ruby = Number(c.ruby) || 0;
        var amount = Number(c.amount) || 0;
        var label = '';
        if (ruby > 0) label += '💎 ' + fmtNum(ruby) + ' 루비';
        if (amount > 0) label += (label ? ' + ' : '') + fmtNum(amount) + '원';
        if (!label) label = '보상';

        return {
          ok: true,
          code: cleanCode,
          title: c.title || ('🎟️ 쿠폰 보상 (' + cleanCode + ')'),
          msg: c.msg || '쿠폰 보상이 도착했어요!',
          ruby: ruby,
          amount: amount,
          repeatable: repeatable,
          label: label
        };
      });
      return result;
    } catch (e) {
      return { ok: false, reason: 'error', error: cloudError(e) };
    }
  }

  // ── 5) 실시간 리더보드: 내 점수 저장 ──────────────────────────
  //  leaderboard/{닉네임키} 문서에 최신 자산(totalMoney)·단계(tierIdx)·환생(rebirth)을 저장합니다.
  //  · 문서가 없으면 새로 만들고, 있으면 최신 값으로 덮어씁니다(merge).
  //  · uid 는 (선택) 기기 ID — 규칙에서 "같은 기기만 자기 기록 갱신"을 확인할 때 씁니다.
  //  · Firebase 미설정(로컬 모드)이면 아무 일도 하지 않고 { ok:false, reason:'local' } 반환.
  async function submitLeaderboardScore(score) {
    score = score || {};
    var clean = normalizeNickname(score.nickname).slice(0, 12);
    var key = nickKey(clean);
    if (!key) return { ok: false, reason: 'empty' };
    if (!isCloudReady()) return notReadyResult({ key: key });

    var totalMoney = Number(score.totalMoney);
    if (!isFinite(totalMoney) || totalMoney < 0) totalMoney = 0;
    totalMoney = Math.floor(totalMoney);
    var tierIdx = Math.floor(Number(score.tierIdx) || 0);
    if (tierIdx < 0) tierIdx = 0;
    var rebirth = Math.floor(Number(score.rebirth) || 0);
    if (rebirth < 0) rebirth = 0;
    var bestTierIdx = Math.floor(Number(score.bestTierIdx));
    if (!isFinite(bestTierIdx) || bestTierIdx < tierIdx) bestTierIdx = tierIdx;
    var uid = String(score.uid == null ? '' : score.uid).trim();

    try {
      var fb = global.firebase;
      await _state.db.collection('leaderboard').doc(key).set({
        nickname: clean,
        key: key,
        totalMoney: totalMoney,
        tierIdx: tierIdx,
        bestTierIdx: bestTierIdx,
        rebirth: rebirth,
        uid: uid,
        updatedAt: fb.firestore.FieldValue.serverTimestamp()
      }, { merge: true });
      return { ok: true, key: key, nickname: clean, totalMoney: totalMoney, tierIdx: tierIdx, bestTierIdx: bestTierIdx, rebirth: rebirth };
    } catch (e) {
      return { ok: false, reason: 'error', error: cloudError(e), key: key };
    }
  }

  // ── 6-1) 닉네임 변경 시 예전 랭킹·예약 문서 안전 삭제 ─────────────────
  async function deleteOldNicknameRecords(oldNickname, uid) {
    var oldKey = nickKey(oldNickname);
    if (!oldKey || !isCloudReady()) return { ok: false, reason: 'skip' };
    var deviceUid = String(uid == null ? '' : uid).trim();
    var db = _state.db;
    try {
      var nickRef = db.collection('nicknames').doc(oldKey);
      var nickSnap = await nickRef.get();
      if (nickSnap.exists) {
        var nd = nickSnap.data() || {};
        if (!nd.uid || !deviceUid || nd.uid === deviceUid) {
          await nickRef.delete();
        }
      }
      var lbRef = db.collection('leaderboard').doc(oldKey);
      var lbSnap = await lbRef.get();
      if (lbSnap.exists) {
        var ld = lbSnap.data() || {};
        if (!ld.uid || !deviceUid || ld.uid === deviceUid) {
          await lbRef.delete();
        }
      }
      return { ok: true, oldKey: oldKey };
    } catch (e) {
      return { ok: false, reason: 'error', error: cloudError(e) };
    }
  }

  // ── 6) 실시간 리더보드: TOP N 조회 ─────────────────────────────
  //  totalMoney 내림차순(단일 필드 자동 인덱스)으로 최대 limit명을 돌려줍니다.
  //  반환: { ok:true, entries:[{ rank, key, nickname, totalMoney, tierIdx, rebirth, updatedAtMs }] }
  async function fetchLeaderboard(limit) {
    var n = 50;
    if (typeof limit === 'number' && isFinite(limit)) n = Math.max(1, Math.min(100, Math.floor(limit)));
    if (!isCloudReady()) return notReadyResult({ entries: [] });

    try {
      var snap = await _state.db.collection('leaderboard').orderBy('totalMoney', 'desc').limit(Math.max(200, n)).get();
      var entries = [];
      snap.forEach(function (docSnap) {
        var d = docSnap.data() || {};
        var updatedMs = 0;
        if (d.updatedAt && typeof d.updatedAt.toMillis === 'function') updatedMs = d.updatedAt.toMillis();
        else if (typeof d.updatedAt === 'number') updatedMs = d.updatedAt;
        entries.push({
          rank: 0,
          key: docSnap.id,
          nickname: d.nickname || '',
          totalMoney: Number(d.totalMoney) || 0,
          tierIdx: Number(d.tierIdx) || 0,
          bestTierIdx: Math.max(Number(d.tierIdx) || 0, Number(d.bestTierIdx) || 0),
          rebirth: Number(d.rebirth) || 0,
          updatedAtMs: updatedMs
        });
      });
      function regionIdxOf(ti) {
        var idx = Number(ti) || 0;
        if (idx <= 10) return 0;
        if (idx >= 65) return 10;
        return 1 + Math.floor((idx - 11) / 6);
      }
      entries.sort(function (a, b) {
        var rDiff = regionIdxOf(b.bestTierIdx) - regionIdxOf(a.bestTierIdx);
        if (rDiff !== 0) return rDiff;
        return b.totalMoney - a.totalMoney;
      });
      entries = entries.slice(0, n);
      entries.forEach(function (item, idx) { item.rank = idx + 1; });
      return { ok: true, entries: entries };
    } catch (e) {
      return { ok: false, reason: 'error', error: cloudError(e), entries: [] };
    }
  }

  // ── 전역 노출 ──────────────────────────────────────────────────────
  global.BB_CLOUD = {
    version: '1.0.0',
    sdkVersion: SDK_VERSION,
    autoInit: autoInit,
    init: init,
    getMode: getMode,
    getStatus: getStatus,
    isCloudReady: isCloudReady,
    normalizeNickname: normalizeNickname,
    nickKey: nickKey,
    claimUniqueNickname: claimUniqueNickname,
    fetchRemoteMails: fetchRemoteMails,
    markRemoteMailClaimed: markRemoteMailClaimed,
    redeemRemoteCoupon: redeemRemoteCoupon,
    submitLeaderboardScore: submitLeaderboardScore,
    deleteOldNicknameRecords: deleteOldNicknameRecords,
    fetchLeaderboard: fetchLeaderboard
  };

  log('firebase-bridge.js 로드 완료 (autoInit 대기)');
})(window);
