# 10억 톤 우드칩빼서 클립찾기 — Godot 4.3 Forward+ (Steam PC판)

웹판(`www/beach-500-3d/index.html`, 버전 `20270102-1434`, 커밋 `32a4244`)을 Godot 4.3
`Forward+`로 1:1 이식한 스팀용 프로젝트입니다.

## 구조

- `scenes/Main.tscn` → `scripts/Main.gd` (단일 진입 스크립트, 전부 코드로 월드·UI·효과 생성)
- `scripts/motion_blur.gdshader` — 이동 속도·시점 회전·돌진·파기 스윙에 반응하는 화면공간 모션 블러 (`CanvasLayer 1`, HUD는 레이어 2라 선명)
- `textures/` — 절차적 PBR 텍스처 (`woodchip_*` 2048, `concrete_*` 2048, `asphalt_*` 1024, `corrugated_*`, `belt_*`, `gravel_albedo.png`, `sky_airy.jpg`, `site-sky.jpg`). 러프니스 맵은 L8 그레이스케일 PNG.
- `tools/gen_textures.py` — 위 텍스처를 다시 뽑는 시드 고정 생성기 (`python3 tools/gen_textures.py`, Pillow + NumPy)
- `tools/check_gdscript.py` — 엔진 없이 돌리는 정적 검증기 (탭 들여쓰기, 괄호 균형, `res://` 경로, Godot 3 문법, 헬퍼 참조)
- `export_presets.cfg` — Windows Desktop 프리셋 (`build/OneBillionWoodchips.exe`, `embed_pck=true`)
- `GITHUB_WORKFLOW_build-godot-win.yml` — GitHub Actions에서 Godot 4.3.0 + Windows 템플릿으로 `.exe` 자동 빌드
  (저장소의 `.github/workflows/build-godot-win.yml`가 `steam-godot/**` 푸시마다 실행)

## 실사 12단계 업그레이드 (2027-01-02)

1. 절차적 마이크로 디테일 — 우드칩 3072 슈퍼샘플→2048 (스플린터·섬유·톱밥 입자), 콘크리트 2048 (기공·골재·미세 균열), 아스팔트 1024 (2단계 골재)
2. 노멀 맵 강화 — `normal_scale` 우드칩 2.05~2.15, 콘크리트 1.45, 아스팔트 1.35
3. 러프니스 분리 — 우드칩 0.80~0.96 무광, 강철 빔·호퍼 `metallic 0.85 / roughness 0.24~0.38`, 젖은 콘크리트 물웅덩이 0.08~0.18
4. AO — SSAO 반경 3.0·세기 3.6·파워 2.1·디테일 0.9 + 트럭·기둥·호퍼·자동운반기·우드칩 산 아래 접촉 AO 블롭
5. HDRI 하늘 — `energy_multiplier 1.4`, `background_energy_multiplier 1.25`, `radiance 512` + 창고 `ReflectionProbe`
6. 소프트 섀도 — 4K 4분할 섀도, `directional_shadow_blend_splits`, `shadow_blur 1.75`, bias 0.045
7. 반사 — `env.ssr_enabled` (max steps 64) + `ReflectionProbe(UPDATE_ONCE, box_projection)` + 공장 바닥 거울 물웅덩이
8. SSS — 우드칩 재질 `subsurf_scatter_enabled` (0.28) + 앰버 투과색·백라이트·림
9. GPUParticles3D — 공중 황금 먼지(240), 파기 임팩트 칩·톱밥 버스트(풀 4+4), 호퍼 투입구·트럭 적재함 톱밥 퍼프
10. 볼류메트릭 광선 — `volumetric_fog_density 0.0052`, `anisotropy 0.68`, `gi_inject 1.2`, 개방 셔터 6개 + 천창 6개 광선 섀프트
11. 모션 블러 — `motion_blur.gdshader` (정지 시 0, 이동·회전·돌진·스윙에만 반응)
12. 컬러 그레이드 — `adjustment_*` + 런타임 생성 32³ `ImageTexture3D` LUT (따뜻한 하이라이트·차가운 산업풍 섀도)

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
python3 tools/gen_textures.py
```
