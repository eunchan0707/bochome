/* =====================================================================
   🌍 Globe3D — 3D 회전 지구본 이동 연출 엔진 (박스집 탈출: 건물주 키우기)
   - 외부 라이브러리/CDN 없음. 에셋은 페이지와 같은 폴더에서 로드:
       globe-map.jpg (4096×2048 등장방형 지구 텍스처)
       coast-data.b64 (클로즈업 타일용 1:50m 해안선·국경선 벡터)
       plane-sprite.webp (비행기 스프라이트, 256×184, 코가 +x)
     (스크립트 태그의 data-v 값으로 ?v= 캐시 쿼리를 붙인다)
   - 지구본 구간 6.0초:
       출발 도시 클로즈업(0.55s) → 줌아웃(1.95s) → 회전 + 비행기 대권 이동(4.25s)
       → 도착 도시 줌인(오버슈트 후 6.00s 정착)
     이후 0.3초 페이드 → 비행기 컷(trip-jet) → 빈 광장 컷은 게임(index.html)이 담당.
   - 개요 배율 OV_FRAC = 0.71 (원체 지름 = 화면 폭의 71%, 390px 기준 276.9px)
     클로즈업 배율 기준 sOvRef(이전 개요 63%)는 그대로 → 15.2×·11.4× 등 배율 불변.
   - 두 가지 래스터 경로:
     (1) 전체 지구본 캔버스(720 논리 좌표, CSS scale로 줌)   ← 개요·회전 구간
     (2) 클로즈업 타일(줌 구간만 화면 해상도로 고해상 재래스터) ← 줌인 구간
   - 벡터 오버레이(핀 라벨·항로·비행기)는 화면 CSS 좌표계의 별도 캔버스에 매 프레임.
   - 공개 API: window.Globe3D = { start, stop, prepare, preload, state, has, DUR, OV_FRAC, ROUTES, REGIONS }
   ===================================================================== */
