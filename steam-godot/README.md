# 10억 톤 우드칩빼서 클립찾기 — Godot 4.3 Forward+ (Steam PC판)

웹판(`www/beach-500-3d/index.html`, 버전 `20270102-1434`, 커밋 `32a4244`)을 Godot 4.3
`Forward+`로 1:1 이식한 스팀용 프로젝트입니다.

## 구조

- `scenes/Main.tscn` → `scripts/Main.gd` (단일 진입 스크립트, 전부 코드로 월드·UI·효과 생성)
- `textures/` — 절차적 PBR 텍스처 (`woodchip_*`, `concrete_*`, `corrugated_*`, `asphalt_*`, `belt_*`, `gravel_albedo.png`, `sky_airy.jpg`, `site-sky.jpg`)
- `tools/gen_textures.py` — 위 텍스처를 다시 뽑는 시드 고정 생성기 (`python3 tools/gen_textures.py`, Pillow + NumPy)
- `tools/check_gdscript.py` — 엔진 없이 돌리는 정적 검증기 (탭 들여쓰기, 괄호 균형, `res://` 경로, Godot 3 문법, 헬퍼 참조)
- `export_presets.cfg` — Windows Desktop 프리셋 (`build/OneBillionWoodchips.exe`, `embed_pck=true`)
- `GITHUB_WORKFLOW_build-godot-win.yml` — GitHub Actions에서 Godot 4.3.0 + Windows 템플릿으로 `.exe` 자동 빌드
  (이 파일을 저장소의 `.github/workflows/build-godot-win.yml`로 한 번 붙여 넣으면 됩니다)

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
