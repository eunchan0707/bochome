# 10억 톤 우드칩빼서 클립찾기 — Godot 4.3 Forward+ (Steam PC판)

웹판(`www/beach-500-3d/index.html`, 버전 `20270102-1434`, 커밋 `32a4244`)을 Godot 4.3
`Forward+`로 1:1 이식한 스팀용 프로젝트입니다.

## 구조

- `scenes/Main.tscn` → `scripts/Main.gd` (단일 진입 스크립트, 전부 코드로 월드·UI·효과 생성)
- `scripts/motion_blur.gdshader` — 이동 속도·시점 회전·돌진·파기 스윙에 반응하는 화면공간 모션 블러 (`CanvasLayer 1`, HUD는 레이어 2라 선명)
- `textures/` — PBR 텍스처 2K/1K 세트
  - **실사 사진 스캔(CC0)**: `woodchip_albedo/normal/roughness/ao.png` (ambientCG **WoodChips002**, https://ambientcg.com/view?id=WoodChips002, CC0 1.0), `concrete_albedo/normal/roughness/ao.png` (ambientCG **Concrete031**, https://ambientcg.com/view?id=Concrete031, CC0 1.0). 노멀 맵은 OpenGL(NormalGL, Y+) 규격이며 러프니스·AO는 L8 그레이스케일입니다.
  - **절차 생성**: `asphalt_*` 1024, `corrugated_*` 512, `belt_*` 512, `gravel_albedo.png` 512, `sky_airy.jpg`, `site-sky.jpg`
- `tools/gen_textures.py` — 절차 텍스처 생성기. 2027-01-02부터 `woodchip_*`·`concrete_*`는 실사 스캔으로 교체돼 기본 실행에서 **덮어쓰지 않습니다**(`--procedural-wood-concrete` 옵션을 줄 때만 재생성).
- `tools/check_gdscript.py` — 엔진 없이 돌리는 정적 검증기 (탭 들여쓰기, 괄호 균형, `res://` 경로, Godot 3 문법, 헬퍼 참조)
- `export_presets.cfg` — Windows Desktop 프리셋 (`build/OneBillionWoodchips.exe`, `embed_pck=true`)
- `GITHUB_WORKFLOW_build-godot-win.yml` — GitHub Actions에서 Godot 4.3.0 + Windows 템플릿으로 `.exe` 자동 빌드
  (저장소의 `.github/workflows/build-godot-win.yml`가 `steam-godot/**` 푸시마다 실행)

## 2027-01-02 실사 픽스 (사용자 스크린샷 지적 4건)

1. **우드칩 산이 밝은 주황색 가루처럼 보이던 문제**
   - 절차 텍스처 → ambientCG `WoodChips002` 2K 실사 스캔(알베도·NormalGL·러프니스·AO)으로 교체, 러프니스는 무광(평균 0.80)으로 리매핑
   - `subsurf_scatter_enabled` / `backlight` / `rim` 제거 (주황 발광 워시아웃 원인)
   - 알베도 틴트 `Color(0.44, 0.42, 0.40)` → 진한 호두·참나무 멀치 갈색
   - 월드 삼면투영 스케일을 산 `0.30`(타일 ≈ 3.3 m, 칩 하나 ≈ 3–5 cm), 벨트 `0.50`, 트럭 적재함 `0.34`, 낙하 칩 `0.46`, 1인칭 용기 `0.55`로 키워 실제 우드칩 조각이 또렷하게 보임
2. **바닥 검은 물웅덩이 타원(22개) 제거 + 콘크리트 실사화**
   - `_build_puddles()`와 `_puddle_mat` 완전 삭제 (검은 기름때 타원 0개)
   - 콘크리트를 ambientCG `Concrete031` 2K 실사 스캔(NormalGL·AO 포함)으로 교체, 월드 스케일 `0.15`, 자연스러운 무광 회색(줄눈 있는 산업용 슬래브)
   - 기존 절차 콘크리트 알베도의 반복되는 어두운 반점(바닥 얼룩의 또 다른 원인)도 함께 사라짐
3. **뿌연 흰 안개 + 바닥 동그란 점박이 조명 제거**
   - `volumetric_fog_density` 0.0052 → **0.0009**, 안개 발광 0, `fog_density` 0.0006 → 0.00025, 하늘 에너지 1.4 → 1.05, `tonemap_exposure` 1.0
   - 42개 촘촘한 60° 스포트라이트 → **20개 넓은 82° 소프트 하이베이**(`spot_angle_attenuation 2.3`, `spot_attenuation 1.2`, 그림자 2개), 광선 셰이프트는 열린 셔터 6곳만
   - SSAO/SSIL/SDFGI/글로우 완화, LUT 색조 과열 제거, LED·차양·호퍼·라바콘·먼지 파티클의 과포화 주황색 톤다운
4. **트럭이 상자 두 개("애들그림")처럼 보이던 문제**
   - 외부 `.glb` 없이 **한국형 플랫프런트 캡오버 덤프트럭**을 `_build_korean_truck()`에서 절차적으로 고밀도 제작 (현대 포터/마이티/메가/파비스 스타일)
   - 구성: 평면 수직 캡 + 45° 베벨 모서리, 파노라마 앞유리·도어 유리·고무 씰·와이퍼 2개, 검정 리세스 그릴·수평 슬랫·크롬 바, 사각 헤드램프·앰버 방향지시등·루프 클리어런스 램프, 강철 범퍼·번호판·포그램프·견인 고리, 아웃트리거 사이드미러(광각 미러 포함)·도어 손잡이·2단 발판, 전면 휠 아치 플레어, 리브 강화 사각 덤프함(수직 리브 8개·상단 레일·하단 실·높은 캡 가드 헤드보드·테일게이트 리브/힌지/래치), 텔레스코픽 유압 리프트 램, 프레임 레일·연료탱크·배터리박스·에어탱크·사이드 언더런 바·후방 언더런 바·흙받이·리어 램프, 전·후륜 듀얼 타이어(트레드 숄더 토러스·딥디시 림·허브·6볼트)
   - 티어별 마감: 1t 화이트(싱글 후축), 5t 메탈릭 실버(싱글 후축), 15t 인더스트리얼 블루(텐덤 후축=6륜), 25t 딥 네이비(텐덤 6륜). `_rebuild_truck_queue()`가 티어 업그레이드·저장 불러오기 때 대기열 트럭을 새 차체로 교체
   - 적재함 실내 치수(2.28 × 5.35 × 1.35 m)에 맞춰 동적 우드칩 적재 메시·봉우리·평탄화 스크래퍼 바·낙하 칩 목표 지점을 재정렬
   - 참고: 처음 후보였던 긴 보닛 노란 광산 덤프트럭 `.glb`(tevy.dev)는 사용자 피드백으로 채택하지 않았습니다.

## 조작

- `WASD`/방향키 이동, 마우스 시점, 좌클릭/누르고 있기 파기
- `Tab` / `E` / `B` 스킬 트리, `Esc` 마우스 잠금 해제/닫기
- `1` 장비 투입(파쇄기), `2` 불도저 돌진, `3` 자동 파기, `R` 투입구에 쏟기, `F` 클립 줍기, `G` 출하, `L` KO/EN
- 화면 버튼: 클립 줍기 / 출하하기 / 투입구에 쏟기 / AUTO·돌진·투입

## 저장

`user://save.json` (JSON, 지형은 웹처럼 Uint16 base64 44KB). 파기·출하·구매는 0.8초
디바운스, 지형은 1.2초 디바운스로 자동 저장되고 창을 닫거나 포커스를 잃을 때 즉시 저장합니다.

## 로컬 확인

```bash
python3 tools/check_gdscript.py
gdparse scripts/Main.gd
godot --headless --path . --import
```