(() => {
  'use strict';

  const SCRIPT = document.currentScript;
  const ASSET_VER = (SCRIPT && SCRIPT.dataset && SCRIPT.dataset.v) ? ('?v=' + encodeURIComponent(SCRIPT.dataset.v)) : '';
  const ASSET_BASE = (SCRIPT && SCRIPT.src) ? String(SCRIPT.src).replace(/[^/]*$/, '') : '';
  const assetUrl = (name) => ASSET_BASE + name + ASSET_VER;

  // ---------- 권역 정의 (대표 도시 좌표 · 클로즈업 크기용 span) ----------
  const REGIONS = {
    kr:  { flag: '🇰🇷', name: '한국',     city: '인천',     lat: 37.5,  lon: 126.7,  span: 9.9 },
    jp:  { flag: '🇯🇵', name: '일본',     city: '도쿄',     lat: 35.7,  lon: 139.7,  span: 14.5 },
    cn:  { flag: '🇨🇳', name: '중국',     city: '베이징',   lat: 39.9,  lon: 116.4,  span: 30 },
    sea: { flag: '🌴', name: '동남아',     city: '방콕',     lat: 13.8,  lon: 100.5,  span: 20 },
    ru:  { flag: '🇷🇺', name: '러시아',   city: '모스크바', lat: 55.8,  lon: 37.6,   span: 32 },
    me:  { flag: '🌍', name: '중동',       city: '두바이',   lat: 25.2,  lon: 55.3,   span: 26 },
    au:  { flag: '🇦🇺', name: '오세아니아', city: '시드니',   lat: -33.9, lon: 151.2,  span: 32 },
    eu:  { flag: '🇪🇺', name: '유럽',       city: '파리',     lat: 48.9,  lon: 2.4,    span: 32 },
    us:  { flag: '🇺🇸', name: '미국',       city: '뉴욕',     lat: 40.7,  lon: -74.0,  span: 24 },
    la:  { flag: '🌎', name: '중남미',     city: '상파울루', lat: -23.5, lon: -46.6,  span: 34 }
  };
  const ROUTES = [
    ['kr', 'jp'], ['jp', 'cn'], ['cn', 'sea'], ['sea', 'ru'], ['ru', 'me'],
    ['me', 'au'], ['au', 'eu'], ['eu', 'us'], ['us', 'la']
  ];

  // ---------- 상수 ----------
  const WORLD = 720, WR = 340;                  // 논리 좌표계(720) · 지구 반지름 340
  const D2R = Math.PI / 180;
  const clamp = (v, a, b) => v < a ? a : (v > b ? b : v);
  const lerp = (a, b, t) => a + (b - a) * t;
  const easeOutCubic = t => 1 - Math.pow(1 - t, 3);
  const easeInOutCubic = t => t < .5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2;
  const smooth01 = t => { t = clamp(t, 0, 1); return t * t * (3 - 2 * t); };

  // 지구본 구간 타임라인 (초)
  const DUR = 6.0;
  const TL = {
    depHold: 0.55,    // 출발 도시 클로즈업 유지(등장 페이드 포함)
    zOutEnd: 1.95,    // 줌아웃 완료 (15.2× → 1.0×)
    rotStart: 1.75,   // 회전·비행기 출발 시작 (줌아웃과 0.20초 겹침)
    rotEnd: 4.25,     // 회전 종료·도착 도시 접근 완료 (호 완성)
    zInStart: 4.05,   // 도착 줌인 시작 (회전과 0.20초 겹침)
    zInEnd: 6.00      // 도착 줌인 정착(오버슈트 후 6.00초에 정지)
  };
  const REDUCE_DUR = 0.85;  // prefers-reduced-motion: 도착 정착 프레임 정지 시간
  const Z_SW = 2.8;         // 전체 지구본 ↔ 클로즈업 타일 전환 배율
  const Z_ARR_OS = 0.045;   // 도착 줌인 오버슈트(로그 배율 기준)
  const HOLD_DRIFT = 1.03;  // 출발 클로즈업 미세 푸시인(1.03 → 1.0)

  // 개요 배율: 원체 지름 / 화면 폭 = 71% (390px 기준 276.9px)
  const OV_FRAC = 0.71;
  const OV_FRAC_REF = 0.63;   // 클로즈업 배율 계산 기준은 기존 개요(63%) 그대로 → 15.2×·11.4× 등 배율 불변

  // ---------- 해상도 사다리 ----------
  const TIERS = [560, 720, 900, 1080, 1200];
  const TIER_NAMES = ['low', 'mid', 'hi', 'hd', 'max'];

  // ---------- DOM ----------
  const $ = id => document.getElementById(id);
  const $stage = $('g3dStage'), $world = $('g3dWorld'), $globe = $('g3dGlobe'), $vec = $('g3dVec');
  const $tileA = $('g3dTileA'), $tileB = $('g3dTileB');
  const $lblDep = $('g3dLblDep'), $lblArr = $('g3dLblArr');
  const $capSub = $('jrCaptionSub');
  const HAS_DOM = !!($stage && $world && $globe && $vec && $tileA && $tileB);
  const gctx = HAS_DOM ? $globe.getContext('2d', { alpha: true }) : null;
  const vctx = HAS_DOM ? $vec.getContext('2d') : null;

  // ---------- 뷰포트 ----------
  let vw = 390, vh = 844, ax = 195, ay = 392, sOv = 0.407, sOvRef = 0.361;
  function resize() {
    let w = 0, h = 0;
    if ($stage) { try { const r = $stage.getBoundingClientRect(); w = r.width; h = r.height; } catch (e) {} }
    vw = Math.max(Math.round(w) || window.innerWidth || 390, 1);
    vh = Math.max(Math.round(h) || window.innerHeight || 844, 1);
    ax = vw * 0.5; ay = vh * 0.465;
    // 개요 배율: 원체 지름 = 화면 폭의 71%(OV_FRAC) (세로가 짧은 화면은 높이의 56%로 제한)
    sOv = clamp(Math.min(vw * OV_FRAC, vh * 0.56) / (2 * WR), 0.16, 0.90);
    // 클로즈업 배율 기준(이전 63% 개요) — 출발/도착 배율 불변
    sOvRef = clamp(Math.min(vw * OV_FRAC_REF, vh * 0.56) / (2 * WR), 0.16, 0.90);
    resizeVec();
    if (cur) computeRouteDerived();
  }
  window.addEventListener('resize', () => {
    if (!active && !prepping) return;
    resize();
    if (active && clockOn && texReady) renderFor(reduceMode ? DUR : Math.min(DUR, curT));
  });

  // ---------- 텍스처 · 에셋 ----------
  const TW = 4096, TH = 2048;
  let tex = null, texReady = false, texPromise = null;
  let planeSprite = null, spritePromise = null;
  let COAST_B64 = '', coastData = null, coastPromise = null, coastFailed = false;

  function loadTexture() {
    if (texReady) return Promise.resolve(true);
    if (texPromise) return texPromise;
    texPromise = new Promise((res, rej) => {
      const im = new Image();
      im.decoding = 'async';
      im.onload = () => {
        try {
          const oc = document.createElement('canvas');
          oc.width = TW; oc.height = TH;
          const octx = oc.getContext('2d', { willReadFrequently: true });
          octx.drawImage(im, 0, 0, TW, TH);
          const imgData = octx.getImageData(0, 0, TW, TH);
          tex = imgData.data;
          oc.width = 0; oc.height = 0;
          texReady = true;
          res(true);
        } catch (e) {
          texPromise = null;
          rej(e || new Error('globe texture decode failed'));
        }
      };
      im.onerror = () => { texPromise = null; rej(new Error('globe-map.jpg load failed')); };
      im.src = assetUrl('globe-map.jpg');
    });
    return texPromise;
  }
  function loadSprite() {
    if (planeSprite) return Promise.resolve(true);
    if (spritePromise) return spritePromise;
    spritePromise = new Promise(res => {
      const im = new Image();
      im.onload = () => { planeSprite = im; res(true); };
      im.onerror = () => { spritePromise = null; res(false); };
      im.src = assetUrl('plane-sprite.webp');
    });
    return spritePromise;
  }
  function loadCoast() {
    if (coastData) return Promise.resolve(true);
    if (coastFailed) return Promise.resolve(false);
    if (coastPromise) return coastPromise;
    if (typeof fetch !== 'function') { coastFailed = true; return Promise.resolve(false); }
    coastPromise = fetch(assetUrl('coast-data.b64'), { cache: 'force-cache' })
      .then(r => { if (!r.ok) throw new Error('coast HTTP ' + r.status); return r.text(); })
      .then(txt => {
        COAST_B64 = String(txt || '').replace(/\s+/g, '');
        coastData = null;
        return !!getCoastData();
      })
      .catch(() => { coastFailed = true; coastPromise = null; return false; });
    return coastPromise;
  }
  function preload() {
    loadTexture().catch(() => {});
    loadSprite();
    loadCoast();
  }

  // ---------- 전체 지구본 캔버스: 픽셀 격자 (위도 φ·해상도 CS마다 1회 계산) ----------
  const LX = -0.44, LY = 0.50, LZ = 0.745;
  const LLEN = Math.hypot(LX, LY, LZ);
  const lx = LX / LLEN, ly = LY / LLEN, lz = LZ / LLEN;
  const PSHADE = new Float32Array(1025);
  for (let i = 0; i <= 1024; i++) PSHADE[i] = (0.34 + 0.88 * Math.pow(i / 1024, 0.82)) * 1.0;

  let CS = 720, R = 340, CX = 360, CY = 360;
  let out = null, out32 = null;
  let tierIdx = 1;
  const gridCache = new Map();   // `${phi}|${cs}` → grid (LRU 3)

  function buildGrid(phiDeg, cs) {
    const r = cs * WR / WORLD, cx = cs / 2, cy = cs / 2;
    const phi = phiDeg * D2R, cp = Math.cos(phi), sp = Math.sin(phi);
    const cap = Math.ceil(Math.PI * r * r) + 8;
    const off = new Int32Array(cap), uB = new Float32Array(cap), vB = new Float32Array(cap);
    const shade = new Uint8Array(cap), rim = new Uint8Array(cap);
    let n = 0;
    const y0 = Math.floor(cy - r), y1 = Math.ceil(cy + r), x0 = Math.floor(cx - r), x1 = Math.ceil(cx + r);
    for (let y = y0; y <= y1; y++) {
      const dy = -((y + 0.5) - cy) / r;
      for (let x = x0; x <= x1; x++) {
        const dx = ((x + 0.5) - cx) / r;
        const r2 = dx * dx + dy * dy;
        if (r2 >= 1) continue;
        const nz = Math.sqrt(1 - r2);
        const ayn = dy * cp + nz * sp;
        const azn = -dy * sp + nz * cp;
        const lat = Math.asin(ayn < -1 ? -1 : ayn > 1 ? 1 : ayn);
        const lonB = Math.atan2(dx, azn);
        const u = (lonB + Math.PI) * (TW / (2 * Math.PI));
        let v = (0.5 - lat / Math.PI) * TH; if (v < 0.001) v = 0.001; else if (v > TH - 1.001) v = TH - 1.001;
        const df = dx * lx + dy * ly + nz * lz;
        let sh = 0.34;
        if (df > 0) sh = PSHADE[Math.min(1024, (df * 1024) | 0)] * (0.74 + 0.26 * Math.sqrt(nz));
        else sh = 0.34 * (0.74 + 0.26 * Math.sqrt(nz));
        const rm = Math.pow(1 - nz, 3.0) * 0.72;
        off[n] = (y * cs + x) * 4;
        uB[n] = u; vB[n] = v;
        shade[n] = sh * 200 > 255 ? 255 : (sh * 200) | 0;
        rim[n] = rm * 255 > 255 ? 255 : (rm * 255) | 0;
        n++;
      }
    }
    return { phi: phiDeg, cs, n, off, uB, vB, shade, rim };
  }
  function getGrid(phiDeg, cs) {
    const key = phiDeg.toFixed(2) + '|' + cs;
    let g = gridCache.get(key);
    if (g) { gridCache.delete(key); gridCache.set(key, g); return g; }
    g = buildGrid(phiDeg, cs);
    gridCache.set(key, g);
    while (gridCache.size > 3) { gridCache.delete(gridCache.keys().next().value); }
    return g;
  }

  const LE = new Uint8Array(new Uint32Array([1]).buffer)[0] === 1;
  function renderGlobe(yawDeg, g) {
    const N = g.n, uB = g.uB, vB = g.vB, shA = g.shade, rmA = g.rim, offA = g.off;
    const t = tex, TWm1 = TW - 1, THm1 = TH - 1;
    let yawPx = ((yawDeg * D2R) / (2 * Math.PI)) * TW;
    yawPx = yawPx % TW;
    const outD = out.data, o32 = out32;
    for (let i = 0; i < N; i++) {
      let u = uB[i] + yawPx;
      if (u >= TW) u -= TW; else if (u < 0) u += TW;
      let u0 = u | 0; if (u0 > TW - 1) u0 = TW - 1;
      const u1 = u0 + 1 >= TW ? 0 : u0 + 1;
      const fu = u - u0;
      const v = vB[i];
      let v0 = v | 0; if (v0 > THm1 - 1) v0 = THm1 - 1;
      const fv = v - v0;
      const a00 = (v0 * TW + u0) * 4, a01 = (v0 * TW + u1) * 4;
      const a10 = a00 + TW * 4, a11 = a01 + TW * 4;
      const w00 = (1 - fu) * (1 - fv), w01 = fu * (1 - fv), w10 = (1 - fu) * fv, w11 = fu * fv;
      let r = t[a00] * w00 + t[a01] * w01 + t[a10] * w10 + t[a11] * w11;
      let gg = t[a00 + 1] * w00 + t[a01 + 1] * w01 + t[a10 + 1] * w10 + t[a11 + 1] * w11;
      let b = t[a00 + 2] * w00 + t[a01 + 2] * w01 + t[a10 + 2] * w10 + t[a11 + 2] * w11;
      const s = shA[i] * 0.005;
      r *= s; gg *= s; b *= s;
      const rm = rmA[i] * 0.0039215686;
      if (rm > 0.004) { r += (132 - r) * rm; gg += (204 - gg) * rm; b += (255 - b) * rm; }
      r = r > 255 ? 255 : r; gg = gg > 255 ? 255 : gg; b = b > 255 ? 255 : b;
      const o = offA[i] >> 2;
      if (LE) o32[o] = 0xFF000000 | ((b | 0) << 16) | ((gg | 0) << 8) | (r | 0);
      else { const q = o << 2; outD[q] = r; outD[q + 1] = gg; outD[q + 2] = b; outD[q + 3] = 255; }
    }
    gctx.putImageData(out, 0, 0);
  }
  function setTier(idx) {
    idx = clamp(idx, 0, TIERS.length - 1);
    if (idx === tierIdx && out && out.width === TIERS[idx]) return;
    tierIdx = idx; CS = TIERS[idx]; R = CS * WR / WORLD; CX = CS / 2; CY = CS / 2;
    $globe.width = CS; $globe.height = CS;
    out = new ImageData(CS, CS);
    out32 = new Uint32Array(out.data.buffer);
  }

  // ---------- 벡터 오버레이(화면 CSS 좌표계) 캔버스 ----------
  let VQ = 1, vecW = 390, vecH = 844;
  function resizeVec() {
    if (!HAS_DOM) return;
    const dpr = window.devicePixelRatio || 1;
    VQ = clamp(dpr, 1, 2);
    vecW = Math.round(vw * VQ); vecH = Math.round(vh * VQ);
    $vec.width = vecW; $vec.height = vecH;
    vctx.setTransform(VQ, 0, 0, VQ, 0, 0);
  }

  // ---------- 경로(대권) · 도시 ----------
  function toVec(lat, lon) {
    const p = lat * D2R, l = lon * D2R;
    return [Math.cos(p) * Math.sin(l), Math.sin(p), Math.cos(p) * Math.cos(l)];
  }
  function slerp(a, b, t) {
    const d = clamp(a[0] * b[0] + a[1] * b[1] + a[2] * b[2], -1, 1);
    const om = Math.acos(d);
    if (om < 1e-5) return a.slice();
    const so = Math.sin(om);
    const k1 = Math.sin((1 - t) * om) / so, k2 = Math.sin(t * om) / so;
    return [a[0] * k1 + b[0] * k2, a[1] * k1 + b[1] * k2, a[2] * k1 + b[2] * k2];
  }

  let cur = null;
  function setRoute(fromId, toId, labels) {
    const A = REGIONS[fromId], B = REGIONS[toId];
    if (!A || !B) return false;
    let dLon = B.lon - A.lon;
    dLon = ((dLon + 540) % 360) - 180;
    const va = toVec(A.lat, A.lon), vb = toVec(B.lat, B.lon);
    const M = 96;
    const pts = [];
    for (let i = 0; i <= M; i++) {
      const t = i / M;
      const v = slerp(va, vb, t);
      const rad = 1 + 0.055 * Math.sin(Math.PI * t);
      pts.push([v[0] * rad, v[1] * rad, v[2] * rad]);
    }
    // 대권의 위도 범위로 카메라 중심 위도 φ 결정 (양 끝·중간 모두 화면 안에)
    let minLat = 90, maxLat = -90;
    for (let i = 0; i <= M; i++) {
      const v = slerp(va, vb, i / M);
      const la = Math.asin(clamp(v[1], -1, 1)) / D2R;
      if (la < minLat) minLat = la; if (la > maxLat) maxLat = la;
    }
    const phi = clamp((minLat + maxLat) / 2, -42, 50);
    // 대권 경도(연속, 시작=A.lon·끝=B.lon) — 카메라 yaw가 비행기를 따라간다
    const lonP = new Float32Array(M + 1);
    lonP[0] = A.lon;
    for (let i = 1; i <= M; i++) {
      const v = slerp(va, vb, i / M);
      const l = Math.atan2(v[0], v[2]) / D2R;
      let d = l - lonP[i - 1];
      d = ((d + 540) % 360) - 180;
      lonP[i] = lonP[i - 1] + d;
    }
    const fromLab = (labels && labels.fromLabel) ? labels.fromLabel : `${A.flag} ${A.name}`;
    const toLab = (labels && labels.toLabel) ? labels.toLabel : `${B.flag} ${B.name}`;
    cur = {
      fromId, toId, A, B, dLon, phi, pts, M, va, vb, lonP,
      tileJobs: [], tileSpecs: { dep: [], arr: [] }, tileOrder: [],
      labels: { dep: `${fromLab} · ${A.city}`, arr: `${toLab} · ${B.city}` }
    };
    computeRouteDerived();
    buildTilesForRoute();
    cur.tileOrder = [...cur.tileSpecs.dep, ...cur.tileSpecs.arr];
    return true;
  }

  function computeRouteDerived() {
    cur.zDep = zoomFor(cur.A);
    cur.zArr = zoomFor(cur.B);
    cur.depVec = projectVec(cur.va, cur.A.lon);
    cur.arrVec = projectVec(cur.vb, cur.B.lon);
    if ($lblDep) $lblDep.textContent = cur.labels.dep;
    if ($lblArr) $lblArr.textContent = cur.labels.arr;
  }

  // 권역별 클로즈업 배율: 권역 크기(span 도)가 화면 높이의 약 42%를 차지하도록
  function zoomFor(Rg) {
    // 기준 배율은 이전 개요(63%) sOvRef — 개요 배율만 바꿔도 클로즈업 배율(15.2×·11.4×…)은 그대로
    const z = (0.42 * vh) / (Rg.span * D2R * WR * sOvRef);
    return clamp(z, 4.5, 15.2);
  }

  // 지구 좌표계 벡터 v → 월드 논리 좌표 [wx, wy, z] (yawDeg = 카메라 중심 경도, φ=cur.phi)
  function projectVec(v, yawDeg) {
    const phi = cur.phi * D2R, yaw = yawDeg * D2R;
    const cy = Math.cos(yaw), sy = Math.sin(yaw), cp = Math.cos(phi), sp = Math.sin(phi);
    const x1 = v[0] * cy - v[2] * sy;
    const y1 = v[1];
    const z1 = v[0] * sy + v[2] * cy;
    const x2 = x1;
    const y2 = y1 * cp - z1 * sp;
    const z2 = y1 * sp + z1 * cp;
    return [WORLD / 2 + WR * x2, WORLD / 2 - WR * y2, z2];
  }
  function arcLonAt(p) {
    const f = clamp(p, 0, 1) * cur.M, i0 = Math.min(cur.M - 1, Math.floor(f)), fr = f - i0;
    return cur.lonP[i0] + (cur.lonP[i0 + 1] - cur.lonP[i0]) * fr;
  }
  function arcPointAt(p) {
    const f = clamp(p, 0, 1) * cur.M, i0 = Math.min(cur.M - 1, Math.floor(f)), fr = f - i0;
    const a = cur.pts[i0], b = cur.pts[i0 + 1];
    return [a[0] + (b[0] - a[0]) * fr, a[1] + (b[1] - a[1]) * fr, a[2] + (b[2] - a[2]) * fr];
  }

  // ---------- 상태 계산 ----------
  function zoomK(zoom) { return smooth01((zoom - 1) / (Z_SW - 1)); }
  function bumpU(u) { const x = Math.max(0, u); return Math.pow(x, 6.1) * (1 - x) / 0.0557; }
  function arriveEase(u) { return easeInOutCubic(u) + Z_ARR_OS * bumpU(u); }

  function stateAt(t) {
    t = clamp(t, 0, DUR);
    const rotP = clamp((t - TL.rotStart) / (TL.rotEnd - TL.rotStart), 0, 1);
    const arcP = easeInOutCubic(rotP);
    const yaw = arcLonAt(arcP);
    let zoom, phase;
    if (t < TL.depHold) {
      phase = 'depart';
      zoom = cur.zDep * lerp(HOLD_DRIFT, 1.0, easeOutCubic(t / TL.depHold));
    } else if (t < TL.zOutEnd) {
      phase = 'pullout';
      const u = clamp((t - TL.depHold) / (TL.zOutEnd - TL.depHold), 0, 1);
      const q = 1 - Math.pow(1 - u, 2);              // easeOutQuad (로그 배율)
      zoom = Math.pow(cur.zDep, 1 - q);
    } else if (t < TL.zInStart) {
      phase = 'rotate';
      zoom = 1;
    } else {
      phase = 'arrive';
      const u = clamp((t - TL.zInStart) / (DUR - TL.zInStart), 0, 1);
      zoom = Math.pow(cur.zArr, arriveEase(u));
    }
    const s = sOv * zoom;
    const k = zoomK(zoom);
    const tv = (t < TL.zInStart) ? cur.depVec : cur.arrVec;
    const panX = -s * (tv[0] - WORLD / 2) * k;
    const panY = -s * (tv[1] - WORLD / 2) * k;
    return { t, yaw, rotP, arcP, zoom, s, pan: [panX, panY], phase, k };
  }

  // ---------- 클로즈업 타일 (줌 구간 고해상 재래스터) ----------
  // 타일은 "zoom=lo일 때의 화면 전체"를 덮고, 해상도는 zoom=hi에서 1:1이 되도록 만든다.
  // → lo..hi 구간에서 CSS로 확대해도 업스케일이 없다(항상 ≤1:1).
  let tileQ = 1;
  function tileQuality() {
    const dpr = window.devicePixelRatio || 1;
    return dpr <= 1.01 ? 1 : clamp(dpr, 1, 1.25);
  }
  function tileRangesFor(zHi) {
    if (zHi <= 7.2) return [{ lo: Z_SW, hi: zHi }];
    return [{ lo: Z_SW, hi: 7.2 }, { lo: 7.2, hi: zHi }];
  }
  function makeTileSpec(end, range, zEnd) {
    const target = (end === 'dep') ? cur.depVec : cur.arrVec;
    const yawDeg = end === 'dep' ? cur.A.lon : cur.B.lon;
    return { end, lo: range.lo, hi: range.hi, yawDeg, phiDeg: cur.phi, target: [target[0], target[1]], zEnd };
  }
  function buildTilesForRoute() {
    cur.tileJobs.forEach(j => { j.cancelled = true; });
    cur.tileJobs = [];
    cur.tileSpecs = { dep: [], arr: [] };
    tileQ = tileQuality();
    ['dep', 'arr'].forEach(end => {
      const zEnd = end === 'dep' ? cur.zDep : cur.zArr;
      // 출발: 홀드 미세 푸시인(×1.03)까지, 도착: 오버슈트(zArr^1.06)까지 덮는다
      const zHi = end === 'dep' ? zEnd * HOLD_DRIFT : Math.pow(zEnd, 1.06);
      tileRangesFor(zHi).forEach(range => {
        const spec = makeTileSpec(end, range, zEnd);
        cur.tileSpecs[end].push(spec);
      });
    });
  }

  // 타일 생성 작업(청크 단위 실행; 백그라운드 펌프 또는 동기 완료)
  const S_TILE = 3;
  function createTileJob(spec) {
    const ratio = spec.hi / spec.lo;
    let q = tileQ;
    // 화면이 아주 큰 데스크톱에서 타일이 과도하게 커지지 않도록 상한
    const maxW = 1500;
    if (vw * q * ratio > maxW) q = maxW / (vw * ratio);
    const W = Math.max(8, Math.ceil(vw * q * ratio)), H = Math.max(8, Math.ceil(vh * q * ratio));
    const sLo = sOv * spec.lo;
    const yawPx = ((spec.yawDeg * D2R) / (2 * Math.PI)) * TW;
    const phi = spec.phiDeg * D2R, cp = Math.cos(phi), sp = Math.sin(phi);
    const LW = Math.ceil(W / S_TILE) + 2, LH = Math.ceil(H / S_TILE) + 2;
    const lu = new Float32Array(LW * LH), lv = new Float32Array(LW * LH);
    const ls = new Float32Array(LW * LH), lr = new Float32Array(LW * LH);
    const colDx = new Float32Array(W), rowDy = new Float32Array(H);
    const colIx = new Int32Array(W), colFx = new Float32Array(W);
    const rowIy = new Int32Array(H), rowFy = new Float32Array(H);
    const kmx = (vw / W) / sLo, kmy = (vh / H) / sLo;
    const tx = spec.target[0], ty = spec.target[1];
    void kmx; void kmy;
    for (let i = 0; i < W; i++) {
      const wx = tx + ((i + 0.5) * (vw / W) - ax) / sLo;
      colDx[i] = (wx - 360) / WR;
      const lxi = i / S_TILE; let ix = lxi | 0; colIx[i] = ix; colFx[i] = lxi - ix;
    }
    for (let j = 0; j < H; j++) {
      const wy = ty + ((j + 0.5) * (vh / H) - ay) / sLo;
      rowDy[j] = -(wy - 360) / WR;
      const lyi = j / S_TILE; let iy = lyi | 0; rowIy[j] = iy; rowFy[j] = lyi - iy;
    }
    const job = {
      spec, W, H, sLo, yawPx, cp, sp, LW, LH, lu, lv, ls, lr,
      colDx, rowDy, colIx, colFx, rowIy, rowFy,
      latRow: 0, pixRow: 0, stage: 0, done: false, cancelled: false,
      canvas: document.createElement('canvas'),
      spec2: spec
    };
    // 격자(lattice) 정확 샘플: 픽셀 (px,py) 중심의 구면 좌표
    job.sampleLatticeRow = function (iy) {
      const py = iy * S_TILE;
      const wy = ty + ((py + 0.5) * (vh / H) - ay) / sLo;
      const dy = -(wy - 360) / WR;
      const rowBase = iy * LW;
      for (let ix = 0; ix < LW; ix++) {
        const px = ix * S_TILE;
        const wx = tx + ((px + 0.5) * (vw / W) - ax) / sLo;
        const dx = (wx - 360) / WR;
        const r2 = dx * dx + dy * dy;
        const o = rowBase + ix;
        if (r2 >= 1) { lu[o] = 0; lv[o] = 0; ls[o] = 0; lr[o] = 0; continue; }
        const nz = Math.sqrt(1 - r2);
        const ayn = dy * cp + nz * sp;
        const azn = -dy * sp + nz * cp;
        const lat = Math.asin(ayn < -1 ? -1 : ayn > 1 ? 1 : ayn);
        const lonB = Math.atan2(dx, azn);
        lu[o] = (lonB + Math.PI) * (TW / (2 * Math.PI)) + yawPx;
        let v = (0.5 - lat / Math.PI) * TH; if (v < 0.001) v = 0.001; else if (v > TH - 1.001) v = TH - 1.001;
        lv[o] = v;
        const df = dx * lx + dy * ly + nz * lz;
        let sh;
        if (df > 0) sh = PSHADE[Math.min(1024, (df * 1024) | 0)] * (0.74 + 0.26 * Math.sqrt(nz));
        else sh = 0.34 * (0.74 + 0.26 * Math.sqrt(nz));
        ls[o] = sh * 200;
        lr[o] = Math.pow(1 - nz, 3.0) * 0.72 * 255;
      }
    };
    job.initPixelStage = function () {
      job.img = new ImageData(W, H);
      job.o32 = new Uint32Array(job.img.data.buffer);
      job.o8 = job.img.data;
    };
    job.renderRows = function (j0, j1) {
      const img32 = job.o32, img8 = job.o8, t = tex, TWm1 = TW - 1, THm1 = TH - 1;
      const { colDx, colIx, colFx, rowDy, rowIy, rowFy, lu, lv, ls, lr, LW, W } = job;
      for (let j = j0; j < j1; j++) {
        const dy = rowDy[j];
        const iy = rowIy[j], fy = rowFy[j];
        const r0 = iy * LW, r1 = r0 + LW;
        const o = j * W;
        for (let i = 0; i < W; i++) {
          const dx = colDx[i];
          const r2 = dx * dx + dy * dy;
          if (r2 >= 1) {
            if (LE) img32[o + i] = 0; else { const q = (o + i) * 4; img8[q + 3] = 0; }
            continue;
          }
          const ix = colIx[i], fx = colFx[i];
          const a = r0 + ix, b = r1 + ix;
          // 격자 4점 쌍선형 보간
          const ua = lu[a] + (lu[a + 1] - lu[a]) * fx, ub = lu[b] + (lu[b + 1] - lu[b]) * fx;
          let u = ua + (ub - ua) * fy;
          const va = lv[a] + (lv[a + 1] - lv[a]) * fx, vb = lv[b] + (lv[b + 1] - lv[b]) * fx;
          const v = va + (vb - va) * fy;
          const sa = ls[a] + (ls[a + 1] - ls[a]) * fx, sb = ls[b] + (ls[b + 1] - ls[b]) * fx;
          const s = (sa + (sb - sa) * fy) * 0.005;
          const ra = lr[a] + (lr[a + 1] - lr[a]) * fx, rb = lr[b] + (lr[b + 1] - lr[b]) * fx;
          const rm = (ra + (rb - ra) * fy) * 0.0039215686;
          if (u >= TW) u -= TW; else if (u < 0) u += TW;
          let u0 = u | 0; if (u0 > TWm1) u0 = TWm1;
          const u1 = u0 + 1 >= TW ? 0 : u0 + 1;
          const fu = u - u0;
          let v0 = v | 0; if (v0 > THm1 - 1) v0 = THm1 - 1;
          const fv = v - v0;
          const a00 = (v0 * TW + u0) * 4, a01 = (v0 * TW + u1) * 4;
          const a10 = a00 + TW * 4, a11 = a01 + TW * 4;
          const w00 = (1 - fu) * (1 - fv), w01 = fu * (1 - fv), w10 = (1 - fu) * fv, w11 = fu * fv;
          let r = t[a00] * w00 + t[a01] * w01 + t[a10] * w10 + t[a11] * w11;
          let gg = t[a00 + 1] * w00 + t[a01 + 1] * w01 + t[a10 + 1] * w10 + t[a11 + 1] * w11;
          let bb = t[a00 + 2] * w00 + t[a01 + 2] * w01 + t[a10 + 2] * w10 + t[a11 + 2] * w11;
          r *= s; gg *= s; bb *= s;
          if (rm > 0.004) { r += (132 - r) * rm; gg += (204 - gg) * rm; bb += (255 - bb) * rm; }
          r = r > 255 ? 255 : r; gg = gg > 255 ? 255 : gg; bb = bb > 255 ? 255 : bb;
          if (LE) img32[o + i] = 0xFF000000 | ((bb | 0) << 16) | ((gg | 0) << 8) | (r | 0);
          else { const q = (o + i) * 4; img8[q] = r; img8[q + 1] = gg; img8[q + 2] = bb; img8[q + 3] = 255; }
        }
      }
    };
    job.finish = function () {
      if (job.done) return;
      job.canvas.width = W; job.canvas.height = H;
      const cctx = job.canvas.getContext('2d');
      cctx.putImageData(job.img, 0, 0);
      if (spec.lo >= 7.0) { try { drawCoastOnTile(cctx, spec, W, H, sLo); } catch (e) {} }
      job.img = null; job.o32 = null; job.o8 = null;
      job.done = true;
    };
    job.finishSync = function () {
      if (job.cancelled || job.done) return;
      if (job.stage === 0) {
        for (let iy = job.latRow; iy < LH; iy++) job.sampleLatticeRow(iy);
        job.latRow = LH; job.initPixelStage(); job.stage = 1;
      }
      if (job.pixRow < H) { job.renderRows(job.pixRow, H); job.pixRow = H; }
      job.finish();
    };
    job.run = function (budgetMs) {
      if (job.cancelled || job.done) return true;
      const t0 = performance.now();
      while (performance.now() - t0 < budgetMs) {
        if (job.stage === 0) {
          const end = Math.min(LH, job.latRow + 24);
          for (let iy = job.latRow; iy < end; iy++) job.sampleLatticeRow(iy);
          job.latRow = end;
          if (job.latRow >= LH) { job.initPixelStage(); job.stage = 1; }
        } else {
          const end = Math.min(H, job.pixRow + 6);
          job.renderRows(job.pixRow, end);
          job.pixRow = end;
          if (job.pixRow >= H) { job.finish(); return true; }
        }
      }
      return false;
    };
    return job;
  }

  function jobForSpec(spec) {
    let job = cur.tileJobs.find(j => j.spec === spec);
    if (!job) {
      job = createTileJob(spec);
      cur.tileJobs.push(job);
    }
    return job;
  }
  function pumpTileJobs(budgetMs) {
    if (!cur) return;
    const order = cur.tileOrder || [];
    const t0 = performance.now();
    for (const spec of order) {
      if (performance.now() - t0 > budgetMs) break;
      if (spec._skip) continue;
      const job = jobForSpec(spec);
      if (!job.done) job.run(Math.max(1, budgetMs - (performance.now() - t0)));
    }
  }
  function ensureTilesFor(st) {
    const end = st.t < TL.zInStart ? 'dep' : 'arr';
    const specs = cur.tileSpecs[end];
    for (const spec of specs) {
      if (st.zoom >= spec.lo - 0.001) {
        const job = jobForSpec(spec);
        if (!job.done) job.finishSync();
      }
    }
  }

  // ---------- 클로즈업 타일용 벡터 해안선·국경선 ----------
  function getCoastData() {
    if (coastData) return coastData;
    if (!COAST_B64 || COAST_B64.length < 100) return null;
    try {
      const bin = atob(COAST_B64);
      const u8 = new Uint8Array(bin.length);
      for (let i = 0; i < bin.length; i++) u8[i] = bin.charCodeAt(i);
      const dv = new DataView(u8.buffer);
      const lenCb = dv.getUint32(0, true);
      const readSets = (start) => {
        const sets = []; let p = start;
        const nSets = dv.getUint32(p, true); p += 4;
        for (let k = 0; k < nSets; k++) {
          const n = dv.getUint16(p, true); p += 2;
          const f = new Float32Array(n * 2);
          let x = 0, y = 0;
          for (let i = 0; i < n; i++) {
            x += dv.getInt16(p, true); p += 2;
            y += dv.getInt16(p, true); p += 2;
            f[i * 2] = x / 50; f[i * 2 + 1] = y / 50;
          }
          sets.push(f);
        }
        return sets;
      };
      coastData = { coast: readSets(4), borders: readSets(4 + lenCb) };
    } catch (e) { coastData = null; coastFailed = true; }
    return coastData;
  }
  function drawCoastOnTile(ctx, spec, W, H, sLo) {
    const cd = getCoastData(); if (!cd) return;
    const phi = spec.phiDeg * D2R, cp = Math.cos(phi), sp = Math.sin(phi);
    const yaw = spec.yawDeg * D2R;
    const tx = spec.target[0], ty = spec.target[1];
    const kx = W / vw, ky = H / vh;
    const strokeSets = (sets, width, style) => {
      ctx.lineWidth = width; ctx.strokeStyle = style; ctx.lineJoin = 'round'; ctx.lineCap = 'round';
      for (const f of sets) {
        ctx.beginPath(); let pen = false;
        for (let i = 0; i < f.length; i += 2) {
          const lo = f[i] * D2R, la = f[i + 1] * D2R;
          const cl = Math.cos(la), sl = Math.sin(la), dl = lo - yaw;
          const x1 = cl * Math.sin(dl), z1 = cl * Math.cos(dl), y1 = sl;
          const y2 = y1 * cp - z1 * sp, z2 = y1 * sp + z1 * cp;
          if (z2 <= 0.02) { pen = false; continue; }
          const px = (((360 + WR * x1 - tx) * sLo + ax) * kx - 0.5);
          const py = (((360 - WR * y2 - ty) * sLo + ay) * ky - 0.5);
          if (!pen) { ctx.moveTo(px, py); pen = true; } else ctx.lineTo(px, py);
        }
        ctx.stroke();
      }
    };
    ctx.save();
    ctx.setTransform(1, 0, 0, 1, 0, 0);
    strokeSets(cd.coast, 2.8, 'rgba(186,232,255,0.30)');
    strokeSets(cd.coast, 1.7, 'rgba(12,32,25,0.72)');
    strokeSets(cd.borders, 1.25, 'rgba(56,42,22,0.55)');
    ctx.restore();
  }

  // ---------- 벡터 오버레이 ----------
  function screenOf(v, st) {
    const q = projectVec(v, st.yaw);
    return [ax + st.pan[0] + st.s * (q[0] - WORLD / 2), ay + st.pan[1] + st.s * (q[1] - WORLD / 2), q[2]];
  }
  function planeLen(zoom) { return clamp(34 * Math.pow(zoom, 0.50), 34, 120); }   // 개요 34px → 클로즈업 120px (스프라이트 가로 길이)

  function planePath(c, s) { // nose +x, 전체 길이 2s (스프라이트 미지원 시 폴백)
    c.beginPath();
    c.moveTo(s, 0);
    c.quadraticCurveTo(s * 0.55, -s * 0.17, s * 0.05, -s * 0.15);
    c.lineTo(-s * 0.40, -s * 0.54);
    c.lineTo(-s * 0.62, -s * 0.54);
    c.lineTo(-s * 0.34, -s * 0.13);
    c.lineTo(-s * 0.60, -s * 0.25);
    c.lineTo(-s * 0.78, -s * 0.25);
    c.lineTo(-s * 0.88, 0);
    c.lineTo(-s * 0.78, s * 0.25);
    c.lineTo(-s * 0.60, s * 0.25);
    c.lineTo(-s * 0.34, s * 0.13);
    c.lineTo(-s * 0.62, s * 0.54);
    c.lineTo(-s * 0.40, s * 0.54);
    c.lineTo(s * 0.05, s * 0.15);
    c.quadraticCurveTo(s * 0.55, s * 0.17, s, 0);
    c.closePath();
  }

  function drawVector(st) {
    const c = vctx;
    c.setTransform(VQ, 0, 0, VQ, 0, 0);
    c.clearRect(0, 0, vw, vh);
    const pts = cur.pts, M = cur.M, p = st.arcP;
    const idxF = p * M;
    const scr = new Array(M + 1);
    for (let i = 0; i <= M; i++) scr[i] = screenOf(pts[i], st);

    // 1) 전체 예정 항로(뒤쪽 포함) — 뒤쪽은 옅은 점선 고스트
    c.save();
    c.setLineDash([4, 7]); c.lineWidth = 2.0; c.strokeStyle = 'rgba(255,214,102,0.15)';
    let run = [];
    for (let i = 0; i <= M; i++) {
      const q = scr[i];
      if (q[2] <= 0.02) {
        if (!run.length && i > 0) run.push(scr[i - 1]);
        run.push(q);
      } else {
        if (run.length >= 2) strokeRun(run);
        run = [];
      }
    }
    if (run.length >= 2) strokeRun(run);
    c.restore();
    function strokeRun(r) {
      c.beginPath(); c.moveTo(r[0][0], r[0][1]);
      for (let k = 1; k < r.length; k++) c.lineTo(r[k][0], r[k][1]);
      c.stroke();
    }

    // 2) 앞면의 전체 예정 항로(연속선) — 아직 안 간 구간도 옅게 보여 노선 전체가 이어진다
    c.save();
    c.lineWidth = 2.4; c.strokeStyle = 'rgba(255,216,106,0.46)'; c.lineCap = 'round'; c.lineJoin = 'round';
    c.beginPath(); let st0 = false;
    for (let i = 0; i <= M; i++) {
      const q = scr[i];
      if (q[2] <= 0.02) { st0 = false; continue; }
      if (!st0) { c.moveTo(q[0], q[1]); st0 = true; } else c.lineTo(q[0], q[1]);
    }
    c.stroke();
    c.restore();

    // 3) 비행한 궤적(진행 지점까지) — 글로우 + 본선
    if (p > 0.002) {
      const drawFlown = (width, color, blur, bcol) => {
        c.save();
        c.lineCap = 'round'; c.lineJoin = 'round';
        c.lineWidth = width; c.strokeStyle = color;
        if (blur) { c.shadowBlur = blur; c.shadowColor = bcol || color; }
        c.beginPath(); let started = false;
        for (let i = 0; i <= M; i++) {
          if (i > idxF) break;
          const q = scr[i];
          if (q[2] <= 0.02) { started = false; continue; }
          if (!started) { c.moveTo(q[0], q[1]); started = true; } else c.lineTo(q[0], q[1]);
        }
        c.stroke(); c.restore();
      };
      drawFlown(9.5, 'rgba(255,190,50,0.22)', 16, 'rgba(255,190,50,0.45)');
      drawFlown(3.8, 'rgba(255,230,132,0.98)', 10, 'rgba(255,200,60,0.95)');
    }

    // 4) 출발/도착 핀 (화면 CSS 크기 고정)
    const drawPin = (lat, lon, kind) => {
      const q = screenOf(toVec(lat, lon), st);
      const vis = q[2] > 0.03;
      if (!vis) return null;
      const x = q[0], y = q[1];
      if (x < -30 || x > vw + 30 || y < -30 || y > vh + 30) return null;
      const pulse = 1 + 0.13 * Math.sin(st.t * Math.PI * 2 * 1.4 + (kind === 'arr' ? 1.2 : 0));
      c.save();
      const gr = c.createRadialGradient(x, y, 0, x, y, 24 * pulse);
      gr.addColorStop(0, kind === 'arr' ? 'rgba(255,240,170,0.85)' : 'rgba(120,215,255,0.78)');
      gr.addColorStop(0.42, kind === 'arr' ? 'rgba(255,200,60,0.32)' : 'rgba(80,180,255,0.28)');
      gr.addColorStop(1, 'rgba(0,0,0,0)');
      c.fillStyle = gr; c.beginPath(); c.arc(x, y, 24 * pulse, 0, Math.PI * 2); c.fill();
      c.lineWidth = 2.4;
      c.strokeStyle = kind === 'arr' ? 'rgba(255,224,102,0.96)' : 'rgba(150,225,255,0.96)';
      c.beginPath(); c.arc(x, y, 8.5 * pulse, 0, Math.PI * 2); c.stroke();
      c.fillStyle = '#fff'; c.beginPath(); c.arc(x, y, 3.2, 0, Math.PI * 2); c.fill();
      if (kind === 'arr' && p > 0.985) {
        // 도착 버스트 링: 도착 후 0.9초간 퍼짐
        const kb = clamp((st.t - TL.rotEnd) / 0.9, 0, 1);
        if (kb < 1) {
          c.lineWidth = 2.2;
          c.strokeStyle = `rgba(255,232,130,${(0.8 * (1 - kb)).toFixed(3)})`;
          c.beginPath(); c.arc(x, y, 12 + 30 * easeOutCubic(kb), 0, Math.PI * 2); c.stroke();
        }
        c.lineWidth = 1.8; c.strokeStyle = 'rgba(255,224,102,0.5)';
        c.beginPath(); c.arc(x, y, 14 + 2.5 * Math.sin(st.t * 5.0), 0, Math.PI * 2); c.stroke();
      }
      c.restore();
      return [x, y];
    };
    const depPos = drawPin(cur.A.lat, cur.A.lon, 'dep');
    const arrPos = drawPin(cur.B.lat, cur.B.lon, 'arr');

    // 5) 비행기 — 모든 프레임에 보임(사라지지 않음)
    const pp = arcPointAt(p);
    const bq = screenOf(pp, st);
    const px = bq[0];
    let py = bq[1];
    // 진행 방향(화면 접선)
    const p0 = arcPointAt(Math.max(0, p - 0.01)), p1 = arcPointAt(Math.min(1, p + 0.01));
    const s0 = screenOf(p0, st), s1 = screenOf(p1, st);
    let ang = Math.atan2(s1[1] - s0[1], s1[0] - s0[0]);
    if (!isFinite(ang)) ang = 0;
    // 출발 전/도착 후 미세한 부유
    if (p <= 0.0005) py += Math.sin(st.t * 2.6) * 1.4;
    else if (p >= 0.9995) py += Math.sin(st.t * 2.2 + 0.6) * 1.2;
    const L = planeLen(st.zoom);       // 전체 길이(px) — 스프라이트 가로 길이
    c.save();
    // 글로우 (밝은 지도 위에서도 비행기가 도드라지게)
    const ggr = c.createRadialGradient(px, py, 0, px, py, L * 1.0);
    ggr.addColorStop(0, 'rgba(255,236,160,0.55)');
    ggr.addColorStop(0.38, 'rgba(255,205,80,0.24)');
    ggr.addColorStop(1, 'rgba(255,180,40,0)');
    c.fillStyle = ggr; c.beginPath(); c.arc(px, py, L * 1.0, 0, Math.PI * 2); c.fill();
    // 기체: trip-jet.jpg에서 떼어낸 스프라이트(코가 +x). 진행 방향(대권 접선)에 맞춰 회전.
    c.translate(px, py);
    c.rotate(ang);
    // 왼쪽으로 날 때(cos<0)는 180° 뒤집혀 상하가 바뀌지 않도록 진행축 기준 좌우 반전
    const flip = Math.cos(ang) < 0;
    if (flip) c.scale(1, -1);
    if (planeSprite && planeSprite.naturalWidth) {
      const iw = L, ih = L * planeSprite.naturalHeight / Math.max(1, planeSprite.naturalWidth);
      c.shadowColor = 'rgba(24,14,4,0.55)'; c.shadowBlur = Math.max(2, L * 0.08); c.shadowOffsetY = Math.max(1, L * 0.03);
      c.drawImage(planeSprite, -iw / 2, -ih / 2, iw, ih);
    } else {
      // 스프라이트 로드 실패 시 벡터 비행기 폴백
      planePath(c, L * 0.5);
      c.fillStyle = '#ffe9b0'; c.fill();
      c.lineWidth = 1.2; c.strokeStyle = 'rgba(120,70,10,0.85)'; c.stroke();
    }
    c.restore();

    // 6) 핀 라벨(DOM) 위치/표시 갱신
    updateLabel($lblDep, depPos, st, -1);
    updateLabel($lblArr, arrPos, st, +1);
  }

  function updateLabel(el, pos, st, dir) {
    if (!el) return;
    if (!pos) { el.style.opacity = '0'; return; }
    const k = clamp(0.70 + 0.03 * st.zoom, 0.72, 1.0);
    // 라벨 배지가 화면 밖으로 잘리지 않도록 배지의 실제 너비(×배율)의 절반만큼 안쪽으로 클램프
    const halfW = Math.min(vw / 2 - 2, ((el.offsetWidth || 92) * k) / 2 + 4);
    const x = clamp(pos[0], halfW, vw - halfW);
    const y = clamp(pos[1] + (dir < 0 ? -14 : 30), 26, vh - 150);
    el.style.left = x.toFixed(1) + 'px';
    el.style.top = y.toFixed(1) + 'px';
    el.style.transform = (dir < 0 ? 'translate(-50%, -100%)' : 'translate(-50%, 0%)') + ' scale(' + k.toFixed(3) + ')';
    el.style.opacity = '1';
  }

  // ---------- 타일 표시 ----------
  function showTileFor(zoom, st) {
    const end = st.t < TL.zInStart ? 'dep' : 'arr';
    const specs = cur.tileSpecs[end];
    let activeSpec = null;
    for (const sp of specs) {
      if (zoom >= sp.lo - 0.0005 && zoom <= sp.hi + 0.02) { activeSpec = sp; break; }
    }
    let job = activeSpec ? cur.tileJobs.find(j => j.spec === activeSpec) : null;
    if (activeSpec && (!job || !job.done)) {
      // 아직 준비 안 됨 → 지금 동기 완료 (인트로 컷 동안 백그라운드로 미리 빌드한다)
      job = jobForSpec(activeSpec);
      if (!job.done) job.finishSync();
    }
    const useTile = !!(activeSpec && job && job.done);
    if (useTile) {
      const el = (job.spec === specs[0]) ? $tileA : $tileB;
      for (const e of [$tileA, $tileB]) if (e !== el) e.style.display = 'none';
      // 타일은 zoom=lo일 때 화면 전체 크기, anchor를 중심으로 f=zoom/lo 배 확대 (f>=1 → 확대만, 네이티브 1:1 이하)
      const f = zoom / activeSpec.lo;
      if (el._job !== job) {
        el.width = job.W; el.height = job.H;
        el.getContext('2d').drawImage(job.canvas, 0, 0);
        el._job = job;
      }
      el.style.display = 'block';
      el.style.left = (ax - ax * f).toFixed(2) + 'px';
      el.style.top = (ay - ay * f).toFixed(2) + 'px';
      el.style.width = (vw * f).toFixed(2) + 'px';
      el.style.height = (vh * f).toFixed(2) + 'px';
    } else {
      $tileA.style.display = 'none'; $tileB.style.display = 'none';
    }
    return useTile;
  }

  // ---------- 해상도 자동 조절 ----------
  let autoRes = true, perfCeil = 3, hiCapIdx = TIERS.length - 1, dprQ = 1;
  let renderMsEma = 0, lastGovChange = 0;
  function initResOptions() {
    dprQ = clamp(window.devicePixelRatio || 1, 1, 1.5);
    const hc = navigator.hardwareConcurrency || 4;
    perfCeil = hc <= 4 ? 2 : 3;   // 기본 자동 상한: 4코어↓ 900, 그 외 1080
  }
  function perfTrack(ms, idx) {
    renderMsEma = renderMsEma * 0.86 + ms * 0.14;
    if (!autoRes) return;
    const now = performance.now();
    // 30fps 목표(프레임 예산 33ms): 렌더가 26ms를 넘으면 한 단계 낮추고, 11ms 미만이 오래 유지되면 올린다
    if (renderMsEma > 26 && idx > 0 && now - lastGovChange > 600) {
      perfCeil = Math.min(perfCeil, idx) - 1; lastGovChange = now; renderMsEma = 16;
    } else if (renderMsEma < 11 && perfCeil < 4 && idx >= perfCeil && now - lastGovChange > 1500) {
      perfCeil++; lastGovChange = now; renderMsEma = 12;
    }
  }

  // ---------- 프레임 적용 ----------
  let lastGlobeDraw = { ok: false };
  let lastCap = '';

  function applyGlobeState(st) {
    // 카메라: 전체 지구본 캔버스는 CSS transform, 클로즈업 타일은 화면 좌표로 직접 배치
    let useTile = false;
    if (st.zoom > 1.001) useTile = showTileFor(st.zoom, st);
    else { $tileA.style.display = 'none'; $tileB.style.display = 'none'; }
    if (!useTile) {
      // 전체 지구본 캔버스 경로
      const need = WORLD * st.s * dprQ;
      let idx = 0; for (let i = 0; i < TIERS.length; i++) { idx = i; if (TIERS[i] >= need) break; }
      idx = Math.min(idx, perfCeil, hiCapIdx);
      setTier(idx);
      const g = getGrid(cur.phi, CS);
      $world.style.display = 'block';
      $world.style.transform = `translate(${st.pan[0].toFixed(2)}px, ${st.pan[1].toFixed(2)}px) scale(${st.s.toFixed(4)})`;
      const t0 = performance.now();
      renderGlobe(st.yaw, g);
      perfTrack(performance.now() - t0, idx);
    } else {
      $world.style.display = 'none';
    }
    // 벡터 오버레이(화면 좌표)
    drawVector(st);
    lastGlobeDraw = { ok: true, st, useTile };
  }

  function renderFor(gT) {
    if (!cur || !texReady) return;
    const st = stateAt(gT);
    applyGlobeState(st);
    if ($capSub) {
      let txt;
      if (reduceMode) txt = `${cur.B.city} 상공!`;
      else if (gT < TL.rotStart) txt = `${cur.A.city}에서 출발…`;
      else if (gT < TL.rotEnd) txt = `${cur.A.city} → ${cur.B.city} 이동 중…`;
      else txt = `${cur.B.city} 상공!`;
      if (txt !== lastCap) { lastCap = txt; $capSub.textContent = txt; }
    }
  }

  // ---------- 재생 상태 ----------
  let active = false, clockOn = false, doneCalled = true;
  let rafId = 0, startAt = 0, curT = 0;
  let reduceMode = false, reduceDrawn = false;
  let onDoneCb = null;
  let watchdogId = 0, reduceTimerId = 0, bgTimer = 0, prepping = false;

  function stopBgTiles() { if (bgTimer) { clearTimeout(bgTimer); bgTimer = 0; } }

  function startBgTiles() {
    stopBgTiles();
    if (!cur) return;
    prepping = true;
    const tick = () => {
      bgTimer = 0;
      if (active || !cur || !prepping) return;
      if (!texReady) { bgTimer = setTimeout(tick, 60); return; }
      pumpTileJobs(12);
      const allDone = ['dep', 'arr'].every(end => cur.tileSpecs[end].every(spec => {
        const j = cur.tileJobs.find(x => x.spec === spec);
        return j && j.done;
      }));
      if (!allDone) bgTimer = setTimeout(tick, 24);
      else prepping = false;
    };
    bgTimer = setTimeout(tick, 16);
  }

  function clearRunTimers() {
    if (rafId) { try { cancelAnimationFrame(rafId); } catch (e) {} rafId = 0; }
    if (watchdogId) { clearTimeout(watchdogId); watchdogId = 0; }
    if (reduceTimerId) { clearTimeout(reduceTimerId); reduceTimerId = 0; }
  }

  function finishGlobe(reason) {
    if (doneCalled) return;
    doneCalled = true;
    active = false; clockOn = false;
    clearRunTimers();
    stopBgTiles(); prepping = false;
    lastGlobeDraw.reason = reason || 'done';
    const cb = onDoneCb; onDoneCb = null;
    if (cb) { try { cb(reason || 'done'); } catch (e) {} }
  }
  function failToPlane() { finishGlobe('fallback'); }

  function beginClock() {
    if (!active || doneCalled || !cur || !texReady) return;
    clockOn = true;
    startAt = performance.now();
    curT = 0;
    if (reduceMode) {
      // prefers-reduced-motion: 도착 정착 프레임을 정지 상태로 0.85초 보여 주고 페이드
      renderFor(DUR);
      reduceDrawn = true;
      reduceTimerId = setTimeout(() => { if (active && !doneCalled) finishGlobe('done'); }, REDUCE_DUR * 1000);
    } else {
      renderFor(0);
    }
  }

  function frame() {
    if (!active) return;
    rafId = requestAnimationFrame(frame);
    if (doneCalled || !clockOn || !texReady) return;
    if (reduceMode) {
      if (!reduceDrawn) { reduceDrawn = true; renderFor(DUR); }
      return;
    }
    curT = (performance.now() - startAt) / 1000;
    if (curT >= DUR) {
      curT = DUR;
      renderFor(DUR);
      finishGlobe('done');
      return;
    }
    renderFor(curT);
    pumpTileJobs(6);
  }

  // ---------- 공개 API ----------
  function has(id) { return !!REGIONS[id]; }

  function prepare(fromId, toId, opts) {
    if (!HAS_DOM || !REGIONS[fromId] || !REGIONS[toId]) return false;
    if (active) return true;   // 이미 재생 중이면 그대로 둔다
    opts = opts || {};
    resize();
    if (!setRoute(fromId, toId, { fromLabel: opts.fromLabel, toLabel: opts.toLabel })) return false;
    gridCache.clear();
    loadTexture().catch(() => {});
    loadSprite();
    loadCoast();
    startBgTiles();            // 안내 컷(1.25초) 동안 클로즈업 타일을 미리 계산
    return true;
  }

  // 텍스처 로딩 중 빈 화면 대신 개요 위치에 자리 표시용 지구본 원반을 보여 준다 (CSS 원반 + 캔버스 배경)
  function showPlaceholder() {
    if (!HAS_DOM) return;
    const idx = Math.min(perfCeil, TIERS.length - 1);
    setTier(idx);
    $world.style.display = 'block';
    $world.style.transform = `translate(0px, 0px) scale(${sOv.toFixed(4)})`;
    $tileA.style.display = 'none'; $tileB.style.display = 'none';
    if (vctx) { vctx.setTransform(VQ, 0, 0, VQ, 0, 0); vctx.clearRect(0, 0, vw, vh); }
  }

  function start(fromId, toId, opts) {
    if (!HAS_DOM || !REGIONS[fromId] || !REGIONS[toId]) return false;
    opts = opts || {};
    stop();
    reduceMode = !!opts.reduce;
    onDoneCb = typeof opts.onDone === 'function' ? opts.onDone : null;
    doneCalled = false; clockOn = false; reduceDrawn = false; curT = 0; lastCap = '';
    prepping = false; stopBgTiles();
    resize();
    if (cur && cur.fromId === fromId && cur.toId === toId) {
      // prepare()가 미리 만들어 둔 노선(타일 포함)을 그대로 이어서 쓴다
      const A = REGIONS[fromId], B = REGIONS[toId];
      const fromLab = opts.fromLabel || `${A.flag} ${A.name}`, toLab = opts.toLabel || `${B.flag} ${B.name}`;
      cur.labels = { dep: `${fromLab} · ${A.city}`, arr: `${toLab} · ${B.city}` };
      computeRouteDerived();
    } else {
      if (!setRoute(fromId, toId, { fromLabel: opts.fromLabel, toLabel: opts.toLabel })) return false;
      gridCache.clear();
    }
    hiCapIdx = TIERS.length - 1;
    // 라벨·캡션 초기화 (텍스처 로딩 전에도 캡션은 바로 보이게)
    if ($lblDep) $lblDep.style.opacity = '0';
    if ($lblArr) $lblArr.style.opacity = '0';
    if ($capSub) $capSub.textContent = reduceMode ? `${cur.B.city} 상공!` : `${cur.A.city}에서 출발…`;
    lastCap = $capSub ? $capSub.textContent : '';
    active = true; doneCalled = false;
    loadSprite();
    loadCoast();
    if (texReady) {
      beginClock();
    } else {
      // 텍스처 로딩 중 자리 표시용 원반을 보여 주고, 느린 네트워크는 최대 12초까지 기다린다
      showPlaceholder();
      const waitId = setTimeout(() => { if (active && !doneCalled && !clockOn) failToPlane(); }, 12000);
      loadTexture().then(() => {
        clearTimeout(waitId);
        if (active && !doneCalled) beginClock();
      }).catch(() => {
        clearTimeout(waitId);
        failToPlane();
      });
    }
    // 최후 안전망: 어떤 이유로든 타임라인이 끝나지 않으면 비행기 컷으로
    watchdogId = setTimeout(() => { if (active && !doneCalled) failToPlane(); }, reduceMode ? 14000 : 20000);
    rafId = requestAnimationFrame(frame);
    return true;
  }

  function stop() {
    active = false; doneCalled = true; clockOn = false;
    prepping = false;
    clearRunTimers();
    stopBgTiles();
    onDoneCb = null;
  }

  function state() {
    const base = {
      active, done: doneCalled, reduce: reduceMode, textureReady: texReady, texPromise: !!texPromise,
      sprite: !!(planeSprite && planeSprite.naturalWidth), coast: !!coastData,
      ovFrac: OV_FRAC, sOv: +sOv.toFixed(4), sOvRef: +sOvRef.toFixed(4), vw, vh,
      anchor: [+ax.toFixed(1), +ay.toFixed(1)],
      globeDiaPx: +(2 * WR * sOv).toFixed(1), globeWidthPct: +(200 * WR * sOv / vw).toFixed(1)
    };
    if (!cur) return base;
    const gT = clockOn ? (reduceMode ? DUR : clamp(curT, 0, DUR)) : 0;
    const st = stateAt(gT);
    const depS = screenOf(cur.va, st), arrS = screenOf(cur.vb, st);
    return Object.assign(base, {
      route: cur.fromId + '->' + cur.toId, gT: +gT.toFixed(3), phase: st.phase,
      zoom: +st.zoom.toFixed(3), s: +st.s.toFixed(4), yaw: +st.yaw.toFixed(2),
      phi: cur.phi, dLon: +cur.dLon.toFixed(2),
      zDep: +cur.zDep.toFixed(2), zArr: +cur.zArr.toFixed(2),
      dep: { x: +depS[0].toFixed(1), y: +depS[1].toFixed(1), z: +depS[2].toFixed(3), err: +Math.hypot(depS[0] - ax, depS[1] - ay).toFixed(2) },
      arr: { x: +arrS[0].toFixed(1), y: +arrS[1].toFixed(1), z: +arrS[2].toFixed(3), err: +Math.hypot(arrS[0] - ax, arrS[1] - ay).toFixed(2) },
      useTile: !!(lastGlobeDraw && lastGlobeDraw.useTile), cs: CS, tier: TIER_NAMES[tierIdx], perfCeil,
      cap: $capSub ? $capSub.textContent : ''
    });
  }

  window.Globe3D = {
    start, stop, prepare, preload, state, has,
    DUR, OV_FRAC, OV_FRAC_REF, ROUTES, REGIONS,
    // 디버그/검증용 읽기 전용
    _debug: {
      tl: TL,
      stateAt(t) { if (!cur) return null; const st = stateAt(t); return { zoom: +st.zoom.toFixed(3), s: +st.s.toFixed(4), phase: st.phase, yaw: +st.yaw.toFixed(2) }; },
      tiles() { return cur ? cur.tileJobs.map(j => ({ end: j.spec.end, lo: j.spec.lo, hi: j.spec.hi, W: j.W, H: j.H, done: j.done })) : []; }
    }
  };

  // ---------- 초기화 ----------
  if (HAS_DOM) {
    initResOptions();
    resize();
    // 유휴 시간에 미리 로드(첫 이동 연출이 바로 시작되도록). 페이지 로드가 끝난 뒤 조용히.
    const kick = () => setTimeout(() => { try { preload(); } catch (e) {} }, 400);
    if (document.readyState === 'complete') kick();
    else window.addEventListener('load', kick, { once: true });
  }
})();
