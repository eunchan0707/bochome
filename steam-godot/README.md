# 10억 톤 우드칩빼서 클립찾기 — Godot 4.3 Forward+ (Steam PC판)

웹판(`www/beach-500-3d/index.html`, 버전 `20270102-1434`, 커밋 `32a4244`)을 Godot 4.3
`Forward+`로 1:1 이식한 스팀용 프로젝트입니다.

## 2027-01-02 최종 실사 통합 업그레이드 (9항목)

1. **모든 소품·벽면에 실제 CC0 PBR 텍스처 적용** — ambientCG 1K JPG를 PNG(알베도 1024 RGB · NormalGL 1024 RGB · 러프니스 512 L)로 변환해 추가:
   - **긁힌 노출 강철** `steel_bare_*` — ambientCG **Metal038** (https://ambientcg.com/view?id=Metal038, CC0 1.0): 삽 날·호퍼 레일·컨베이어 강철 트러스/채널·아이들러 롤러·풀리 드럼·공구 금속부.
   - **도장 벗겨진 산업용 강철(회청+녹)** `painted_steel_*` — ambientCG **PaintedMetal014** (https://ambientcg.com/view?id=PaintedMetal014, CC0 1.0): 셔터·호퍼 외벽·컨베이어 가드·덤프트럭 적재함/섀시/캡 도색·트럭 트림·툴박스·캐리어 프레임.
   - **도장 벗겨진 산업용 노랑 강철(+녹)** `painted_yellow_*` — ambientCG **PaintedMetal009** (https://ambientcg.com/view?id=PaintedMetal009, CC0 1.0): 호퍼 벽·위험 스트라이프·컨베이어 세이프티 옐로·자재 박스·셔틀 캐리어·노란 공구 본체.
   - **도장 골판지 강철** `corr_steel_*` — ambientCG **CorrugatedSteel003** (https://ambientcg.com/view?id=CorrugatedSteel003, CC0 1.0): 창고 상부 벽·게이트 헤더·지붕.
   - **실제 나뭇결** `wood_grain_*` — ambientCG **Wood049** (https://ambientcg.com/view?id=Wood049, CC0 1.0): 막삽/각삽/스쿠프 자루, 작업대, 통나무 더미.
   - 1인칭 뷰모델(SubViewport)은 오브젝트 스페이스 삼면투영(`_vm_mat_*`)으로 같은 CC0 맵을 작은 타일(≈0.12 m)로 적용해 클로즈업에서도 진짜 강철 긁힘·나뭇결이 보입니다.
   - 뷰모델 조명을 공장 톤에 맞춤: `ambient_light_energy` 1.15 → **0.35**(쿨 슬레이트), 따뜻한 키 라이트(1.0, 0.82, 0.60 / 2.6) + 쿨 필(0.52, 0.66, 0.95 / 0.65) + 림 라이트 추가, `tonemap_exposure` 1.1 → 1.0.
2. **따뜻한 단일 키 라이트 + 차가운 깊은 그림자** — 하이베이 플러드라이트 118 → **46**(20개), 베이 옴니 3.2 → 2.0, 입구 2.8 → 1.8, `spot_angle` 78°. 태양 `SunKeyLight` 색 (1.0, 0.84, 0.64)·에너지 2.4 → **4.2**·각도 (70, 36, 64)→(0, 6, 0)의 늦은 오후 사선광(4분할 4K 그림자). 환경 앰비언트 (0.34, 0.43, 0.60)·에너지 **0.31**, SSAO 강도 2.3 → **3.3**(반경 2.8). 글로우 `intensity 0.28 · bloom 0.08 · hdr_threshold 1.15`, ACES 유지, 컬러 그레이드 contrast 1.12/saturation 1.05/brightness 0.98.
3. **흰 솜사탕 먼지 퍼프 제거** — `_make_puff_material()`에서 `backlight_enabled`·`proximity_fade_enabled` 삭제, 알베도 `Color(0.46, 0.37, 0.28)`의 흙빛 우드더스트 탄색. `_puff_quad` 0.6 → **0.2 m**(1/3), 파티클 스케일·`amount` 축소(11/26/20/9), 알파 최대 0.18~0.26으로 낮춤.
4. **불투명 3D 우드칩 조각** — 파기 `DigChipBurst0~3`·경사 흘러내림 `SlumpSlideChips0~5`의 `QuadMesh` 빌보드(반투명 알파 페이드)를 `_build_chip_chunk_mesh()`의 불규칙 각진 3D 스플린터(약 0.15×0.031×0.06 m, 4단 테이퍼 단면·플랫 셰이딩)로 교체. 머티리얼은 `TRANSPARENCY_DISABLED` + CC0 `woodchip_albedo/normal/roughness` PBR(빌보드 없음). 알파 페이드 대신 `scale_curve`로 수명 끝에 크기를 0으로 줄이고, 3D 텀블링 각속도 ±320~520°/s, 중력 적용. 풀 이미터마다 노드를 기울여 텀블링 축을 다양화.
5. **바닥(y=0) 경계 충돌 + 자연스러운 흩어짐** — `GPUParticlesCollisionBox3D`(Godot 4.3 실제 클래스명) `ChipFloorCollisionBox` 크기 **196×1×156 m**, 위치 **(2, −0.5, 0)** → 윗면 정확히 y=0. 파기·흘러내림 `ParticleProcessMaterial`에 `collision_mode = COLLISION_RIGID`, `collision_friction 0.65`, `collision_bounce 0.22`, `collision_use_scale = true`, `GPUParticles3D.collision_base_size = 0.05`.
6. **자율 셔틀 캐리어(이륜 미니 캐리어 500kg · 전동 덤프 카트 3.0t)** — `container_idx >= 2`면 뷰모델 손 캐리어를 숨기고(`vm_cont_pivot.visible = false`) 월드에 실제 바퀴 달린 3D 캐리어 엔티티(`CarrierShuttle`, 2륜/4륜·적재함·우드칩 더미·경광등·PBR 재질)가 플레이어 옆에 대기. 파기로 `carried`가 100% 차면 자동으로 — 또는 `R`/버튼으로 조기 — 가장 가까운 열린 투입 호퍼로 출발 → 적재함을 기울여 쏟고(`_feed_belt`: `poured_total`/`pending_belt`/벨트 패킷, 손 쏟기와 동일 로직) → 플레이어에게 복귀. 운반 중에도 다음 적재분을 계속 파서 채울 수 있고, 벨트가 막혀 있으면 호퍼 앞에서 대기(칩 손실 없음). HUD에 `🚚 캐리어 투입 중...` 표시.
7. **2·3호기 독립 컨베이어 기계(오버헤드 분기 브리지 제거)** — `LaneBridge` 삭제. `_add_conveyor_machine()`으로 3대를 각 레인 x(56.8 / 71.0 / 85.2)의 자기 트럭 베이에 맞춰 병렬 배치: 2호기 입구 x≈62.1 → 머리 67.7 (y 8.45), 3호기 입구 x≈76.3 → 머리 81.9 (y 8.45). 각 기계가 자체 호퍼·강철 트러스 격자·회전 아이들러 롤러(17개)·풀리 드럼·3D 트러프 벨트·우드칩 능선 스트림·A프레임 다리·컨택트 AO를 갖추고, 해금 전에는 노드·다리·호퍼·블롭·호퍼 AO 모두 숨김. 해당 레인에 상차가 들어오면 `_update_aux_belt_visuals()`가 벨트 스크롤·롤러 회전·칩 능선 흐름을 돌리고 머리 슈트에서 칩이 트럭으로 낙하. 최소 적재 레인 자동 분배·동시 출하 로직 유지.
8. **대형 투입 호퍼** — `_build_hopper_at()`로 재구성: 주 호퍼 스케일 **(1.6, 1.32, 1.6)**(가로 1.73×·깊이 1.87×·높이 1.55×, 실측 4.16×1.77×4.26 m), 위쪽으로 벌어지는 경사 깔때기 입구(±0.22 rad), 두꺼운 PBR 강철 벽·상단 림 레일·보강 리브·노란 위험 스트라이프·강철 바닥. 2·3호기 호퍼도 같은 빌더(0.92/0.95배). 손 쏟기·셔틀·파쇄기 모두 어느 열린 호퍼로든 투입 가능(`_facing_hopper()` 다중 호퍼).
9. **검증** — `python3 tools/check_gdscript.py` 통과, `gdparse scripts/Main.gd` 통과, 공식 Godot 4.3 headless `--import` 오류 0, 스크립트 테스트 74항목 전부 PASS(텍스처 로드·퍼프 속성·불투명 3D 칩·충돌 박스·독립 컨베이어 3대/브리지 없음·호퍼 확대 치수·자율 셔틀 자동 출발/투입/복귀/조기 출발) + 200프레임 라이브 루프 스모크 오류 0.


## 2027-01-02 업그레이드 (트럭 ×1.65 · 입체 트러프 벨트 · 흘러내림 입자 · 모바일 저장 이전)

1. **전 차종 덤프트럭 ×1.65 확대** — `TRUCKS[i]["scale"]` `0.62/0.78/0.90/1.00` → **`1.023/1.287/1.485/1.650`**(25t 실차 약 14.3 m).
   - 대기열 간격 `_truck_slot_gap()` = `TRUCK_MODEL_LEN(8.7) × scale + 2.8` m → 25t **17.2 m**(여유 2.9 m).
   - 평탄화 스크래퍼 갠트리(`Leveler`)는 노드 전체를 `scale`배로 키우고(`_sync_truck_scale`), 블레이드 높이·주차 높이·스윕 거리도 트럭 로컬 단위로 계산해 1.65배 적재함 상단을 정확히 쓸고 지나갑니다.
   - 컨베이어 출구 `BELT_EXIT.y` 9.6 → **11.35 m**, 2·3호기 오버헤드 브리지 11.65 m(하단 11.275 m)·슈트 하단 `LANE_CHUTE_BOTTOM_Y` 10.15 m로 인상. 25t 기준 헤드보드 5.67 m · 쌓인 봉우리 6.56 m · 갠트리 크로스바 9.74 m · 컨베이어 출구 하단 11.05 m · 게이트 롤 셔터 하단 7.40 m · 게이트 헤더 9.20 m · 게이트 반폭 4.60 m(트럭 미러폭 ±2.65 m)로 전부 간섭 여유 확보.
   - 낙하 우드칩 목표 높이(`bed_target_y`)·퍼짐(ox/oz)·컨택트 AO 블롭(y는 `0.035/scale`로 고정, 크기는 트럭과 함께 스케일)도 배율을 따라갑니다.
2. **적재함 색상 랜덤: 딥 그린 / 슬레이트 그레이** — 트럭이 생성될 때마다(대기열 12대 + 출하 뒤 새로 들어오는 트럭) 적재함·테일게이트·헤드보드·리브/레일을 `#3b5d3e`(0.23,0.36,0.24 · 금속 0.18 · 거칠기 0.48) 또는 `#5b6268`(0.36,0.39,0.41 · 금속 0.25 · 거칠기 0.45) 중 무작위로 배정합니다. 캡 도색은 티어별(화이트/실버/블루/네이비) 유지.
3. **3D 트러프 컨베이어 벨트** — 평평한 카펫 박스를 없애고 경사진 V자 사이드윙 + 고무 립 + 입구 고무 스커트 가드, 강철 트러스 격자 사이드 프레임(수평재·수직재·대각 브레이싱), 3단 트러프 아이들러 롤러(평롤러 1 + 경사 날개 롤러 2 × 13스테이션 = 39개 + 풀리 2개) + 헤드/테일 풀리 드럼이 벨트 속도에 맞춰 회전합니다(`_belt_rollers`). 우드칩은 `_build_ridge_mesh()`의 아치형 단면·둥근 끝단 3D 봉우리 메시(실제 스팬 길이로 생성해 CC0 WoodChips002 삼면투영 스케일 유지) + 능선 위 3D 칩 덩어리 6개가 실려 흘러갑니다.
4. **흘러내림 경사 입자** — `_slow_slump_step()`에서 높이가 실제로 아래로 이동하면(최대 이동 > 0.008 m) 원샷 `SlumpSlideChips0~5`(GPUParticles3D, 나무칩 플레이크 26개, 중력 −8.5, 텀블링)와 `SlumpDustPuff0~3` 톱밥 퍼프를 경사 방향 `(dx, −1−steep, dz)`으로 발사합니다. 쿨다운 0.18초.
5. **모바일 → PC 1회성 저장 이전** — 웹 HUD의 `📤 PC 저장`(`pcSaveBtn`) 버튼이 현재 `bnail3d_v10_` 저장 전체(지형 Uint16 base64 포함)를 `mobile_save.json`으로 내려받습니다. Godot판은 `_ready()`에서 `_load_save()` 전에 `.exe` 옆(우선)과 `OS.get_user_data_dir()`의 `mobile_save.json`을 찾아 웹 키(`u_<id>`, `laneLoads`, `playerPos` 등)를 `save.json` 형식으로 변환해 `user://save.json`에 저장하고, 파일을 `mobile_save.imported.json`으로 이름을 바꿔 정확히 한 번만 실행합니다(내용 해시 마커로 재실행도 방지). 파일이 없으면 아무 영향이 없습니다.


## 구조

- `scenes/Main.tscn` → `scripts/Main.gd` (단일 진입 스크립트, 전부 코드로 월드·UI·효과 생성)
- `scripts/motion_blur.gdshader` — 이동 속도·시점 회전·돌진·파기 스윙에 반응하는 화면공간 모션 블러 (`CanvasLayer 1`, HUD는 레이어 2라 선명)
- `textures/` — PBR 텍스처 2K/1K 세트
  - **실사 사진 스캔(CC0)**: `woodchip_albedo/normal/roughness/ao.png` (ambientCG **WoodChips002**, https://ambientcg.com/view?id=WoodChips002, CC0 1.0), `concrete_albedo/normal/roughness/ao.png` (ambientCG **Concrete031**, https://ambientcg.com/view?id=Concrete031, CC0 1.0), `steel_bare_*` (**Metal038**), `painted_steel_*` (**PaintedMetal014**), `painted_yellow_*` (**PaintedMetal009**), `corr_steel_*` (**CorrugatedSteel003**), `wood_grain_*` (**Wood049**) — 모두 ambientCG CC0 1.0, 1K JPG→PNG(알베도·NormalGL 1024 RGB, 러프니스 512 L). 노멀 맵은 OpenGL(NormalGL, Y+) 규격이며 러프니스·AO는 L8 그레이스케일입니다.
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
- `1` 장비 투입(파쇄기), `2` 불도저 돌진, `3` 자동 파기, `R` 투입구에 쏟기(미니 캐리어/전동 덤프 카트 장착 시 조기 투입), `F` 클립 줍기, `G` 출하, `L` KO/EN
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
