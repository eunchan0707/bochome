extends Node3D
## 10억 톤 우드칩빼서 클립찾기 — Godot 4.3 Forward+ Steam Build
## Ported 1:1 (constants, economy, digging, slumping, trucks, skill tree) from
## beach-500-3d/index.html (version 20270102-1434, commit 32a4244) with
## photorealistic PBR materials, triplanar world-space woodchips and
## Forward+ GI/reflection lighting.

# ---------------------------------------------------------------------------
#  EXACT GAME CONSTANTS (from web index.html — do not change values)
# ---------------------------------------------------------------------------
const TOTAL_GRAINS: float = 1000000000000.0  # kg = 10억 톤
const TRUCKS := [
	{"idx": 0, "emo": "🛻", "name": "1톤 트럭", "en": "1t Truck", "cap": 1000.0, "pay": 5, "cost": 0, "scale": 1.023, "sub": "기본 · 1t ($5/차)", "sub_en": "Default · 1t ($5)"},
	{"idx": 1, "emo": "🚚", "name": "5톤 트럭", "en": "5t Truck", "cap": 5000.0, "pay": 30, "cost": 35, "scale": 1.287, "sub": "5t ($30/차)", "sub_en": "5t ($30/load)"},
	{"idx": 2, "emo": "🚛", "name": "15톤 덤프", "en": "15t Dump", "cap": 15000.0, "pay": 85, "cost": 160, "scale": 1.485, "sub": "15t ($85/차)", "sub_en": "15t ($85/load)"},
	{"idx": 3, "emo": "🚛", "name": "25톤 덤프", "en": "25t Dump", "cap": 25000.0, "pay": 140, "cost": 650, "scale": 1.650, "sub": "25t ($140/차)", "sub_en": "25t ($140/load)"},
	{"idx": 4, "emo": "🚛", "name": "50톤 트레일러", "en": "50t Trailer", "cap": 50000.0, "pay": 200, "cost": 1800, "scale": 1.72, "sub": "50t ($200/차)", "sub_en": "50t ($200/load)"},
	{"idx": 5, "emo": "🚧", "name": "450톤 초대형 광산 덤프", "en": "450t Mega Haul Truck", "cap": 450000.0, "pay": 1000, "cost": 3000, "scale": 1.95, "sub": "450t ($1,000/차)", "sub_en": "450t ($1,000/load)"},
]
const CONVEYOR_LANES := [
	{"idx": 0, "x": -28.0, "emo": "🏗️", "name": "1호기 컨베이어", "en": "Conveyor #1", "sub": "기본 상차 레인", "sub_en": "Default loading bay", "cost": 0},
	{"idx": 1, "x": -6.0, "emo": "🏗️", "name": "2호기 컨베이어", "en": "Conveyor #2", "sub": "2레인 동시 상차·출하!", "sub_en": "2-lane simultaneous ship!", "cost": 130},
	{"idx": 2, "x": 16.0, "emo": "🏗️", "name": "3호기 컨베이어", "en": "Conveyor #3", "sub": "3레인 풀가동 동시 출하!", "sub_en": "3-lane full convoy!", "cost": 480},
]
const CONTAINERS := [
	{"idx": 0, "emo": "🪣", "name": "10L 양동이", "en": "10L Bucket", "cap": 20.0, "cost": 0, "sub": "기본 · 20kg", "sub_en": "Default · 20kg"},
	{"idx": 1, "emo": "🛒", "name": "외바퀴 구루마", "en": "Wheelbarrow", "cap": 150.0, "cost": 45, "sub": "150kg 적재", "sub_en": "150kg cap"},
	{"idx": 2, "emo": "🚜", "name": "무한궤도 미니 캐리어", "en": "Tracked Mini Carrier", "cap": 500.0, "cost": 120, "sub": "500kg 적재", "sub_en": "500kg cap"},
	{"idx": 3, "emo": "🚜", "name": "대형 무한궤도 캐리어", "en": "Large Tracked Carrier", "cap": 1500.0, "cost": 450, "sub": "1.5t 적재", "sub_en": "1.5t cap"},
	{"idx": 4, "emo": "🚛", "name": "전동 덤프 카트", "en": "Electric Dump Cart", "cap": 3000.0, "cost": 1200, "sub": "3.0t 적재", "sub_en": "3.0t cap"},
	{"idx": 5, "emo": "🚛", "name": "중형 트랙 덤퍼", "en": "Medium Track Dumper", "cap": 6000.0, "cost": 2600, "sub": "6.0t 적재", "sub_en": "6.0t cap"},
]
const CLIP_TIERS := [
	{"idx": 0, "emo": "🪵", "name": "나무 클립", "en": "Wood Clip", "bonus_txt": "입문 티어", "bonus_en": "Starter Tier", "coin_bonus": 0.0, "dig_mult": 1.0, "col": Color(0.63, 0.38, 0.03), "metal": 0.08, "rough": 0.88, "emis": Color(0.17, 0.09, 0.0), "ring_col": Color(0.85, 0.47, 0.02)},
	{"idx": 1, "emo": "📎", "name": "철제 클립", "en": "Steel Clip", "bonus_txt": "영구 동전 +30%", "bonus_en": "Perm Coins +30%", "coin_bonus": 0.3, "dig_mult": 1.0, "col": Color(0.89, 0.91, 0.94), "metal": 0.92, "rough": 0.22, "emis": Color(0.12, 0.16, 0.23), "ring_col": Color(0.58, 0.64, 0.71)},
	{"idx": 2, "emo": "🥈", "name": "은 클립", "en": "Silver Clip", "bonus_txt": "영구 동전 +60%", "bonus_en": "Perm Coins +60%", "coin_bonus": 0.6, "dig_mult": 1.0, "col": Color(0.97, 0.98, 0.99), "metal": 0.96, "rough": 0.14, "emis": Color(0.2, 0.25, 0.33), "ring_col": Color(0.89, 0.91, 0.94)},
	{"idx": 3, "emo": "🥇", "name": "금 클립", "en": "Gold Clip", "bonus_txt": "영구 동전 +100%", "bonus_en": "Perm Coins +100%", "coin_bonus": 1.0, "dig_mult": 1.0, "col": Color(0.98, 0.75, 0.14), "metal": 0.94, "rough": 0.16, "emis": Color(0.29, 0.19, 0.0), "ring_col": Color(0.99, 0.88, 0.28)},
	{"idx": 4, "emo": "💎", "name": "다이아 클립", "en": "Diamond Clip", "bonus_txt": "영구 파기 ×1.5", "bonus_en": "Perm Dig ×1.5", "coin_bonus": 0.0, "dig_mult": 1.5, "col": Color(0.22, 0.74, 0.97), "metal": 0.88, "rough": 0.08, "emis": Color(0.05, 0.29, 0.43), "ring_col": Color(0.49, 0.83, 0.99)},
	{"idx": 5, "emo": "👑", "name": "전설의 왕클립", "en": "King Clip", "bonus_txt": "도감 올클리어!", "bonus_en": "All Cleared!", "coin_bonus": 1.0, "dig_mult": 1.5, "col": Color(0.99, 0.88, 0.28), "metal": 0.95, "rough": 0.12, "emis": Color(0.44, 0.25, 0.07), "ring_col": Color(0.96, 0.45, 0.71)},
]
const WEAPONS := [
	{"idx": 0, "emo": "⛏️", "name": "대형 각삽", "en": "Big Spade", "desc": "한 번에 15kg씩 크게", "cost": 10, "gps": 60.0, "tap": 15.0, "rad": 0.92, "depth": 0.16, "reach": 4.6, "col": Color(0.28, 0.33, 0.40)},
	{"idx": 1, "emo": "🪏", "name": "와이드 우드칩 푸셔", "en": "Wide Woodchip Pusher", "desc": "넓은 푸셔 블레이드로 한 번에 25kg씩 밀어내기", "cost": 45, "gps": 100.0, "tap": 25.0, "rad": 1.42, "depth": 0.20, "reach": 5.2, "col": Color(0.85, 0.47, 0.02)},
	{"idx": 2, "emo": "🌀", "name": "공기 흡입기", "en": "Air Vacuum", "desc": "산업용 진공 호스로 한 번에 300kg씩 빨아내기", "cost": 350, "gps": 2143.0, "tap": 300.0, "rad": 1.65, "depth": 0.45, "reach": 6.2, "col": Color(0.85, 0.61, 0.09)},
	{"idx": 3, "emo": "⛏️", "name": "미니 굴착기", "en": "Mini Excavator", "desc": "무한궤도 굴착기로 한 번에 800kg씩 굴착", "cost": 750, "gps": 5714.0, "tap": 800.0, "rad": 1.90, "depth": 0.55, "reach": 6.8, "col": Color(0.85, 0.61, 0.09)},
	{"idx": 4, "emo": "🦾", "name": "집게 굴착기", "en": "Grapple Excavator", "desc": "우드그랩 집게로 한 번에 1,200kg 집어 상차", "cost": 1300, "gps": 8571.0, "tap": 1200.0, "rad": 2.10, "depth": 0.62, "reach": 7.2, "col": Color(0.85, 0.61, 0.09)},
	{"idx": 5, "emo": "🚜", "name": "휠로더", "en": "Wheel Loader", "desc": "대형 타이어 4짝 휠로더로 한 번에 2,000kg 퍼올리기", "cost": 2100, "gps": 14286.0, "tap": 2000.0, "rad": 2.40, "depth": 0.72, "reach": 7.8, "col": Color(0.85, 0.61, 0.09)},
]
const HAND_UPG := [
	{"id": "holdPick", "emo": "⚡", "name": "연속 작업 속도", "en": "Hold Speed", "desc": "꾹 누르기·자동 속도 +10% (최대 5단계)", "sub": "속도 +0%", "sub_en": "Speed +10%/lv", "base": 20, "mult": 1.55, "max": 5},
	{"id": "autoToggle", "emo": "🔁", "name": "자동 파기 토글", "en": "Auto Dig Toggle", "desc": "손 떼고 있어도 알아서 계속 파기!", "sub": "자동 ON/OFF", "sub_en": "Auto ON/OFF", "base": 35, "mult": 1.0, "max": 1},
	{"id": "dualWield", "emo": "🤲", "name": "쌍수 장착 (영구)", "en": "Dual Wield (Perm)", "desc": "양손에 도구 착용! 효율 영구 ×2배!", "sub": "효율 ×2", "sub_en": "Efficiency ×2", "base": 400, "mult": 1.0, "max": 1},
	{"id": "biggerArea", "emo": "⭕", "name": "범위·효율 확장", "en": "Wide Reach", "desc": "도구 반경 +12%, 초당 제거량 +25%", "sub": "반경+12%·효율+25%", "sub_en": "Rad+12%·Eff+25%", "base": 25, "mult": 1.58, "max": 10},
]
const ANIMALS := [
	{"idx": 0, "emo": "🤖", "name": "미니 로더 드론", "en": "Mini Loader Drone", "desc": "투입 시 주변 우드칩을 깎아 파쇄 (18kg)", "cost": 35, "eat_gps": 8000.0, "boom": 18000.0, "rad": 1.7, "col": Color(0.96, 0.62, 0.04), "sc": 0.78},
	{"idx": 1, "emo": "🚜", "name": "스키드로더", "en": "Skid Loader", "desc": "더 넓고 깊게 밀어내며 파쇄 (55kg)", "cost": 110, "eat_gps": 18000.0, "boom": 55000.0, "rad": 2.3, "col": Color(0.92, 0.70, 0.05), "sc": 1.00},
	{"idx": 2, "emo": "💥", "name": "유압 브레이커 포", "en": "Hydraulic Breaker", "desc": "대형 충격파로 대량 붕괴 (160kg)", "cost": 260, "eat_gps": 42000.0, "boom": 160000.0, "rad": 3.1, "col": Color(0.28, 0.33, 0.40), "sc": 1.28},
]
const ANIMAL_UPG := [
	{"id": "animal_cd", "emo": "⏱️", "name": "가동률 증설", "en": "Cycle Boost", "desc": "장비 투입 쿨타임 -15%", "sub": "쿨타임 -15%", "sub_en": "CD -15%", "base": 45, "mult": 1.65, "max": 4},
	{"id": "animal_multi", "emo": "🎯", "name": "동시 투입", "en": "Multi Deploy", "desc": "한 번에 추가 장비 +1기 투입", "sub": "동시 +1기", "sub_en": "+1 unit", "base": 75, "mult": 1.85, "max": 3},
	{"id": "animal_boom", "emo": "💥", "name": "파쇄 출력", "en": "Crush Power", "desc": "파쇄 반경·제거량 +25%", "sub": "폭발 +25%", "sub_en": "Blast +25%", "base": 60, "mult": 1.65, "max": 5},
	{"id": "animal_red", "emo": "🔥", "name": "터보 과부하", "en": "Turbo Overdrive", "desc": "2%(강화 시 +2%) 확률 3배 출력 과부하!", "sub": "2%+ 거대 3배", "sub_en": "2% 3x power", "base": 90, "mult": 1.9, "max": 3},
]
const SPECIAL_UPG := [
	{"id": "charge", "emo": "⚡", "name": "불도저 돌진", "en": "Dozer Dash", "desc": "전방 최대 20m 관통! 최대 500kg 급속 제거", "sub": "20m·500kg", "sub_en": "20m · 500kg", "base": 45, "mult": 1.0, "max": 1},
	{"id": "charge_cd", "emo": "🔧", "name": "유압 부스터", "en": "Hydro Booster", "desc": "돌진 쿨타임 -18% & 작업 폭 확장", "sub": "쿨타임 -18%", "sub_en": "CD -18%", "base": 55, "mult": 1.65, "max": 4},
	{"id": "aura", "emo": "🌀", "name": "집진 흡입기", "en": "Dust Vacuum", "desc": "5초마다 내 주변 잔여 우드칩 자동 흡입", "sub": "5초 자동 흡입", "sub_en": "Auto suck 5s", "base": 90, "mult": 1.75, "max": 5},
	{"id": "detector", "emo": "📡", "name": "금속탐지기", "en": "Metal Detector", "desc": "클립과 금속 아이템에 삐삐 반응!", "sub": "클립·금속 반응", "sub_en": "Beep near metal", "base": 5000, "mult": 1.0, "max": 1},
	{"id": "golden", "emo": "🪙", "name": "동전 회수 숙련", "en": "Coin Recovery", "desc": "우드칩 속 동전 보상 +30%", "sub": "동전 +30%", "sub_en": "Coins +30%", "base": 30, "mult": 1.62, "max": 10},
	{"id": "crate_rate", "emo": "📦", "name": "현장 보급 수색", "en": "Supply Search", "desc": "우드칩 속 드랍 아이템 탐색 보너스", "sub": "탐색 보너스", "sub_en": "Drop bonus", "base": 50, "mult": 1.7, "max": 6},
	{"id": "crate_dur", "emo": "⏳", "name": "장비 내구성 강화", "en": "Durability", "desc": "버프 지속시간 +20% (기본 30초)", "sub": "버프 +20%", "sub_en": "Buff +20%", "base": 65, "mult": 1.75, "max": 5},
]

# Terrain / world layout — 21625 FINAL WIDE layout.
# Heightfield grid: 1 m cells. X keeps its 128 m span (-64..+64); Z is extended south to +112 so the
# FULL round 44.3 m woodchip pile centered at (-6, +52) (skirt z = +7.7 .. +96.3, x = -50.3 .. +38.3)
# fits completely with zero cut and zero retaining wall. ROAD 3's south edge is at z = -15.5, leaving
# a clean 23.2 m wide flat concrete apron between the road and the pile's north skirt (z = +7.7).
const M_SEG_X: int = 148
const M_SEG_Z: int = 176
const STRIDE: int = 149
const ROWS: int = 177
const GRID_X0: float = -80.0
const GRID_Z0: float = -64.0
const GRID_X1: float = 68.0
const GRID_Z1: float = 112.0
# --- 27 m WIDE low pile (fullpile27_v1): same woodchip volume as the old 44 m cone, spread far wider
#     left/right (X semi-axis 72 m) and slightly south (Z semi-axis 46 m): peak ~27 m at (-6, 53.7),
#     skirt x = -77.5 .. +65.5 (144 m wide), z = +8.0 .. +99.4 (91 m deep).
const PILE_CENTER := Vector2(-6.0, 53.7)
const PILE_RADIUS: float = 46.0          # Z semi-axis (north-south skirt radius)
const PILE_RADIUS_X: float = 72.0        # X semi-axis (left-right)
const PILE_HEIGHT: float = 27.45         # peak height before the natural ridge noise (~27.0 m grid peak)
const PILE_EXP: float = 1.32             # wide conical profile exponent (same shape language as before)
const PILE_NOISE: float = 0.55           # ridge noise amplitude factor (kept inside 26.5..28.0 m)
const TERRAIN_VER: String = "fullpile27_v1"
const H_MIN: float = -0.5
const H_SPAN: float = 52.0
const W_X0: float = -96.0
const W_X1: float = 100.0
const W_Z0: float = -78.0
const W_Z1: float = 108.0
const PLAYER_MIN_X: float = -92.0
const PLAYER_MAX_X: float = 94.0
const PLAYER_MIN_Z: float = -74.0
const PLAYER_MAX_Z: float = 104.0
# --- solid structure collision: the player is a vertical cylinder of this radius in the XZ plane.
#     Structures (hoppers, low conveyor intakes, cyclone tank, hose reel, trucks, carriers) push the
#     player circle out along the shortest normal — pure math, no physics engine, zero lag, and the
#     tangential motion is kept so you slide along walls instead of getting stuck.
const PLAYER_COL_R: float = 0.42
# A conveyor belt may be walked UNDER once its centreline is at least this high (truss underside
# clears the player). Below this height the intake run is a solid collider.
const BELT_WALK_UNDER_H: float = 3.9
const DBG_LOG_PATH: String = "user://crash_debug.log"
# 리스폰: directly behind the middle hopper (2호기 투입구, z = -5.0 / back edge ~-3.4), facing straight
# NORTH (yaw 0) with a slight upward tilt (+0.08) -> 3 staggered conveyors, the 3 horizontal roads and
# the giant 188 m x 35.3 m north-wall 田 CCTV monitor all straight ahead.
const SPAWN_POS := Vector3(-6.0, 2.3, 2.5)
const SPAWN_YAW: float = 0.0
const SPAWN_PITCH: float = 0.08
const W_H: float = 52.0
const W_LOWER_H: float = 8.0
const GATE_HALF: float = 4.6
const GATE_TOP: float = 9.2
# `ㅣㅣㅣ` 3 SHORT STAGGERED VERTICAL CONVEYORS centred in front of the pile + 3 HORIZONTAL TRUCK ROADS
#   Lane 1 (x = -28, left)   = LONGEST  (53 m) -> Road #1 at z = -58 (farthest north)
#   Lane 2 (x =  -6, centre) = MEDIUM   (35 m) -> Road #2 at z = -40
#   Lane 3 (x = +16, right)  = SHORTEST (17 m) -> Road #3 at z = -22 (closest to the woodchip mountain)
# All three belts start at the SAME hopper line directly in front of the pile (intake z = -5.0, y = 0.85)
# and rise 10.5 m to their staggered exit chutes. Every road runs straight along X (left -> right) 18 m
# apart through the full factory (west entrance gate -> east exit gate, one-way +X only); the truck on
# road i parks at bay_x = conveyor i's x directly under its 90° head transfer chute.
const BELT_INTAKE := Vector3(-28.0, 0.85, -5.0)
const BELT_EXIT := Vector3(-28.0, 11.35, -58.0)
const CONV_INTAKE_Y: float = 0.85
const CONV_EXIT_Y: float = 11.35
const CONV_INTAKE_Z: float = -5.0
const CONV_EXIT_Z: float = -58.0
const LANE_EXIT_Z := [-58.0, -40.0, -22.0]
const LANE_ROAD_Z := [-58.0, -40.0, -22.0]
# ONE-WAY DRIVE-THROUGH: every horizontal road now spans the whole factory floor from the WEST
# entrance shutters (x = W_X0 = -96) to the EAST exit shutters (x = W_X1 = 100): trucks enter from
# the left, drive straight +X under their conveyor's 90° head chute and exit right with zero reversing.
const LANE_ROAD_X0 := [-96.0, -96.0, -96.0]
const ROAD_HALF_W: float = 6.5
const EAST_GATE_HALF: float = 6.5
const WEST_GATE_HALF: float = 6.5
const DEPART_MAX_X: float = 108.0
# NO retaining wall and NO pile cut: the FULL round 44.3 m woodchip pile sits at PILE_CENTER = (-6, +52)
# -> skirt spans z = +7.7 .. +96.3, leaving a clean 23.2 m wide woodchip-free flat concrete apron
# south of ROAD 3's south edge (z = -15.5). The factory floor is extended south (W_Z1 = 108) so the
# whole round pile fits inside with room to spare.
# 90° head transfer chute / lengthwise feeder belt at the top exit of every conveyor (Option 1):
# turns the arriving woodchips +90° so they ride +X along the road axis (rear -> front over the bed).
const CHUTE_START_DX: float = 1.05
const CHUTE_LEN: float = 2.1
const CHUTE_TILT: float = 0.17453293
const CHUTE_START_Y: float = 10.95
# --- Fixed Cyclone Vacuum System (고정 진공흡입기) — DEAD CENTRE between 투입구 3 (16, -5) and the
#     woodchip pile's north edge (z = +7.7), on the clean flat concrete apron south of the pile:
#     cyclone at (20, 1.8), motorized hose reel 4.7 m to its west at (15.3, 1.8). Measured world bounds:
#     reel x 14.04..16.89 / z 0.52..2.97, tank x 17.04..22.96 / z -0.76..4.36, hopper 3 body ends at
#     z = -1.086 -> 0.33 m clear of the tank leg pads and 1.60 m clear of the reel; pile concrete skirt
#     starts z = 7.04 (height > 0.25) at the pile's north tip -> 2.68 m worst-case clear, and 12.9 m
#     clear at x = 20 where the round skirt only reaches z = 17.25; carrier slot 3 (5, -9) is 18.5 m away. All flat
#     concrete h = 0.000. The z midpoint of 투입구 3 (z = -5) and the pile north edge (z = +7.7) is 1.35.
const CYCLONE_POS := Vector3(20.0, 0.0, 1.8)
const CYCLONE_INTAKE := Vector3(16.8, 6.6, 1.8)
const CYCLONE_SPOUT_Y: float = 2.5
# Fixed cyclone tank INTERNAL BUFFER: the vacuum keeps sucking into the tank up to 10,000 kg (10t) even
# when no empty carrier is parked under the spout; the instant a carrier parks under the spout the
# buffer discharges into it automatically (1:1 kg). Suction pauses only when this buffer is full.
const CYCLONE_BUF_MAX: float = 10000.0
const HOSE_MAX_LEN: float = 100.0
# --- carrier fleet: 1..3 conveyor-lane carriers + purchasable extra carriers (max 9 total). The extra
#     carrier price follows the equipped carrier tier: buy = CONTAINERS[container_idx]["cost"],
#     sell refund = 50% of that (mini 500kg $120/$60, large 1.5t $450/$225, e-dump 3.0t $1,200/$600,
#     medium track dumper 6.0t $2,600/$1,300).
const MAX_CARRIERS: int = 9
const EXTRA_CARRIER_COST: int = 120      # tier-2 (mini 500kg) base price; live price = _extra_carrier_cost()
const EXTRA_CARRIER_SELL: int = 60       # tier-2 50% refund; live refund = _extra_carrier_sell()
# --- direct cyclone -> belt transfer pipes (직결 배관): $3,000 per lane, 300 kg/s each, 1:1 from tank
const PIPE_COST: int = 3000
const PIPE_FLOW_KG_S: float = 300.0
# --- auto-ship (자동 출하): $1,000 one-time unlock — full trucks dispatch automatically
const AUTO_SHIP_COST: int = 1000
# --- Motorized steel hose reel (전동 호스 감개) standing on the flat concrete right beside the cyclone
#     tank. Drum axle runs along X; the flexible hose leaves the drum bottom and passes the pile-side
#     fairlead feed exit `HOSE_REEL_EXIT`; the rigid connector pipe rises from the +X hub end straight
#     into the cyclone's raw-chip intake flange (CYCLONE_INTAKE at 16.8, 6.6, 1.8).
const HOSE_REEL_POS := Vector3(15.3, 0.0, 1.8)
const HOSE_REEL_AXLE_H: float = 1.55
const HOSE_REEL_CORE_R: float = 0.30      # bare drum core radius
const HOSE_REEL_FULL_R: float = 0.93     # fully wound coil outer radius (inside the 1.14 flange discs)
const HOSE_REEL_FLANGE_R: float = 1.14
const HOSE_REEL_WIDTH: float = 1.20
const HOSE_REEL_COIL_D: float = 0.18     # stored hose coil diameter used for the constant-volume winding (100 m fits FULL_R 0.93)
const HOSE_REEL_PACK: float = 0.86        # coil packing factor
const HOSE_REEL_EXIT := Vector3(14.15, 0.56, 1.8)   # flexible hose feed exit (fairlead) on the pile side
# Single continuous smooth extruded hose tube (ONE ArrayMesh, 1 draw call): 60 spline stations x 12
# radial sides, built with a parallel-transport (Bishop) frame along the tangent -> zero twists,
# zero gaps, zero floating domino cylinders. The hose leaves the hand, droops straight down to the
# woodchip surface and drapes along the actual terrain (centerline = _get_height_at + 0.14) to the reel.
const HOSE_STATIONS: int = 60
const HOSE_RADIAL: int = 12
const HOSE_R_HAND: float = 0.070     # hose radius at the handheld vacuum nozzle coupling
const HOSE_R_TANK: float = 0.150     # hose radius at the motorized hose reel fairlead
const HOSE_DRAPE_CLEAR: float = 0.14  # gravity-draped hose centerline height above terrain (_get_height_at + 0.14)
const HOSE_DROP_REACH: float = 0.55   # horizontal drift while the hose droops straight down from the hand
const HOSE_REEL_RISE_RUN: float = 0.90  # horizontal run of the short final rise into the reel fairlead
# Rear hose port of the handheld vacuum canister in viewmodel tool-model space (VacCanister front collar)
const HOSE_HAND_LOCAL := Vector3(0.27, -0.185, 0.30)   # viewmodel rear handle coupling (camera space ~ (0.73,-0.57,-0.44): right + DOWN + behind the eye, never in the centre view)
# --- Overhead hose boom arm (공중 호스 붐대): slewing jib on top of the cyclone stand (~10 m up)
#     pointing toward the player; the flexible hose hangs from the boom tip down to the nozzle, kept
#     high above the flat apron (carriers drive freely underneath) and above the woodchip pile.
# --- OVERHEAD BRIDGE-CRANE VACUUM HOSE (천장 크레인 집진 호스) ---
# Two runway I-beams along X at the ceiling (y = CRANE_RAIL_Y): runway A passes directly over the
# cyclone at z = CYCLONE_POS.z = 1.8 (the vertical dust riser column rises from the cyclone top to
# it), runway B at z = CRANE_RUNWAY_BZ = 100 near the south wall. A bridge girder spans the two
# runways along Z and travels along X; the trolley rides the bridge along Z, so the hose outlet
# always hovers above the player's shoulder (offset right + behind by yaw). A festoon (U-loop cable
# carrier) runs along runway A from the feed to the bridge end, then along the bridge to the trolley.
const CRANE_RAIL_Y: float = 42.2            # runway rail top / bridge girder bottom (ceiling truss bottom 49.29 -> clear)
const CRANE_GIRDER_TOP_Y: float = 42.8      # top of the bridge girder
const CRANE_RUNWAY_AZ: float = 1.8         # runway A Z (= CYCLONE_POS.z): feed point straight above the cyclone
const CRANE_RUNWAY_BZ: float = 100.0       # runway B Z (near the south wall, clear of the shredder trestle 102)
const CRANE_RAIL_X0: float = -78.0          # runway X span
const CRANE_RAIL_X1: float = 66.0
const CRANE_FEED_X: float = 20.0           # fixed hose feed on runway A (= CYCLONE_POS.x)
const CRANE_RISER_TOP_Y: float = 41.3      # riser collar under runway A
const CRANE_TROLLEY_OUT_Y: float = 41.2    # hose outlet under the trolley
const CRANE_FESTOON_SAG: float = 0.85      # festoon U-loop drop below the track (m)
const CRANE_TROLLEY_OFF_R: float = 0.86     # trolley sits this far RIGHT of the player (shoulder side)
const CRANE_TROLLEY_OFF_B: float = 0.78     # ... and this far BEHIND the player -> never in front of the camera
const CRANE_TROLLEY_FOLLOW: float = 12.0    # trolley follow rate (1/s) -> lag at 8.6 m/s walk = 0.72 m
const HOSE_PILE_CLEAR: float = 0.02                # tight surface contact gap above (local max terrain + hose radius)
const HOSE_APRON_MIN_Y: float = 4.05               # min hose centreline height over flat concrete apron (m)
const HOSE_NORMAL_R: float = 0.11                  # mean hose radius for clearance math
const HOSE_KINK_MAX_DEG: float = 24.0              # max bend between adjacent hose stations (no sharp V-kink)
const HOSE_U_RADIUS: float = 0.58                  # radius of the surface-resting U at the worker's feet
const HOSE_LOW_SPAN: float = 3.4                   # lowest arc span (m) that gets dense 0.2 m station spacing
# --- 45 random woodchip pickups (fullpile27 item rework): 3 auto-loader tiers x10 + booster x10 + bomb x5
const PICKUP_TOTAL: int = 45
const HAUL_SMALL_KG: float = 5000.0        # small auto-loader = 5 t
const HAUL_MID_KG: float = 15000.0         # mid auto-loader = 15 t
const HAUL_BIG_KG: float = 40000.0         # large auto-loader = 40 t
const BOOST_MULT: float = 3.0              # booster: all work speed x3
const BOOST_DUR: float = 30.0              # ... for 30 s (base, before crate_dur +20%/lv)
const BOOST_STACK_MAX: float = 180.0       # stacked booster pickups extend the timer up to this
const BOMB_EVAP_KG: float = 1000000.0      # bomb: 1,000 t evaporate (1,000,000 kg), zero reward
const BOMB_CRATER_R: float = 7.0           # wide crater radius (m)
const BOMB_CRATER_PASSES: int = 4          # repeated carve passes -> deep bowl
# --- lowered top shredder / discharge chute (fits the 27 m pile: was housing 46.5 / chute 44.8 on the 44 m pile)
const SHRED_HOUSING_Y: float = 31.70               # shredder housing centre height (south wall, x = PILE_CENTER.x)
const SHRED_CHUTE_Y: float = 30.00                 # chute centreline height at SHRED_CHUTE_CZ (bottom clears the peak by ~0.3 m)
const SHRED_CHUTE_CZ: float = 77.6                 # chute midpoint Z (runs z = 53.6 .. 101.6)
const SHRED_CHUTE_LEN: float = 48.0
const SHRED_CHUTE_TILT: float = -0.055             # rad: mouth (south, z=53.6) is 2.6 m lower than the wall end
const SPOUT_POUR_TIME: float = 0.5                 # falling-chip stream linger per load discharge (s)
const SPOUT_STREAM_N: int = 64                     # falling woodchip chunks
# Hand tools (막삽/각삽/푸셔) only load the carrier when the player stands within this horizontal range of it
const HAND_LOAD_MAX_DIST: float = 8.0
# --- Fixed flat-concrete waiting slots for the autonomous tracked carriers around the pile foot
#     (>= 2.6 m apart, dedicated non-overlapping direct lanes to each carrier's own hopper)
const CARRIER_SLOTS := [
	Vector3(-42.0, 0.0, -9.0), Vector3(-17.0, 0.0, -9.0), Vector3(5.0, 0.0, -9.0),
	Vector3(-54.0, 0.0, -9.0), Vector3(-36.0, 0.0, -9.0), Vector3(-1.5, 0.0, -9.0),
	Vector3(31.0, 0.0, -9.0), Vector3(38.0, 0.0, -9.0), Vector3(48.0, 0.0, -9.0),
]
# --- Cyclone continuous carrier flow: staging queue lined up behind the spout waypoint (20, 5.9) on
#     the flat concrete apron south of the pocket, and the off-street hold point on each hopper drop
#     column where a carrier that just dumped waits for its turn to run back to the spout/queue.
const VAC_SPOUT_WAYPOINT_Z: float = 5.9
const VAC_HOLD_Z: float = 2.0
# Staging queue lane: runs EAST along z = VAC_QUEUE_Z from the spout waypoint (20, 5.9) over the open
# apron (x = 20 + gap*k, k = 1..8) -> holds all 9 carriers on flat concrete clear of the pile/reel/tank.
const VAC_QUEUE_Z: float = 9.0
const VAC_DROP_Z: float = -2.55           # drop-bay Z (beside each hopper, west of its body)
const CARRIER_SPEED_MULT: float = 1.8     # autonomous carrier drive speed multiplier
# --- NORTH-WALL 16:9 2x2 4-CHANNEL CCTV JUMBOTRON (田) — centered on the factory's centre axis
#     x = -6.0 (same axis as the centre conveyor 2호기, the woodchip pile and the player spawn).
#     Overall cabinet 62.756 m x 35.3 m = EXACT 16:9 (x = -37.38 .. +25.38, y = 13.35 .. 48.65),
#     flush on the inner north wall face (z = W_Z0 + 0.74 = -77.26), facing +Z straight SOUTH.
#     Inner screen 58.844 m x 33.10 m = exact 16:9; each of the 4 quad screens 29.422 m x 16.55 m
#     = exact 16:9, driven by a live 960x540 SubViewport (exact 16:9 -> zero stretching on every
#     channel). Dark steel bezel frame, industrial and clean on the bare north wall.
const CCTV_JUM_X: float = -6.0
const CCTV_JUM_Z: float = W_Z0 + 0.74  # flush on the NORTH wall inner face (-77.6), facing +Z SOUTH
const CCTV_JUM_Y: float = 31.0         # y = 13.35 .. 48.65: above the road clearance line, below the truss
const CCTV_BEZEL: float = 1.1          # top / bottom steel bezel rail thickness (m)
const CCTV_OUT_H: float = 35.3         # outer cabinet height (y = 13.35 .. 48.65)
const CCTV_OUT_W: float = 62.75556     # = 35.3 * 16 / 9 -> outer cabinet EXACT 16:9
const CCTV_INNER_H: float = 33.1       # = OUT_H - 2 * BEZEL
const CCTV_INNER_W: float = 58.84444   # = INNER_H * 16 / 9 -> inner screen EXACT 16:9
const CCTV_QUAD_W: float = 29.42222    # = INNER_W / 2
const CCTV_QUAD_H: float = 16.55       # = INNER_H / 2 (29.42222 / 16.55 = 1.7778 = 16:9)
const CCTV_QUAD_GAP: float = 0.0       # zero gap: quadrants tile the screen exactly, crosshair dividers on top
const CCTV_BEZEL_H: float = 1.95556    # side steel bezel rail width = (OUT_W - INNER_W) / 2
const CCTV_VP_SIZE := Vector2i(960, 540)   # 960 / 540 = 16 / 9 -> exact match with every wall quad
const CCTV_SPECS := [
	# CH1-CH3 (top-left / top-right / bottom-left): per-lane ELEVATED 3/4 diagonal load-bay cameras
	# (south-west, looking ~58 deg DOWN into the open dump bed from higher Y). The live framing box
	# covers the whole truck + the overhead conveyor head chute and auto-fits every tier
	# (1t..450t) inside the 16:9 feed with clean breathing room — see _update_cctv_bed_cam().
	{"name": "CH1", "ko": "CH1 · 1호기 트럭 적재함", "en": "CH1 · Lane 1 Truck Bed",
		"cap_ko": "1호기 슈트에서 적재함으로 쏟아지는 우드칩 — 적재 높이와 출발까지 한눈에", "cap_en": "Lane 1 close-up — woodchips pour in, watch the bed fill as the truck pulls away",
		"pos": Vector3(-26.4, 5.8, -44.7), "look": Vector3(-28.3, 5.1, -58.0), "up": Vector3.UP,
		"fov": 42.0, "ortho": 0.0, "rot": 0.0, "dyn": "bed", "lane": 0},
	# CH2 (top-right): 2호기 (lane 1) truck bed close-up; while lane 2 is still locked the live feed
	# shows the empty bay/road under a dark translucent NO SIGNAL badge (vanishes once unlocked).
	{"name": "CH2", "ko": "CH2 · 2호기 트럭 적재함", "en": "CH2 · Lane 2 Truck Bed",
		"cap_ko": "2호기 슈트에서 적재함으로 쏟아지는 우드칩 — 적재 높이와 출발까지 한눈에", "cap_en": "Lane 2 close-up — woodchips pour in, watch the bed fill as the truck pulls away",
		"pos": Vector3(-4.4, 5.8, -26.7), "look": Vector3(-6.3, 5.1, -40.0), "up": Vector3.UP,
		"fov": 42.0, "ortho": 0.0, "rot": 0.0, "dyn": "bed", "lane": 1,
		"lock_lane": 1, "nosig_ko": "2호기 미가동", "nosig_en": "LANE 2 OFFLINE"},
	# CH3 (bottom-left): 3호기 (lane 2) truck bed close-up; NO SIGNAL / 3호기 미가동 while lane 3 locked.
	{"name": "CH3", "ko": "CH3 · 3호기 트럭 적재함", "en": "CH3 · Lane 3 Truck Bed",
		"cap_ko": "3호기 슈트에서 적재함으로 쏟아지는 우드칩 — 적재 높이와 출발까지 한눈에", "cap_en": "Lane 3 close-up — woodchips pour in, watch the bed fill as the truck pulls away",
		"pos": Vector3(17.6, 5.8, -8.7), "look": Vector3(15.7, 5.1, -22.0), "up": Vector3.UP,
		"fov": 42.0, "ortho": 0.0, "rot": 0.0, "dyn": "bed", "lane": 2,
		"lock_lane": 2, "nosig_ko": "3호기 미가동", "nosig_en": "LANE 3 OFFLINE"},
	# CH4 (bottom-right): zoomed-in view from the 27 m woodchip pile peak looking down/north across the
	# front slope — the 3 stepped belts, the cyclone vacuum + hose reel, the worker and the 3 truck
	# lanes all in one frame. Re-framed for the new wide 27 m pile: camera sits 7.5 m above the peak
	# (y = 34.4, below the ceiling crane at 42.2) and renders layer 2 ONLY -> the CeilingRig (layer 9)
	# never blocks this feed.
	{"name": "CH4", "ko": "CH4 · 우드칩 꼭대기 확대 뷰", "en": "CH4 · Woodchip Peak Zoom View",
		"cap_ko": "27m 우드칩 산 꼭대기에서 내려다본 전경 — 계단식 벨트 3줄 · 흡입기 · 호스 감개 · 작업자 · 트럭 레인 3줄", "cap_en": "From the 27 m pile peak — 3 stepped belts, cyclone, hose reel, worker, 3 truck lanes",
		"pos": Vector3(-6.0, 34.4, 59.7), "look": Vector3(0.0, -16.1, -25.0), "up": Vector3.UP,
		"fov": 44.0, "ortho": 0.0, "rot": 0.0, "dyn": ""}
]
const DT_Z: float = 4.5
const TRUCK_BAY_Z: float = -58.0
const QUEUE_Z0: float = -32.0
const HOPPER_NODE_Z: float = -3.55     # = CONV_INTAKE_Z + 1.45 (funnel sits south of the belt intake)
const HOPPER_CENTER_Z: float = -2.85   # = CONV_INTAKE_Z + 2.15 (funnel centre; player pours from south)
const LANE_DEP_OFF := [-6.4, 6.4, 6.4]
const BELAZ_MODEL_LEN: float = 9.90
const BELAZ_REAR: float = 3.80
const BELAZ_QUEUE_MAX: int = 1
const GATE_NORTH := [[38.3, 53.6], [60.5, 75.7], [78.5, 93.7]]
const GATE_TOP_NORTH: float = 11.85
const TRAILER_MODEL_LEN: float = 14.1
const TRAILER_REAR: float = 4.5
const TRUCK_QUEUE_COUNT: int = 4
const SLUMP_MAX_DIFF: float = 1.05
const SLUMP_RATE: float = 0.045
const SLUMP_MAX_STEP: float = 0.055
const SLUMP_INTERVAL: float = 0.125
const HUMAN_MAX_STEP_UP: float = 1.65
const FREE_STEP_H: float = 0.85
const HUMAN_MAX_SLOPE: float = 1.85
# Korean cab-over dump truck (Hyundai Mighty / Mega / Pavise style) bed interior, measured on the
# procedural model built in _build_korean_truck() at scale 1.0 (25t: 8.4 m long, 2.5 m wide).
# The dynamic woodchip load + leveler bar are aligned to these numbers.
const BED_W: float = 2.28
const BED_L: float = 5.35
const BED_H: float = 1.35
const BED_BASE_Y: float = 1.38
const BED_CZ: float = -1.375
# Actual procedural truck length in local units: rear plate -4.36 .. front bumper +4.30 = 8.66 m.
const TRUCK_MODEL_LEN: float = 8.7
const TRUCK_SLOT_MARGIN: float = 2.8
# Random per-truck dump bed paint: industrial deep construction green (#3b5d3e) or slate gray (#5b6268).
const BED_GREEN := Color(0.18, 0.34, 0.22)
const BED_GREEN_TRIM := Color(0.145, 0.27, 0.18)
const BED_GRAY := Color(0.32, 0.35, 0.38)
const BED_GRAY_TRIM := Color(0.26, 0.285, 0.31)
# 3D woodchip mound riding on the trough belt (metres): cross width & peak height at 1.0 fill.
const MOUND_W: float = 1.16
const MOUND_H: float = 0.44
const TRUCK_PAINTS := [
	Color(0.90, 0.91, 0.92),   # 1t  — white Porter-style
	Color(0.78, 0.81, 0.85),   # 5t  — metallic silver Mighty-style
	Color(0.10, 0.24, 0.42),   # 15t — industrial blue dump
	Color(0.07, 0.15, 0.30),   # 25t — deep navy heavy dump
]
const MAX_BELT_SEGS: int = 8
const SAVE_PATH: String = "user://save.json"
# --- 60fps shadow policy thresholds (world metres): only major silhouettes cast dynamic shadows.
const SHADOW_KEEP_LONG: float = 6.0      # long structural members (conveyor chords / side channels)
const SHADOW_MIN_THICK: float = 0.11     # thinner than this = plate/rod/seam/rung -> no shadow
const SHADOW_MIN_MID: float = 0.22       # narrower than this = rib/brace/rail -> no shadow
const SHADOW_MIN_VOLUME: float = 0.085   # tiny parts (bolts, shoes, lugs, lamps) -> no shadow
# CC0 PBR prop textures (ambientCG 1K JPG -> PNG, NormalGL + Roughness + Albedo)
# Metal038 (scratched bare steel) / PaintedMetal014 (grey weathered painted steel) /
# PaintedMetal009 (yellow weathered painted steel) / CorrugatedSteel003 (painted corrugated steel) /
# Wood049 (real wood grain)
const TEX_STEEL_A: String = "res://textures/steel_bare_albedo.png"
const TEX_STEEL_N: String = "res://textures/steel_bare_normal.png"
const TEX_STEEL_R: String = "res://textures/steel_bare_rough.png"
const TEX_PAINT_A: String = "res://textures/painted_steel_albedo.png"
const TEX_PAINT_N: String = "res://textures/painted_steel_normal.png"
const TEX_PAINT_R: String = "res://textures/painted_steel_rough.png"
const TEX_YEL_A: String = "res://textures/painted_yellow_albedo.png"
const TEX_YEL_N: String = "res://textures/painted_yellow_normal.png"
const TEX_YEL_R: String = "res://textures/painted_yellow_rough.png"
const TEX_CORR_A: String = "res://textures/corr_steel_albedo.png"
const TEX_CORR_N: String = "res://textures/corr_steel_normal.png"
const TEX_CORR_R: String = "res://textures/corr_steel_rough.png"
const TEX_WOOD_A: String = "res://textures/wood_grain_albedo.png"
const TEX_WOOD_N: String = "res://textures/wood_grain_normal.png"
const TEX_WOOD_R: String = "res://textures/wood_grain_rough.png"

# ---------------------------------------------------------------------------
#  PERSISTENT STATE
# ---------------------------------------------------------------------------
var money: int = 0
var total_coins: int = 0
var dig_count: int = 0
var grains_removed: float = 0.0
var weapon_idx: int = -1
var container_idx: int = 0
var truck_idx: int = 0
var conveyor_lanes: int = 1
var extra_carriers: int = 0        # extra purchasable carriers (price follows the equipped carrier tier, total <= 9)
var pipe_unlocked: Array = [false, false, false]   # direct cyclone->belt pipes (직결 배관) per lane
var auto_ship: bool = false        # 자동 출하 ($1,000): full trucks dispatch automatically
var _pipe_turn: int = 0
var _pipe_nodes: Array = []        # 3D pipe meshes per lane (DirectPipe1..3)
var animal_idx: int = -1
var auto_on: bool = false
var sound_on: bool = true
var won: bool = false
var start_ms: float = 0.0
var upg: Dictionary = {}
var nail_seed_val: int = 0
var found_coins: Array = []
var tier_idx: int = 0
var collected_clips: Array = []
var lang_en: bool = false
var carried: float = 0.0
var poured_total: float = 0.0
var pit_arrived: float = 0.0
var trucks_shipped: int = 0
var collected_pickups: Array = []
var all_upgs: Array = []

# Runtime state
var player_pos := SPAWN_POS
var yaw: float = 0.0
var pitch: float = SPAWN_PITCH
var cam: Camera3D
var heights := PackedFloat32Array()
var cur_vol: float = 1.0
var last_deform_ratio: float = 1.0
var _terrain_mesh: ArrayMesh
var _terrain_mi: MeshInstance3D
var _terrain_verts := PackedVector3Array()
var _terrain_normals := PackedVector3Array()
var _terrain_indices := PackedInt32Array()
var _terrain_mat: StandardMaterial3D
var _woodchip_albedo: Texture2D
var _woodchip_normal: Texture2D
var _woodchip_rough: Texture2D
var _woodchip_ao: Texture2D
var _terrain_dirty: bool = false
var _terrain_save_timer: float = 0.0
var _meta_save_timer: float = 0.0

# dig / camera
var hold_dig: bool = false
var dig_accum: float = 0.0
var last_hit_valid: bool = false
var last_hit := Vector3.ZERO
var swing_anim: float = 0.0
var shake_amt: float = 0.0
var model_t: float = 0.0
var slump_timer: float = 0.0
var slump_acc: float = 0.0
var slump_x: float = 0.0
var slump_z: float = 0.0
var slump_r: float = 5.0

# buffs & cooldowns
var buff_boost: float = 0.0        # booster pickup: whole-factory work speed x3
var buff_gold: float = 0.0
var last_autoload: Dictionary = {} # last auto-loader pickup allocation (truck #, kg) for toasts/tests
var cannon_cd: float = 0.0
var charge_cd: float = 0.0
var charge_timer: float = 0.0
var aura_timer: float = 5.0
var beep_acc: float = 0.0
var _full_toast_cd: float = 0.0
var _restore_cd: float = 0.0
var _wait_carrier_cd: float = 0.0
var _far_carrier_cd: float = 0.0

# belt (per-lane packet streams live inside each lanes[i] dictionary: "pending", "packets", "kick")
var belt_len: float = 26.2
var conv_node: Node3D

# lanes / trucks
var lanes: Array = []
var departing_trucks: Array = []
var _truck_mats: Dictionary = {}
var _truck_beacon_mat: StandardMaterial3D

# clip / coins / crates / projectiles / particles
var nail_node: Node3D
var _clip_mat: StandardMaterial3D
var _clip_glint_mat: StandardMaterial3D
var nail_pos := Vector3(0.0, 0.4, -2.0)
var nail_exposed: bool = false
var _clip_ring: MeshInstance3D
var _beacon_ring: MeshInstance3D
var buried_coins: Array = []
var popped_coins: Array = []
var crates: Array = []
var projectiles: Array = []
var particles: Array = []
var _coin_geo: CylinderMesh
var _coin_mats: Dictionary = {}
var _clod_mat_a: StandardMaterial3D
var _clod_mat_b: StandardMaterial3D
var _fire_mat: StandardMaterial3D
var _particle_geo: SphereMesh

# auto haul loader
var haul_bot_node: Node3D
var haul_bot_remaining: float = 0.0
var haul_bot_phase: float = 0.0
var haul_bot_scoop_tick: int = 0
var hb_arm: Node3D
var hb_bucket: Node3D
var hb_sand: MeshInstance3D
var hb_beacon: MeshInstance3D
var hb_mound_pos := Vector3(-22.0, 0.0, 14.0)
var hb_hopper_pos := Vector3(-32.4, 0.0, -2.45)

# viewmodel (SubViewport layer so tools are never buried inside woodchips)
var vm_viewport: SubViewport
var vm_root: Node3D
var vm_cam: Camera3D
var vm_tool_pivot: Node3D
var vm_cont_pivot: Node3D
var vm_fill_mesh: MeshInstance3D
var vm_fill_base_y: float = -0.14
var vm_fill_max_h: float = 0.26
var vm_spinners: Array = []
var vm_act: Dictionary = {}
var vm_vac_chips: Array = []
var vm_vac_root: Node3D = null
var vm_act_t: float = 0.0
var _vm_heavy_mats: Dictionary = {}
var vm_wheels: Array = []
var vm_cont_idx_built: int = -99
var vm_weapon_idx_built: int = -99
var vm_fill_frac_prev: float = 0.0
var _vm_rect: TextureRect
var _vm_tex_mat: StandardMaterial3D

# UI
var _ui_root: Control
var _hud_layer: CanvasLayer
var _font: SystemFont
var _lbl_remain: Label
var _lbl_pct: Label
var _bar: ProgressBar
var _lbl_money: Label
var _lbl_dps: Label
var _lbl_clipstat: Label
var _buff_box: HBoxContainer
var _buff_sig: String = ""
var _lbl_toast: Label
var _toast_timer: float = 0.0
var _crosshair: CrosshairControl
var _btn_ship: Button
var _btn_pour: Button
var _btn_nail: Button
var _btn_auto: Button
var _btn_charge: Button
var _btn_cannon: Button
var _lbl_hint: Label
var _btn_lang: Button
var _btn_sound: Button
var _btn_dex: Button
var _btn_skill: Button
var _btn_reset: Button
var _modal_skill: Control
var _skill_money: Label
var _skill_stats: Label
var _skill_grid: HBoxContainer
var _skill_open: bool = false
var _modal_dex: Control
var _dex_grid: GridContainer
var _dex_summary: Label
var _dex_head: Label
var _dex_open: bool = false
var _modal_reset: Control
var _modal_win: Control
var _win_desc: Label
var _win_restart: Button
var _modal_any_open: bool = false
var _hud_controls_box: Control

# audio
var _audio_streams: Dictionary = {}
var _audio_pool: Array = []
var _audio_next: int = 0

# misc
var _box_mesh_cache: Dictionary = {}
var _cyl_mesh_cache: Dictionary = {}
var _torus_mesh_cache: Dictionary = {}
var _crawler_track_mesh_cache: Dictionary = {}
var _white_tex: ImageTexture

# world materials / runtime accumulators
var _wall_low_mat: StandardMaterial3D
var _wall_up_mat: StandardMaterial3D
var _roof_mat: StandardMaterial3D
var _beam_mat: StandardMaterial3D
var _shutter_mat: StandardMaterial3D
var _slat_mat: StandardMaterial3D
var _led_mat: StandardMaterial3D
var _yellow_line_mat: StandardMaterial3D
var _white_line_mat: StandardMaterial3D
var _hopper_ring_mat: StandardMaterial3D
var _roller_mat: StandardMaterial3D
var _motor_mat: StandardMaterial3D
var _chip_mat_a: StandardMaterial3D
var _chip_mat_b: StandardMaterial3D
# --- CC0 PBR prop material library (ambientCG 1K maps, world-space triplanar for static props)
var _mat_steel_bare: StandardMaterial3D
var _mat_steel_light: StandardMaterial3D
var _mat_painted_steel: StandardMaterial3D
var _mat_painted_blue: StandardMaterial3D
var _mat_painted_yellow: StandardMaterial3D
var _mat_painted_dark: StandardMaterial3D
var _mat_gunmetal: StandardMaterial3D
var _mat_corrugated: StandardMaterial3D
var _mat_corrugated_roof: StandardMaterial3D
var _mat_wood_grain: StandardMaterial3D
var _mat_wood_grain_dark: StandardMaterial3D
var _mat_concrete_prop: StandardMaterial3D
# --- object-space PBR materials for the 1st-person viewmodel tools & carriers
var _vm_mat_steel: StandardMaterial3D
var _vm_mat_steel_light: StandardMaterial3D
var _vm_mat_wood: StandardMaterial3D
var _vm_mat_painted_blue: StandardMaterial3D
var _vm_mat_painted_yellow: StandardMaterial3D
var _vm_mat_painted_steel: StandardMaterial3D
var _vm_mat_tire: StandardMaterial3D
var _vm_mat_grip: StandardMaterial3D
# --- opaque 3D woodchip chunk particles + floor collision
var _chip_col_box: GPUParticlesCollisionBox3D
var _chip_scale_curve: CurveTexture
var _chip_mesh_variants: Array = []
var _chip_mesh_slump: ArrayMesh
# --- independent trough conveyor machines (one per lane: 0 = main belt, 1 = lane 2, 2 = lane 3)
var conv_machines: Array = []
# --- autonomous carrier fleet (one per unlocked lane) for container_idx >= 2 (mini carrier / electric dump cart)
var shuttles: Array = []
var machines: Array = []
var _terrain_b64: String = ""
var _hud_acc: float = 0.0
var _crosshair_hit_prev: bool = false
# --- live 4-channel giant wall Jumbotron CCTV
var _cctv_vps: Array = []
var _cctv_cams: Array = []
var _cctv_env: Environment
var _cctv_rec_labels: Array = []
var _cctv_title_labels: Array = []
var _cctv_cap_labels: Array = []
var _cctv_lang_en: bool = false
var _cctv_nosig_panels: Array = []
var _cctv_next: int = 0
var _cctv_frame: int = 0
# --- fixed cyclone vacuum system + single continuous smooth hose tube (ArrayMesh)
var _cyc_node: Node3D
var _hose_root: Node3D
var _hose_mi: MeshInstance3D
var _hose_am: ArrayMesh
var _hose_mat: Material
var _hose_pts: Array = []
var _crane_bridge: Node3D
var _crane_trolley: Node3D
var _festoon_am: ArrayMesh
var _festoon_mi: MeshInstance3D
var _festoon_pts: Array = []
var _festoon_dirty: bool = true
var _festoon_bx: float = -999.0
var _festoon_bz: float = -999.0
var _trolley_x: float = 20.0
var _trolley_z: float = 2.8
var _spout_stream_mmi: MultiMeshInstance3D
var _spout_stream_mm: MultiMesh
var _spout_parts: Array = []
var _spout_stream_pos: Array = []
var _spout_pour_t: float = 0.0
var _hose_anchor_a := Vector3.ZERO
var _hose_anchor_b := Vector3.ZERO
var _hose_len: float = 0.0
var _hose_over: bool = false
var _hose_last_a: Vector3 = Vector3(1.0e9, 1.0e9, 1.0e9)   # last hand anchor the hose curve was built for (cache)
var _hose_last_b: Vector3 = Vector3(1.0e9, 1.0e9, 1.0e9)   # last trolley outlet the hose curve was built for
var _spout_chips: Array = []
var _hose_warn_cd: float = 0.0
var _vac_sucking: bool = false
var _hose_path_full_len: float = 0.0
# --- fixed cyclone tank internal buffer (kg, max CYCLONE_BUF_MAX = 1,000 kg) + vacuum carrier rotation
var cyclone_buf: float = 0.0
var _vac_turn: int = 0          # last launched carrier + 1 (compat hint only; dispatch is free-for-all)
var _vac_cor_dir: int = 0       # vacuum-flow main corridor owner: -1 westbound / +1 eastbound / 0 none
var _vac_cor_turn: int = -1     # direction to grant next when both directions wait (anti-starvation)
var _vac_wd_si: int = -1        # wind-down: carrier index currently driving back to its parking slot
var _vac_wd_last_pos: Vector3 = Vector3.ZERO  # wind-down: last seen position of that mover (progress check)
var _vac_ticket_n: int = 0      # stable FIFO ticket counter for the staging queue (no rank oscillation)
var _launch_seq_n: int = 0      # launch order (older launch has bay priority when 2 carriers share one hopper)
var _vac_transfer_amt: float = 0.0   # kg moved cyclone buffer -> parked carrier this frame (spout FX)
var _vac_load_wait: float = 0.0      # s a spout carrier has held a partial load with an empty cyclone tank
# --- motorized steel hose reel state (drum rotation + coiled hose radius follow the deployed length)
var _hose_reel_root: Node3D
var _hose_reel_drum: Node3D
var _hose_reel_coil_mi: MeshInstance3D
var _reel_angle: float = 0.0
var _reel_coil_radius: float = HOSE_REEL_FULL_R
var _reel_prev_len: float = 0.0
var _reel_active: bool = false
# --- third-person 3D industrial worker avatar (render layer 2 ONLY -> visible to CCTV, never to the
#     first-person player camera)
var worker_avatar: Node3D
var _wa_leg_l: Node3D
var _wa_leg_r: Node3D
var _wa_arm_l: Node3D
var _wa_arm_r: Node3D
var _wa_fore_l: Node3D
var _wa_fore_r: Node3D
var _wa_tool: Node3D
var _wa_walk_phase: float = 0.0
# --- player XZ push-out colliders (built once after the world exists; dynamic ones added per frame)
var _static_col_boxes: Array = []     # [minx, minz, maxx, maxz]
var _static_col_circles: Array = []   # [cx, cz, r]
var _static_col_yboxes: Array = []    # [minx, minz, maxx, maxz, miny, maxy] — height-aware (elevated shredder / chute / hood)
var env_dressing_stats: Dictionary = {}  # floor stain / paint / grime batch counts (env finishing)
var _suppress_coin_reward: bool = false  # bomb crater carve: no coin money reward during the blast
var autoload_credits_kg: float = 0.0    # total kg credited into truck loads by auto-loader pickups (mass audit)
var autoload_pending_kg: float = 0.0    # total kg parked on belt queues when trucks were full (mass audit)
var bomb_evap_kg_total: float = 0.0     # total kg evaporated by bomb pickups (mass audit: zero reward loss)
var _dyn_col_boxes: Array = []
var _dyn_col_circles: Array = []
# --- startup crash trace (user://crash_debug.log) — flushed line by line so a hard GPU/driver crash
#     still leaves the exact last completed stage on disk
var _dbg_file: FileAccess = null
var _dbg_t0: int = 0
var _dbg_frame: int = 0
var _dbg_stage: String = "boot"

# Photoreal 12-stage FX pipeline state
var _blob_tex: GradientTexture2D
var _soft_dot_tex: GradientTexture2D
var _blob_mats: Dictionary = {}
var _refl_probe: ReflectionProbe
var _gpu_motes: GPUParticles3D
var _gpu_dig_pool: Array = []
var _gpu_dig_dust_pool: Array = []
var _gpu_dig_idx: int = 0
var _gpu_burst_cd: float = 0.0
var _gpu_hopper_puff: GPUParticles3D
var _gpu_lane_puffs: Array = []
var _gpu_slump_pool: Array = []
var _gpu_slump_dust_pool: Array = []
var _gpu_slump_idx: int = 0
var _slump_fx_cd: float = 0.0
var _slump_fx_count: int = 0
var _mobile_imported: bool = false
var _puff_quad: QuadMesh
var _mb_layer: CanvasLayer
var _mb_rect: ColorRect
var _mb_mat: ShaderMaterial
var _mb_strength: float = 0.0
var _mb_dir: Vector2 = Vector2.ZERO
var _mb_radial: float = 0.0
var _prev_yaw: float = 0.0
var _prev_pitch: float = 0.0


class CrosshairControl extends Control:
	var hit: bool = false

	func _draw() -> void:
		var c: Vector2 = size * 0.5
		var col: Color = Color(1.0, 0.78, 0.2, 0.95) if hit else Color(1.0, 1.0, 1.0, 0.72)
		draw_arc(c, 8.0 if hit else 7.0, 0.0, TAU, 28, col, 2.2, true)
		draw_circle(c, 1.9, Color(1.0, 1.0, 1.0, 1.0))
		draw_arc(c, 9.5 if hit else 8.5, 0.0, TAU, 28, Color(0.0, 0.0, 0.0, 0.45), 1.4, true)


class HazardStripe extends Control:
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.06, 0.08))
		var w: float = 26.0
		var x: float = -size.y
		while x < size.x + size.y:
			var poly := PackedVector2Array([
				Vector2(x, 0.0), Vector2(x + w * 0.5, 0.0),
				Vector2(x + w * 0.5 + size.y, size.y), Vector2(x + size.y, size.y)
			])
			draw_colored_polygon(poly, Color(0.96, 0.72, 0.05))
			x += w


class LCG:
	var s: int

	func _init(seed_val: int) -> void:
		s = seed_val

	func next() -> float:
		s = (s * 16807) % 2147483647
		return float(s - 1) / 2147483646.0


class Rng32:
	var s: int

	func _init(seed_val: int) -> void:
		s = seed_val & 0xFFFFFFFF

	func next() -> float:
		s = (s * 1664525 + 1013904223) & 0xFFFFFFFF
		return float(s) / 4294967296.0


# ---------------------------------------------------------------------------
#  LIFECYCLE
# ---------------------------------------------------------------------------
func _dbg_open() -> void:
	_dbg_t0 = Time.get_ticks_msec()
	_dbg_file = FileAccess.open(DBG_LOG_PATH, FileAccess.WRITE)
	if _dbg_file == null:
		return
	_dbg("=== START === " + Time.get_datetime_string_from_system(true))
	_dbg("engine=" + str(Engine.get_version_info().get("string", "")) + " | os=" + OS.get_name() + " " + OS.get_version() + " | cpu=" + OS.get_processor_name())
	_dbg("gpu_vendor=" + str(RenderingServer.get_video_adapter_vendor()) + " | gpu=" + str(RenderingServer.get_video_adapter_name()) + " | gpu_api=" + str(RenderingServer.get_video_adapter_api_version()))
	_dbg("renderer_setting=" + str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "?")) + " | msaa3d=" + str(ProjectSettings.get_setting("rendering/anti_aliasing/quality/msaa_3d", "?")))
	_dbg("screen=" + str(DisplayServer.screen_get_size()) + " | window=" + str(DisplayServer.window_get_size()) + " | visible_rect=" + str(get_viewport().get_visible_rect().size))
	_dbg("user_dir=" + OS.get_user_data_dir() + " | exe=" + OS.get_executable_path())


func _dbg(msg: String) -> void:
	_dbg_stage = msg
	if _dbg_file == null:
		return
	var ms: int = Time.get_ticks_msec() - _dbg_t0
	_dbg_file.store_line("[%d.%03d] %s" % [ms / 1000, ms % 1000, msg])
	_dbg_file.flush()


func _dbg_close() -> void:
	_dbg("=== EXIT_TREE === stage=" + _dbg_stage)
	if _dbg_file != null:
		_dbg_file.flush()
		_dbg_file.close()
		_dbg_file = null


func _ready() -> void:
	_dbg_open()
	all_upgs = []
	all_upgs.append_array(HAND_UPG)
	all_upgs.append_array(ANIMAL_UPG)
	all_upgs.append_array(SPECIAL_UPG)
	for u in all_upgs:
		upg[u["id"]] = 0
	start_ms = Time.get_unix_time_from_system() * 1000.0
	# One-time mobile (web) save transfer: a mobile_save.json placed next to the .exe is converted to
	# user://save.json and renamed to mobile_save.imported.json so it is imported exactly once.
	_dbg("stage 01: mobile import")
	_mobile_imported = _import_mobile_save_if_present()
	_dbg("stage 02: load save")
	var save: Dictionary = _load_save()
	_dbg("stage 03: heights (has_terrain=" + str(save.has("terrain")) + ", terrainVer=" + str(save.get("terrainVer", "")) + ", saved_keys=" + str(save.size()) + ")")
	_init_or_load_heights(save)
	_dbg("stage 04: prop materials")
	_init_prop_materials()
	_dbg("stage 05: environment")
	_setup_environment()
	_dbg("stage 06: lights")
	_setup_lights()
	_dbg("stage 07: fx assets")
	_setup_fx_assets()
	_dbg("stage 08: warehouse")
	_build_warehouse()
	_dbg("stage 09: terrain mesh")
	_setup_terrain()
	_dbg("stage 10: props")
	_build_props()
	_dbg("stage 11: conveyor")
	_build_conveyor()
	_dbg("stage 12: hopper")
	_build_hopper()
	_dbg("stage 13: lanes")
	_build_lanes()
	_dbg("stage 14: clip & coins")
	_setup_clip_and_coins(save)
	_dbg("stage 15: haul bot")
	_setup_haul_bot()
	_dbg("stage 16: particle assets")
	_setup_particle_assets()
	_dbg("stage 17: player")
	_setup_player()
	_dbg("stage 18: photoreal fx")
	_setup_photoreal_fx()
	_dbg("stage 19: viewmodel")
	_setup_vm()
	_dbg("stage 20: shuttles")
	_setup_shuttle()
	_dbg("stage 21: machines")
	_setup_machines()
	_dbg("stage 22: cyclone vacuum")
	_build_cyclone_vacuum()
	_dbg("stage 23: worker avatar")
	_build_worker_avatar()
	_dbg("stage 24: cctv")
	_setup_cctv()
	_dbg("stage 25: audio")
	_setup_audio()
	_dbg("stage 26: ui")
	_build_ui()
	_dbg("stage 27: apply loaded state")
	_apply_loaded_state(save)
	_dbg("stage 28: player colliders")
	_setup_player_colliders()
	get_viewport().size_changed.connect(_on_viewport_resized)
	_dbg("stage 29: viewport resize")
	_on_viewport_resized()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_dbg("stage 30: shadow policy")
	_apply_shadow_policy(self)
	_refresh_hud()
	if _mobile_imported:
		_show_toast(_t("📤 모바일 저장 데이터 불러오기 완료!", "📤 Mobile save imported!"), "rare")
	elif grains_removed > 0.0 or money > 0 or trucks_shipped > 0:
		_show_toast(_t("💾 저장 기록 불러옴! ($%s · %s 제거)" % [_fmt_int(money), _fmt_mass(grains_removed)], "💾 Progress restored ($%s · %s removed)" % [_fmt_int(money), _fmt_mass(grains_removed)]), "")
	_dbg("READY_OK children=" + str(get_child_count()) + " player=" + str(player_pos) + " weapon=" + str(weapon_idx) + " container=" + str(container_idx))


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_dbg("notification: WM_CLOSE_REQUEST")
		_save_all_now()
		get_tree().quit()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_dbg("notification: FOCUS_OUT (autosave)")
		_save_all_now()


func _exit_tree() -> void:
	_dbg("exit_tree: saving")
	_save_all_now()
	_dbg_close()


# ---------------------------------------------------------------------------
#  FORMAT HELPERS
# ---------------------------------------------------------------------------
func _t(ko: String, en: String) -> String:
	return en if lang_en else ko


func _fmt_int(n: int) -> String:
	var neg: bool = n < 0
	var s: String = str(absi(n))
	var out: String = ""
	var cnt: int = 0
	for i in range(s.length() - 1, -1, -1):
		out = s[i] + out
		cnt += 1
		if cnt % 3 == 0 and i > 0:
			out = "," + out
	return ("-" + out) if neg else out


func _fmt_money(n: float) -> String:
	return "$" + _fmt_int(int(floor(n)))


func _fmt_mass(kg: float) -> String:
	var v: float = maxf(0.0, kg)
	if v < 1000.0:
		return _fmt_int(roundi(v)) + "kg"
	var tons: float = v / 1000.0
	if tons < 100.0:
		return "%.2ft" % tons
	if tons < 10000.0:
		return "%.1ft" % tons
	return _fmt_int(roundi(tons)) + "t"


# ---------------------------------------------------------------------------
#  MATERIAL + MESH HELPERS
# ---------------------------------------------------------------------------
func _std(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = roughness
	return m


func _emissive(color: Color, emission: Color, energy: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.emission_enabled = true
	m.emission = emission
	m.emission_energy_multiplier = energy
	m.roughness = 0.4
	return m


func _unshaded(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = color
	return m


func _unshaded_alpha(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = color
	return m


func _pbr_tex(alb_path: String, nrm_path: String, rgh_path: String, sc: Vector3, world: bool, tint: Color, metallic: float, nrm_scale: float, ao_path: String = "", rough_mul: float = 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = load(alb_path)
	m.albedo_color = tint
	m.metallic = metallic
	m.roughness = rough_mul if rgh_path != "" else 0.85
	m.metallic_specular = 0.45
	m.uv1_triplanar = true
	m.uv1_world_triplanar = world
	m.uv1_triplanar_sharpness = 6.0
	m.uv1_scale = sc
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if nrm_path != "":
		m.normal_enabled = true
		m.normal_texture = load(nrm_path)
		m.normal_scale = nrm_scale
	if rgh_path != "":
		m.roughness_texture = load(rgh_path)
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	if ao_path != "":
		m.ao_enabled = true
		m.ao_texture = load(ao_path)
		m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		m.ao_light_affect = 0.45
	return m


func _pbr(alb_path: String, nrm_path: String, rgh_path: String, tri: float, world: bool, tint: Color, metallic: float, nrm_scale: float, ao_path: String = "") -> StandardMaterial3D:
	return _pbr_tex(alb_path, nrm_path, rgh_path, Vector3(tri, tri, tri), world, tint, metallic, nrm_scale, ao_path)


func _painted(tint: Color, metallic: float, rough: float, tri: float, world: bool, nrm_scale: float = 0.55) -> StandardMaterial3D:
	# Clean, ZERO-RUST industrial painted metal: neutral near-white procedural paint albedo
	# tinted to the exact target colour, fine-grain roughness multiplier and a very subtle
	# micro-scratch / orange-peel normal only.
	var m := StandardMaterial3D.new()
	m.albedo_texture = load(TEX_PAINT_A)
	m.albedo_color = tint
	m.metallic = metallic
	m.roughness = rough
	m.metallic_specular = 0.5
	m.uv1_triplanar = true
	m.uv1_world_triplanar = world
	m.uv1_triplanar_sharpness = 6.0
	m.uv1_scale = Vector3(tri, tri, tri)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	m.normal_enabled = true
	m.normal_texture = load(TEX_PAINT_N)
	m.normal_scale = nrm_scale
	m.roughness_texture = load(TEX_PAINT_R)
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	return m


func _init_prop_materials() -> void:
	# 1) Scratched bare steel (ambientCG Metal038, albedo brightened to ~0.76): shovel blades,
	#    hopper rails, conveyor steel trusses, pulley drums and tool metallic parts. Moderate
	#    metallic keeps trusses & blades reading as crisp industrial steel, never pure black.
	_mat_steel_bare = _pbr_tex(TEX_STEEL_A, TEX_STEEL_N, TEX_STEEL_R, Vector3(0.85, 0.85, 0.85), true, Color(0.94, 0.97, 1.02), 0.60, 1.0)
	_mat_steel_light = _pbr_tex(TEX_STEEL_A, TEX_STEEL_N, TEX_STEEL_R, Vector3(1.7, 1.7, 1.7), true, Color(1.0, 1.03, 1.07), 0.66, 0.9)
	# 2) Clean zero-rust factory paint (procedural clean paint maps, tinted to the exact colours):
	#    shutters & hopper accents, conveyor guards, carrier frames, truck cabs & trim.
	_mat_painted_steel = _painted(Color(0.90, 0.91, 0.92), 0.15, 0.34, 0.55, true)      # industrial white
	_mat_painted_blue = _painted(Color(0.18, 0.40, 0.66), 0.20, 0.40, 0.55, true)       # industrial blue
	_mat_painted_yellow = _painted(Color(0.86, 0.68, 0.14), 0.18, 0.42, 0.55, true)     # safety yellow
	_mat_painted_dark = _painted(Color(0.30, 0.33, 0.36), 0.45, 0.48, 0.60, true)       # dark gunmetal
	# Hopper body / heavy chassis steel: clean dark industrial gunmetal (0.30, 0.33, 0.36) using the
	# subtle bare-steel roughness + normal only (Metal038), metallic 0.45, roughness ~0.48.
	_mat_gunmetal = _pbr_tex(TEX_STEEL_A, TEX_STEEL_N, TEX_STEEL_R, Vector3(0.60, 0.60, 0.60), true, Color(0.39, 0.43, 0.47), 0.45, 0.8, "", 1.31)
	# 3) Clean light-gray corrugated warehouse panels (procedural corr_steel_*: vertical ribs,
	#    ZERO dark mottled rust streaks): factory walls, gate headers & roof.
	_mat_corrugated = _pbr_tex(TEX_CORR_A, TEX_CORR_N, TEX_CORR_R, Vector3(0.30, 0.30, 0.30), true, Color(0.88, 0.90, 0.93), 0.08, 0.55)
	_mat_corrugated_roof = _pbr_tex(TEX_CORR_A, TEX_CORR_N, TEX_CORR_R, Vector3(0.28, 0.28, 0.28), true, Color(0.58, 0.62, 0.67), 0.10, 0.55)
	# 4) Real wood grain (ambientCG Wood049): shovel handles, workbench, log stack.
	_mat_wood_grain = _pbr_tex(TEX_WOOD_A, TEX_WOOD_N, TEX_WOOD_R, Vector3(1.5, 1.5, 1.5), true, Color(1.0, 0.88, 0.74), 0.0, 1.3)
	_mat_wood_grain_dark = _pbr_tex(TEX_WOOD_A, TEX_WOOD_N, TEX_WOOD_R, Vector3(0.9, 0.9, 0.9), true, Color(0.5, 0.4, 0.33), 0.0, 1.7)
	_mat_concrete_prop = _pbr_tex("res://textures/concrete_albedo.png", "res://textures/concrete_normal.png", "res://textures/concrete_roughness.png", Vector3(0.4, 0.4, 0.4), true, Color(0.92, 0.94, 0.98), 0.0, 1.2)
	# --- Viewmodel (object-space triplanar, ~0.12 m tile so real grain/scratches read up close)
	_vm_mat_steel = _pbr_tex(TEX_STEEL_A, TEX_STEEL_N, TEX_STEEL_R, Vector3(8.0, 8.0, 8.0), false, Color(0.72, 0.77, 0.84), 0.60, 1.0)
	_vm_mat_steel_light = _pbr_tex(TEX_STEEL_A, TEX_STEEL_N, TEX_STEEL_R, Vector3(10.0, 10.0, 10.0), false, Color(1.03, 1.06, 1.10), 0.66, 0.9)
	_vm_mat_wood = _pbr_tex(TEX_WOOD_A, TEX_WOOD_N, TEX_WOOD_R, Vector3(8.0, 1.9, 8.0), false, Color(1.0, 0.88, 0.72), 0.0, 1.2)
	_vm_mat_painted_blue = _painted(Color(0.18, 0.40, 0.66), 0.20, 0.40, 7.0, false)
	_vm_mat_painted_yellow = _painted(Color(0.86, 0.68, 0.14), 0.18, 0.42, 7.0, false)
	_vm_mat_painted_steel = _painted(Color(0.90, 0.91, 0.92), 0.15, 0.34, 7.0, false)
	_vm_mat_tire = _std(Color(0.045, 0.045, 0.05), 0.05, 0.92)
	_vm_mat_grip = _std(Color(0.08, 0.09, 0.11), 0.0, 0.86)

func _woodchip_mat(tri: float, world: bool, nrm_scale: float) -> StandardMaterial3D:
	# Real photo-scanned CC0 woodchips (ambientCG WoodChips002, 2K PBR, NormalGL) with a
	# deep natural walnut-brown tint so it never reads as bright orange powder.
	# No subsurface scattering / backlight / rim washout — matte dry wood only.
	var m := StandardMaterial3D.new()
	m.albedo_texture = _woodchip_albedo
	m.albedo_color = Color(0.445, 0.43, 0.40)
	m.metallic = 0.0
	m.metallic_specular = 0.30
	m.roughness = 1.0
	m.roughness_texture = _woodchip_rough
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.normal_enabled = true
	m.normal_texture = _woodchip_normal
	m.normal_scale = nrm_scale
	m.uv1_triplanar = true
	m.uv1_world_triplanar = world
	m.uv1_triplanar_sharpness = 8.0
	m.uv1_scale = Vector3(tri, tri, tri)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if _woodchip_ao != null:
		m.ao_enabled = true
		m.ao_texture = _woodchip_ao
		m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		m.ao_light_affect = 0.66
	return m


func _box_mesh(sz: Vector3) -> BoxMesh:
	var k: String = "%.3f_%.3f_%.3f" % [sz.x, sz.y, sz.z]
	if _box_mesh_cache.has(k):
		return _box_mesh_cache[k]
	var bm := BoxMesh.new()
	bm.size = sz
	_box_mesh_cache[k] = bm
	return bm


func _add_box(parent: Node3D, sz: Vector3, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _box_mesh(sz)
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi


func _add_cyl(parent: Node3D, r_top: float, r_bot: float, h: float, segs: int, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var k: String = "%.3f_%.3f_%.3f_%d" % [r_top, r_bot, h, segs]
	var cm: CylinderMesh
	if _cyl_mesh_cache.has(k):
		cm = _cyl_mesh_cache[k]
	else:
		cm = CylinderMesh.new()
		cm.top_radius = r_top
		cm.bottom_radius = r_bot
		cm.height = h
		cm.radial_segments = segs
		cm.rings = 1
		_cyl_mesh_cache[k] = cm
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi


func _add_plane(parent: Node3D, w: float, d: float, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var pm := PlaneMesh.new()
	pm.size = Vector2(w, d)
	var mi := MeshInstance3D.new()
	mi.mesh = pm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi


func _add_quad(parent: Node3D, w: float, h: float, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var qm := QuadMesh.new()
	qm.size = Vector2(w, h)
	var mi := MeshInstance3D.new()
	mi.mesh = qm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi


func _add_torus(parent: Node3D, inner_r: float, outer_r: float, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO, rings: int = 32, ring_segs: int = 12) -> MeshInstance3D:
	var tk: String = "%.3f_%.3f_%d_%d" % [inner_r, outer_r, rings, ring_segs]
	var tm: TorusMesh
	if _torus_mesh_cache.has(tk):
		tm = _torus_mesh_cache[tk]
	else:
		tm = TorusMesh.new()
		tm.inner_radius = inner_r
		tm.outer_radius = outer_r
		tm.rings = rings
		tm.ring_segments = ring_segs
		_torus_mesh_cache[tk] = tm
	var mi := MeshInstance3D.new()
	mi.mesh = tm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi


func _add_sphere(parent: Node3D, radius: float, pos: Vector3, mat: Material, segs: int = 12) -> MeshInstance3D:
	var sm := SphereMesh.new()
	sm.radius = radius
	sm.height = radius * 2.0
	sm.radial_segments = segs
	sm.rings = maxi(4, int(segs / 2))
	var mi := MeshInstance3D.new()
	mi.mesh = sm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


func _detail(mi: MeshInstance3D) -> MeshInstance3D:
	# Marks a small repetitive detail mesh (ribs, tread lugs...) as never casting dynamic shadows.
	mi.set_meta("no_shadow", true)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


func _node(parent: Node3D, nm: String, pos: Vector3 = Vector3.ZERO) -> Node3D:
	var n := Node3D.new()
	n.name = nm
	n.position = pos
	parent.add_child(n)
	return n


# ---------------------------------------------------------------------------
#  60fps SHADOW BUDGET — only major silhouettes cast dynamic shadows
# ---------------------------------------------------------------------------
func _shadow_dims_world(mi: MeshInstance3D) -> Vector3:
	var a: Vector3 = mi.mesh.get_aabb().size
	var s: Vector3 = mi.global_transform.basis.get_scale()
	s = Vector3(absf(s.x), absf(s.y), absf(s.z))
	return Vector3(a.x * s.x, a.y * s.y, a.z * s.z)


func _shadow_wanted(mi: MeshInstance3D) -> bool:
	# Returns true ONLY for major silhouettes: main pile, walls, floor, conveyor frame chords/side
	# channels, legs, truck cab/chassis/bed/walls/wheels, carrier hull, excavator body/boom, retaining
	# walls, gantry rails, hopper walls. Every small detail mesh (crawler track shoes, grousers,
	# rollers, sprockets, bolts, lug nuts, ribs, brackets, rivets, wipers, rungs, lamps, beacon glass,
	# hoses, rings, seams, decals, belts) does NOT cast a shadow.
	var m: Mesh = mi.mesh
	if m == null:
		return false
	if mi.has_meta("no_shadow"):
		return false
	if (m is PlaneMesh) or (m is QuadMesh):
		return false
	if mi.material_override is StandardMaterial3D:
		var sm: StandardMaterial3D = mi.material_override
		if sm.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED or sm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			return false
	var d: Vector3 = _shadow_dims_world(mi)
	var mx: float = maxf(d.x, maxf(d.y, d.z))
	var mn: float = minf(d.x, minf(d.y, d.z))
	var md: float = d.x + d.y + d.z - mx - mn
	if mx >= SHADOW_KEEP_LONG:
		return true
	if mn < SHADOW_MIN_THICK or md < SHADOW_MIN_MID:
		return false
	if d.x * d.y * d.z < SHADOW_MIN_VOLUME:
		return false
	return true


func _apply_shadow_policy(root: Node, cctv_only: bool = false, no_cctv_top: bool = false) -> void:
	# `cctv_only` nodes (third-person WorkerAvatar) render on layer 2 ONLY -> invisible to the
	# first-person player camera (cull_mask 1) yet seen by every CCTV camera (cull_mask 2). All other
	# world meshes go on layers 3 (1 | 2) so both the main view and the CCTV feeds see them.
	# `no_cctv_top` nodes (CeilingRig: roof lid / overhead trusses / high-bay LEDs) go on layers 9
	# (1 | 8): still visible to the player camera (layer 1) and to the interior CCTV cameras that opt in
	# with `"cull": 10` (CH4, layer 2 | 4), but NOT on layer 2 -> the overhead CH1 ortho camera above
	# the roof (cull_mask 2) sees straight down onto the factory floor, conveyors and woodchip pile.
	var only: bool = cctv_only or root.has_meta("cctv_only")
	var top_hide: bool = no_cctv_top or root.has_meta("no_cctv_top")
	if root is VisualInstance3D and not (root is Light3D):
		# meshes/particles: layer 1 = main view, layer 2 = CCTV monitor viewports (lights keep their
		# own explicit layers: sun = 1, CCTV sun twin = 2, interior lights = 3)
		if only:
			(root as VisualInstance3D).layers = 2
		elif top_hide:
			(root as VisualInstance3D).layers = 9
		else:
			(root as VisualInstance3D).layers = 3
	if root is MeshInstance3D:
		var mi: MeshInstance3D = root
		if mi.mesh != null:
			if only:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			else:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if _shadow_wanted(mi) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c in root.get_children():
		_apply_shadow_policy(c, only, top_hide)


# ---------------------------------------------------------------------------
#  MERGED CRAWLER TRACK BAND (무한궤도) — 1 ArrayMesh instead of ~69 loose shoe boxes
# ---------------------------------------------------------------------------
func _emit_tri_quad(verts: PackedVector3Array, norms: PackedVector3Array, idx: PackedInt32Array, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3) -> void:
	# Emits one quad (2 triangles) with explicit normal n; winding is auto-picked so the front face
	# matches n (Godot front faces satisfy (v2-v0).cross(v1-v0) ~ +normal, same as _build_ridge_mesh).
	var base: int = verts.size()
	verts.append(a)
	verts.append(b)
	verts.append(c)
	verts.append(d)
	norms.append(n)
	norms.append(n)
	norms.append(n)
	norms.append(n)
	if (c - a).cross(b - a).dot(n) >= 0.0:
		idx.append(base)
		idx.append(base + 1)
		idx.append(base + 2)
		idx.append(base)
		idx.append(base + 2)
		idx.append(base + 3)
	else:
		idx.append(base)
		idx.append(base + 2)
		idx.append(base + 1)
		idx.append(base)
		idx.append(base + 3)
		idx.append(base + 2)


func _emit_oriented_box(verts: PackedVector3Array, norms: PackedVector3Array, idx: PackedInt32Array, c: Vector3, hx: Vector3, hy: Vector3, hz: Vector3) -> void:
	# 6-face box from centre c and three half-axis vectors (must be mutually orthogonal).
	var nx: Vector3 = hx.normalized()
	var ny: Vector3 = hy.normalized()
	var nz: Vector3 = hz.normalized()
	var p: Array = []
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			for sz in [-1.0, 1.0]:
				p.append(c + hx * sx + hy * sy + hz * sz)
	# index = ((sx+1)/2)*4 + ((sy+1)/2)*2 + ((sz+1)/2)
	_emit_tri_quad(verts, norms, idx, p[4], p[5], p[7], p[6], nx)
	_emit_tri_quad(verts, norms, idx, p[0], p[1], p[3], p[2], -nx)
	_emit_tri_quad(verts, norms, idx, p[6], p[7], p[3], p[2], ny)
	_emit_tri_quad(verts, norms, idx, p[0], p[1], p[5], p[4], -ny)
	_emit_tri_quad(verts, norms, idx, p[1], p[3], p[7], p[5], nz)
	_emit_tri_quad(verts, norms, idx, p[0], p[2], p[6], p[4], -nz)


func _build_crawler_track_mesh(z0: float, z1: float, t_h: float, t_w: float, thick: float, cleat_h: float) -> ArrayMesh:
	# Solid wrapped track geometry: one closed rounded-loop band (bottom run, front arc, top run, rear
	# arc) + evenly spaced raised grouser cleats (surface 0, dark steel) + rubber cleat pads
	# (surface 1, rubber) — all merged into ONE cached ArrayMesh (1 node / 2 draw calls per track).
	var key: String = "%.3f_%.3f_%.3f_%.3f_%.4f_%.4f" % [z0, z1, t_h, t_w, thick, cleat_h]
	if _crawler_track_mesh_cache.has(key):
		return _crawler_track_mesh_cache[key]
	var R: float = t_h * 0.5
	var zc0: float = z0 + R
	var zc1: float = z1 - R
	var hw: float = t_w * 0.5
	var n_arc: int = 8
	var seg_list: Array = []
	# bottom run (z: zc0 -> zc1, y = 0, normal down)
	seg_list.append([Vector2(zc0, 0.0), Vector2(zc1, 0.0), Vector2(0.0, -1.0), Vector2(0.0, -1.0)])
	# front (+Z) arc around (zc1, R): angle -90deg -> +90deg
	for i in range(n_arc):
		var a0: float = -PI * 0.5 + PI * float(i) / float(n_arc)
		var a1: float = -PI * 0.5 + PI * float(i + 1) / float(n_arc)
		seg_list.append([Vector2(zc1 + R * cos(a0), R + R * sin(a0)), Vector2(zc1 + R * cos(a1), R + R * sin(a1)), Vector2(cos(a0), sin(a0)), Vector2(cos(a1), sin(a1))])
	# top run (z: zc1 -> zc0, y = t_h, normal up)
	seg_list.append([Vector2(zc1, t_h), Vector2(zc0, t_h), Vector2(0.0, 1.0), Vector2(0.0, 1.0)])
	# rear (-Z) arc around (zc0, R): angle +90deg -> +270deg
	for i in range(n_arc):
		var b0: float = PI * 0.5 + PI * float(i) / float(n_arc)
		var b1: float = PI * 0.5 + PI * float(i + 1) / float(n_arc)
		seg_list.append([Vector2(zc0 + R * cos(b0), R + R * sin(b0)), Vector2(zc0 + R * cos(b1), R + R * sin(b1)), Vector2(cos(b0), sin(b0)), Vector2(cos(b1), sin(b1))])
	var shoe_v := PackedVector3Array()
	var shoe_n := PackedVector3Array()
	var shoe_i := PackedInt32Array()
	var rub_v := PackedVector3Array()
	var rub_n := PackedVector3Array()
	var rub_i := PackedInt32Array()
	var seg_info: Array = []
	var total: float = 0.0
	for s in seg_list:
		var p0: Vector2 = s[0]
		var p1: Vector2 = s[1]
		var n0: Vector2 = s[2]
		var n1: Vector2 = s[3]
		var d2: Vector2 = p1 - p0
		var slen: float = d2.length()
		if slen < 0.0001:
			continue
		seg_info.append([p0, p1, n0, n1, slen, total, d2 / slen])
		total += slen
		# Vector2(z, y) -> Vector3(x, y, z)
		var o0l := Vector3(-hw, p0.y, p0.x)
		var o0r := Vector3(hw, p0.y, p0.x)
		var o1l := Vector3(-hw, p1.y, p1.x)
		var o1r := Vector3(hw, p1.y, p1.x)
		var i0l := Vector3(-hw, p0.y - n0.y * thick, p0.x - n0.x * thick)
		var i0r := Vector3(hw, p0.y - n0.y * thick, p0.x - n0.x * thick)
		var i1l := Vector3(-hw, p1.y - n1.y * thick, p1.x - n1.x * thick)
		var i1r := Vector3(hw, p1.y - n1.y * thick, p1.x - n1.x * thick)
		var n_avg := Vector3(0.0, n0.y + n1.y, n0.x + n1.x).normalized()
		# outer surface, inner surface and both side rims
		_emit_tri_quad(shoe_v, shoe_n, shoe_i, o0l, o0r, o1r, o1l, n_avg)
		_emit_tri_quad(shoe_v, shoe_n, shoe_i, i0l, i0r, i1r, i1l, -n_avg)
		_emit_tri_quad(shoe_v, shoe_n, shoe_i, o0r, i0r, i1r, o1r, Vector3(1.0, 0.0, 0.0))
		_emit_tri_quad(shoe_v, shoe_n, shoe_i, o0l, i0l, i1l, o1l, Vector3(-1.0, 0.0, 0.0))
	# evenly spaced grouser cleats along the whole loop (perimeter / spacing)
	var spacing: float = maxf(0.05, t_h * 0.72)
	var n_cleats: int = clampi(int(round(total / spacing)), 6, 48)
	var cleat_len: float = clampf(total / float(n_cleats) * 0.34, 0.02, 0.11)
	var cl_h: float = cleat_h
	for ci in range(n_cleats):
		var dist: float = (float(ci) + 0.5) * total / float(n_cleats)
		for s2 in seg_info:
			var sl: float = float(s2[4])
			var sc0: float = float(s2[5])
			if dist <= sc0 + sl or s2 == seg_info[seg_info.size() - 1]:
				var tt: float = clampf((dist - sc0) / sl, 0.0, 1.0)
				var pp: Vector2 = (s2[0] as Vector2).lerp(s2[1] as Vector2, tt)
				var nn: Vector2 = (s2[2] as Vector2).lerp(s2[3] as Vector2, tt).normalized()
				var tg: Vector2 = s2[6] as Vector2
				var p3 := Vector3(0.0, pp.y, pp.x)
				var n3 := Vector3(0.0, nn.y, nn.x)
				var t3 := Vector3(0.0, tg.y, tg.x)
				_emit_oriented_box(shoe_v, shoe_n, shoe_i, p3 + n3 * (cl_h * 0.5), Vector3(hw * 1.04, 0.0, 0.0), n3 * (cl_h * 0.5), t3 * (cleat_len * 0.5))
				_emit_oriented_box(rub_v, rub_n, rub_i, p3 + n3 * (cl_h + cl_h * 0.16), Vector3(hw * 0.86, 0.0, 0.0), n3 * (cl_h * 0.16), t3 * (cleat_len * 0.30))
				break
	var am := ArrayMesh.new()
	var arr: Array = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = shoe_v
	arr[Mesh.ARRAY_NORMAL] = shoe_n
	arr[Mesh.ARRAY_INDEX] = shoe_i
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var arr2: Array = []
	arr2.resize(Mesh.ARRAY_MAX)
	arr2[Mesh.ARRAY_VERTEX] = rub_v
	arr2[Mesh.ARRAY_NORMAL] = rub_n
	arr2[Mesh.ARRAY_INDEX] = rub_i
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr2)
	_crawler_track_mesh_cache[key] = am
	return am


func _add_crawler_track_band(parent: Node3D, z0: float, z1: float, t_h: float, t_w: float, thick: float, shoe_m: Material, rubber_m: Material, nm: String) -> MeshInstance3D:
	var am: ArrayMesh = _build_crawler_track_mesh(z0, z1, t_h, t_w, thick, maxf(0.006, t_h * 0.11))
	am.surface_set_material(0, shoe_m)
	if am.get_surface_count() > 1:
		am.surface_set_material(1, rubber_m)
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = am
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta("no_shadow", true)
	parent.add_child(mi)
	return mi


# ---------------------------------------------------------------------------
#  ENVIRONMENT (Forward+ ACES + SDFGI + SSAO + SSIL + subtle volumetric fog)
# ---------------------------------------------------------------------------
func _setup_environment() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sm := PanoramaSkyMaterial.new()
	sm.panorama = load("res://textures/sky_airy.jpg")
	sm.energy_multiplier = 1.05
	sky.sky_material = sm
	sky.radiance_size = Sky.RADIANCE_SIZE_512
	env.sky = sky
	env.background_energy_multiplier = 1.0
	# Neutral soft cool-white ambient so the warehouse reads as a bright, natural daytime factory
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution = 0.45
	env.ambient_light_color = Color(0.76, 0.82, 0.90)
	env.ambient_light_energy = 0.62
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.0
	env.tonemap_white = 6.0
	# --- 4) Crisp, strong SSAO + SSIL so piles, trucks, pillars, hopper and trucks sit heavy on the slab
	env.ssao_enabled = true
	env.ssao_radius = 2.8
	env.ssao_intensity = 3.3
	env.ssao_power = 2.1
	env.ssao_detail = 0.95
	env.ssao_horizon = 0.06
	env.ssao_sharpness = 0.98
	env.ssao_light_affect = 0.10
	env.ssil_enabled = true
	env.ssil_radius = 6.0
	env.ssil_intensity = 1.0
	env.ssil_normal_rejection = 1.0
	env.sdfgi_enabled = true
	env.sdfgi_use_occlusion = true
	env.sdfgi_read_sky_light = true
	env.sdfgi_cascades = 4
	env.sdfgi_min_cell_size = 0.4
	env.sdfgi_max_distance = 320.0
	env.sdfgi_cascade0_distance = 26.0
	env.sdfgi_energy = 0.9
	env.sdfgi_bounce_feedback = 0.4
	# --- 7) Screen-space reflections (wet concrete puddles mirror lights & trucks)
	env.ssr_enabled = true
	env.ssr_max_steps = 64
	env.ssr_fade_in = 0.12
	env.ssr_fade_out = 2.4
	env.ssr_depth_tolerance = 0.25
	env.glow_enabled = true
	env.glow_intensity = 0.14
	env.glow_strength = 1.0
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.15
	# --- 10) Subtle volumetric light shafts near the open shutter doors only (not a milky interior)
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.0009
	env.volumetric_fog_albedo = Color(0.80, 0.85, 0.92)
	env.volumetric_fog_emission = Color(0.0, 0.0, 0.0)
	env.volumetric_fog_emission_energy = 0.0
	env.volumetric_fog_length = 150.0
	env.volumetric_fog_detail_spread = 1.25
	env.volumetric_fog_gi_inject = 0.35
	env.volumetric_fog_anisotropy = 0.55
	env.volumetric_fog_ambient_inject = 0.08
	env.volumetric_fog_sky_affect = 0.0
	env.volumetric_fog_temporal_reprojection_enabled = true
	env.volumetric_fog_temporal_reprojection_amount = 0.9
	env.fog_enabled = true
	env.fog_density = 0.00025
	env.fog_light_color = Color(0.62, 0.70, 0.82)
	env.fog_sky_affect = 0.0
	# --- 12) Filmic color grade: adjustments + procedural 3D LUT (neutral highlights, cool shadows)
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.05
	env.adjustment_saturation = 0.98
	env.adjustment_brightness = 1.03
	env.adjustment_color_correction = _build_grade_lut(32)
	we.environment = env
	add_child(we)


func _add_light_shaft(pos: Vector3, target: Vector3, col: Color, energy: float, angle_deg: float, fog_energy: float, reach_m: float) -> void:
	var sl := SpotLight3D.new()
	sl.light_color = col
	sl.light_energy = energy
	sl.light_specular = 0.35
	sl.light_volumetric_fog_energy = fog_energy
	sl.spot_range = reach_m
	sl.spot_angle = angle_deg
	sl.spot_angle_attenuation = 1.1
	sl.spot_attenuation = 1.15
	sl.shadow_enabled = false
	sl.layers = 3
	add_child(sl)
	sl.look_at_from_position(pos, target, Vector3.UP)


func _setup_lights() -> void:
	# --- 6) Sun — natural neutral daylight key light raking across the open shutters & pile
	var sun := DirectionalLight3D.new()
	sun.name = "SunKeyLight"
	sun.light_color = Color(1.0, 0.96, 0.90)
	sun.light_energy = 2.4
	sun.light_angular_distance = 0.9
	sun.light_volumetric_fog_energy = 1.35
	sun.shadow_enabled = true
	# 60fps: 2 cascades instead of 4 (half the shadow-map passes) over the factory footprint only
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_blend_splits = true
	sun.directional_shadow_split_1 = 0.14
	sun.directional_shadow_split_2 = 0.32
	sun.directional_shadow_split_3 = 0.6
	sun.directional_shadow_fade_start = 0.85
	sun.directional_shadow_max_distance = 130.0
	sun.shadow_bias = 0.045
	sun.shadow_normal_bias = 1.5
	sun.shadow_blur = 1.5
	sun.layers = 1
	add_child(sun)
	sun.look_at_from_position(Vector3(70.0, 36.0, 84.0), Vector3(0.0, 6.0, 20.0), Vector3.UP)
	# CCTV-only sun twin: same direction/colour, NO shadows, visible only to the CCTV monitor cameras
	# (render layer 2). The real shadow-casting sun lives on layer 1 only, so the 4 CCTV SubViewports
	# get bright sunlight without re-rendering any shadow maps.
	var sun_cctv := DirectionalLight3D.new()
	sun_cctv.name = "SunCCTVFill"
	sun_cctv.light_color = Color(1.0, 0.96, 0.90)
	sun_cctv.light_energy = 2.4
	sun_cctv.light_angular_distance = 0.9
	sun_cctv.light_volumetric_fog_energy = 0.0
	sun_cctv.shadow_enabled = false
	sun_cctv.layers = 2
	add_child(sun_cctv)
	sun_cctv.look_at_from_position(Vector3(70.0, 36.0, 84.0), Vector3(0.0, 6.0, 20.0), Vector3.UP)

	# High-bay LED lighting — bright, even daytime factory illumination with soft SSAO grounding.
	var bay_x: Array = [-72.0, -44.0, -16.0, 12.0, 40.0, 68.0]
	var bay_z: Array = [-54.0, -20.0, 16.0, 52.0, 96.0]
	for bz in bay_z:
		for bx in bay_x:
			var sl := SpotLight3D.new()
			sl.position = Vector3(bx, W_H - 2.4, bz)
			sl.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
			var is_lane: bool = bx > 40.0
			sl.light_color = Color(0.86, 0.92, 1.0) if is_lane else Color(1.0, 0.93, 0.84)
			sl.light_energy = 92.0
			sl.light_specular = 0.32
			sl.spot_range = 122.0
			sl.spot_angle = 78.0
			sl.spot_angle_attenuation = 2.4
			sl.spot_attenuation = 1.25
			sl.light_volumetric_fog_energy = 0.08
			# 60fps: interior high-bay lights cast no per-frame shadow maps (the sun + SSAO ground the scene)
			sl.shadow_enabled = false
			sl.layers = 3
			add_child(sl)

	# Subtle warm fill over the staggered loading bays (one over every conveyor exit chute / road bay)
	for li_l in range(CONVEYOR_LANES.size()):
		var lx: float = float(CONVEYOR_LANES[li_l]["x"])
		var ol := OmniLight3D.new()
		ol.position = Vector3(lx, 12.5, float(LANE_EXIT_Z[li_l]))
		ol.light_color = Color(1.0, 0.93, 0.85)
		ol.light_energy = 2.8
		ol.omni_range = 28.0
		ol.omni_attenuation = 1.3
		ol.light_volumetric_fog_energy = 0.12
		ol.shadow_enabled = false
		ol.layers = 3
		add_child(ol)
	var intake_l := OmniLight3D.new()
	intake_l.position = Vector3((float(CONVEYOR_LANES[0]["x"]) + float(CONVEYOR_LANES[2]["x"])) * 0.5, 6.0, CONV_INTAKE_Z + 1.5)
	intake_l.light_color = Color(1.0, 0.94, 0.86)
	intake_l.light_energy = 2.4
	intake_l.omni_range = 20.0
	intake_l.omni_attenuation = 1.3
	intake_l.light_volumetric_fog_energy = 0.12
	add_child(intake_l)

	# --- 10) Subtle volumetric light shafts only at the 6 open roll-up shutters (3 WEST entrances,
	#     3 EAST exits; there are no north/south shutters anymore)
	# Warm sunlight streaming in through the 3 WEST entrance gates
	for li_sha in range(LANE_ROAD_Z.size()):
		var rz_w: float = float(LANE_ROAD_Z[li_sha])
		_add_light_shaft(Vector3(W_X0 + 1.5, 8.4, rz_w), Vector3(W_X0 + 36.0, 0.8, rz_w), Color(1.0, 0.94, 0.84), 6.0, 19.0, 14.0, 72.0)
	# Cool sky-bounce shafts through the 3 EAST horizontal-road exit gates
	for li_sha2 in range(LANE_ROAD_Z.size()):
		var rz_s: float = float(LANE_ROAD_Z[li_sha2])
		_add_light_shaft(Vector3(W_X1 - 1.5, 8.4, rz_s), Vector3(W_X1 - 36.0, 0.8, rz_s), Color(0.84, 0.91, 1.0), 6.0, 19.0, 13.0, 72.0)


# ---------------------------------------------------------------------------
#  MEGA WOODCHIP FACTORY WAREHOUSE (196m x 186m x 52m — floor extended south to W_Z1 = 108)
# ---------------------------------------------------------------------------

func _wall_segment(width: float, cx: float, cz: float, ry: float) -> void:
	if width <= 0.1:
		return
	_add_box(self, Vector3(width, W_LOWER_H, 0.8), Vector3(cx, W_LOWER_H * 0.5, cz), _wall_low_mat, Vector3(0.0, ry, 0.0))
	_add_box(self, Vector3(width, W_H - W_LOWER_H, 0.8), Vector3(cx, W_LOWER_H + (W_H - W_LOWER_H) * 0.5, cz), _wall_up_mat, Vector3(0.0, ry, 0.0))


func _fx_quad_batch_mesh(list: Array, material: Material, nm: String) -> MeshInstance3D:
	# One draw call for many flat decal quads: entries are dictionaries
	#   {"x","y","z","sx","sz","rot","col"}  (stain / paint)  or  {"strip": true, "a": Vector3, "b": Vector3, "h": float, "cb": Color, "ct": Color, "nx", "nz"} (wall grime gradient strips)
	if list.is_empty():
		return null
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	for it in list:
		var d: Dictionary = it
		var base: int = verts.size()
		if bool(d.get("strip", false)):
			var a: Vector3 = d["a"]
			var b2: Vector3 = d["b"]
			var up := Vector3(0.0, float(d["h"]), 0.0)
			var n := Vector3(float(d.get("nx", 0.0)), 0.0, float(d.get("nz", 1.0))).normalized()
			verts.append(a)
			verts.append(b2)
			verts.append(b2 + up)
			verts.append(a + up)
			for _k in range(4):
				norms.append(n)
			uvs.append(Vector2(0.0, 0.0))
			uvs.append(Vector2(1.0, 0.0))
			uvs.append(Vector2(1.0, 1.0))
			uvs.append(Vector2(0.0, 1.0))
			var cb: Color = d["cb"]
			var ct: Color = d["ct"]
			cols.append(cb)
			cols.append(cb)
			cols.append(ct)
			cols.append(ct)
			idx.append_array(PackedInt32Array([base, base + 1, base + 2, base, base + 2, base + 3]))
		else:
			var cx: float = float(d["x"])
			var cy: float = float(d["y"])
			var cz: float = float(d["z"])
			var sx: float = float(d["sx"]) * 0.5
			var sz: float = float(d["sz"]) * 0.5
			var rot: float = float(d.get("rot", 0.0))
			var ca: float = cos(rot)
			var sa: float = sin(rot)
			var c: Color = d["col"]
			var corners: Array = [Vector2(-sx, -sz), Vector2(sx, -sz), Vector2(sx, sz), Vector2(-sx, sz)]
			for q in corners:
				var qv: Vector2 = q
				verts.append(Vector3(cx + qv.x * ca + qv.y * sa, cy, cz - qv.x * sa + qv.y * ca))
				norms.append(Vector3.UP)
				cols.append(c)
			uvs.append(Vector2(0.0, 0.0))
			uvs.append(Vector2(1.0, 0.0))
			uvs.append(Vector2(1.0, 1.0))
			uvs.append(Vector2(0.0, 1.0))
			idx.append_array(PackedInt32Array([base, base + 2, base + 1, base, base + 3, base + 2]))
	var arr: Array = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_COLOR] = cols
	arr[Mesh.ARRAY_INDEX] = idx
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = am
	mi.material_override = material
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta("no_shadow", true)
	add_child(mi)
	return mi


func _build_env_dressing() -> void:
	# PHOTOREAL ENVIRONMENT FINISH (1차 실사 마감) — all decals are batched into THREE meshes (stains /
	# AO, floor paint, wall grime strips) so the 60 fps budget stays intact (zero shadow casters added).
	var rng := Rng32.new(0x27C0DE)
	var stains: Array = []      # radial soft blobs (oil, sawdust drift, tyre/track streaks, cracks, contact AO)
	var paint: Array = []       # crisp opaque floor paint (yellow safety lines, zone frames, stockpile outline)
	var grime: Array = []       # vertical gradient strips on the wall bottoms
	# ---------- 1) SAWDUST / WOODCHIP DRIFT ring hugging the whole 27 m pile skirt ----------
	var ring_n: int = 54
	for i in range(ring_n):
		var t: float = TAU * (float(i) + 0.4 * (rng.next() - 0.5)) / float(ring_n)
		var rho: float = 1.015 + rng.next() * 0.06
		var px: float = PILE_CENTER.x + cos(t) * PILE_RADIUS_X * rho
		var pz: float = PILE_CENTER.y + sin(t) * PILE_RADIUS * rho
		if px < W_X0 + 4.0 or px > W_X1 - 4.0 or pz < W_Z0 + 2.5 or pz > W_Z1 - 2.5:
			continue
		var tang: float = atan2(cos(t) * PILE_RADIUS, sin(t) * PILE_RADIUS_X)
		stains.append({"x": px, "y": 0.0235, "z": pz, "sx": 4.5 + rng.next() * 4.5, "sz": 2.6 + rng.next() * 2.2, "rot": tang + (rng.next() - 0.5) * 0.5, "col": Color(0.56, 0.43, 0.28, 0.24 + rng.next() * 0.12)})
	# extra sawdust spill patches at the 3 hopper feet and around the cyclone / reel
	for def in CONVEYOR_LANES:
		var lx: float = float(def["x"])
		stains.append({"x": lx, "y": 0.0235, "z": -2.6, "sx": 7.5, "sz": 5.0, "rot": 0.0, "col": Color(0.58, 0.44, 0.28, 0.22)})
		stains.append({"x": lx + 1.2, "y": 0.0236, "z": 1.6, "sx": 3.4, "sz": 2.6, "rot": 0.4, "col": Color(0.55, 0.42, 0.27, 0.18)})
	stains.append({"x": CYCLONE_POS.x, "y": 0.0235, "z": CYCLONE_POS.z, "sx": 8.5, "sz": 7.5, "rot": 0.0, "col": Color(0.50, 0.38, 0.24, 0.20)})
	stains.append({"x": HOSE_REEL_POS.x, "y": 0.0235, "z": HOSE_REEL_POS.z, "sx": 4.6, "sz": 4.0, "rot": 0.3, "col": Color(0.48, 0.36, 0.23, 0.18)})
	# ---------- 2) TYRE / CRAWLER TRACK streaks on the apron & road edges ----------
	for i in range(9):
		var bx: float = -70.0 + float(i) * 17.5 + (rng.next() - 0.5) * 3.0
		var bz: float = 1.2 + rng.next() * 4.6
		for side in [-1.0, 1.0]:
			stains.append({"x": bx + side * 0.62, "y": 0.0238, "z": bz, "sx": 0.62, "sz": 4.2 + rng.next() * 2.2, "rot": PI * 0.5 + (rng.next() - 0.5) * 0.06, "col": Color(0.05, 0.05, 0.06, 0.20)})
	for i in range(6):
		# short crawler-tread ladders (무한궤도 자국) near the apron
		var cx2: float = -55.0 + float(i) * 21.0 + (rng.next() - 0.5) * 4.0
		var cz2: float = 4.4 + rng.next() * 2.0
		for k in range(9):
			stains.append({"x": cx2, "y": 0.0239, "z": cz2 - 1.6 + float(k) * 0.40, "sx": 1.35, "sz": 0.17, "rot": (rng.next() - 0.5) * 0.05, "col": Color(0.04, 0.04, 0.05, 0.30)})
	# ---------- 3) OIL / MOISTURE stains ----------
	var oil_pts: Array = [Vector2(11.6, 3.6), Vector2(24.6, -0.4), Vector2(17.2, 6.4), Vector2(-22.0, 0.4), Vector2(-31.5, 2.8), Vector2(3.5, 1.1), Vector2(9.5, -0.8), Vector2(27.5, 3.2), Vector2(-47.0, 3.0), Vector2(41.0, 2.2), Vector2(-64.0, 0.5), Vector2(52.0, 4.0)]
	for op in oil_pts:
		var ov: Vector2 = op
		stains.append({"x": ov.x, "y": 0.0241, "z": ov.y, "sx": 2.2 + rng.next() * 2.6, "sz": 1.8 + rng.next() * 2.0, "rot": rng.next() * TAU, "col": Color(0.07, 0.055, 0.04, 0.30)})
		stains.append({"x": ov.x + (rng.next() - 0.5) * 1.4, "y": 0.0242, "z": ov.y + (rng.next() - 0.5) * 1.4, "sx": 1.0 + rng.next() * 1.2, "sz": 0.9 + rng.next() * 1.0, "rot": rng.next() * TAU, "col": Color(0.05, 0.045, 0.035, 0.34)})
	# ---------- 4) FLOOR CRACKS (thin tapered dark streaks) ----------
	for i in range(44):
		var kx: float = W_X0 + 6.0 + rng.next() * (W_X1 - W_X0 - 12.0)
		var kz: float = -12.0 + rng.next() * (W_Z1 + 8.0)
		if _get_height_at(kx, kz) > 0.2:
			continue
		var ka: float = rng.next() * TAU
		var klen: float = 2.6 + rng.next() * 4.4
		stains.append({"x": kx, "y": 0.0233, "z": kz, "sx": klen, "sz": 0.12 + rng.next() * 0.06, "rot": ka, "col": Color(0.035, 0.035, 0.04, 0.55)})
	# ---------- 5) WALL-BASE CONTACT AO (soft dark halo along every inner wall) ----------
	var ao_h: float = 0.26
	for wx in range(int(W_X0) + 8, int(W_X1), 14):
		stains.append({"x": float(wx), "y": 0.0215, "z": W_Z0 + 1.6, "sx": 11.0, "sz": 4.2, "rot": 0.0, "col": Color(0.0, 0.0, 0.0, ao_h)})
		stains.append({"x": float(wx), "y": 0.0215, "z": W_Z1 - 1.7, "sx": 11.0, "sz": 4.4, "rot": 0.0, "col": Color(0.0, 0.0, 0.0, ao_h)})
	for wz in range(int(W_Z0) + 8, int(W_Z1), 14):
		stains.append({"x": W_X0 + 1.6, "y": 0.0215, "z": float(wz), "sx": 4.2, "sz": 11.0, "rot": 0.0, "col": Color(0.0, 0.0, 0.0, ao_h)})
		stains.append({"x": W_X1 - 1.7, "y": 0.0215, "z": float(wz), "sx": 4.4, "sz": 11.0, "rot": 0.0, "col": Color(0.0, 0.0, 0.0, ao_h)})
	# contact AO under hoppers, cyclone, reel and the 3 conveyor lines
	for def2 in CONVEYOR_LANES:
		var lx2: float = float(def2["x"])
		stains.append({"x": lx2, "y": 0.0218, "z": -3.2, "sx": 6.2, "sz": 5.4, "rot": 0.0, "col": Color(0.0, 0.0, 0.0, 0.36)})
	stains.append({"x": CYCLONE_POS.x, "y": 0.0218, "z": CYCLONE_POS.z, "sx": 7.6, "sz": 6.8, "rot": 0.0, "col": Color(0.0, 0.0, 0.0, 0.38)})
	stains.append({"x": HOSE_REEL_POS.x, "y": 0.0218, "z": HOSE_REEL_POS.z, "sx": 4.4, "sz": 4.0, "rot": 0.0, "col": Color(0.0, 0.0, 0.0, 0.34)})
	for li_c in range(conv_machines.size()):
		var cm_c: Dictionary = conv_machines[li_c]
		var bl_c: float = float(cm_c["length"])
		var ex_c: Vector3 = cm_c["exit"]
		var in_c: Vector3 = cm_c["intake"]
		var mid_c: Vector3 = (ex_c + in_c) * 0.5
		var yaw_c: float = atan2(ex_c.x - in_c.x, ex_c.z - in_c.z)
		stains.append({"x": mid_c.x, "y": 0.0212, "z": mid_c.z, "sx": 2.6, "sz": bl_c * 0.9, "rot": -yaw_c, "col": Color(0.0, 0.0, 0.0, 0.24)})
	# ---------- 6) YELLOW SAFETY PAINT (opaque floor markings) ----------
	var yel := Color(0.86, 0.66, 0.10, 1.0)
	var yel_worn := Color(0.62, 0.50, 0.14, 1.0)
	# 6a) stockpile zone outline following the 27 m pile footprint (rho = 1.045)
	var seg: int = 56
	for i in range(seg):
		var t0: float = TAU * float(i) / float(seg)
		var t1: float = TAU * float(i + 1) / float(seg)
		var tm: float = (t0 + t1) * 0.5
		var pxm: float = PILE_CENTER.x + cos(tm) * PILE_RADIUS_X * 1.045
		var pzm: float = PILE_CENTER.y + sin(tm) * PILE_RADIUS * 1.045
		if pxm < W_X0 + 3.0 or pxm > W_X1 - 3.0 or pzm < W_Z0 + 1.2 or pzm > W_Z1 - 1.2:
			continue
		var p0x: float = PILE_CENTER.x + cos(t0) * PILE_RADIUS_X * 1.045
		var p0z: float = PILE_CENTER.y + sin(t0) * PILE_RADIUS * 1.045
		var p1x: float = PILE_CENTER.x + cos(t1) * PILE_RADIUS_X * 1.045
		var p1z: float = PILE_CENTER.y + sin(t1) * PILE_RADIUS * 1.045
		var slen2: float = sqrt((p1x - p0x) * (p1x - p0x) + (p1z - p0z) * (p1z - p0z)) * 1.04
		var ang2: float = atan2(-(p1z - p0z), p1x - p0x)
		paint.append({"x": pxm, "y": 0.0335, "z": pzm, "sx": slen2, "sz": 0.22, "rot": ang2, "col": yel_worn if (i % 7 == 3) else yel})
	# 6b) cyclone + hose-reel work zone frame (rectangle with corner ticks)
	var zx0: float = 11.6
	var zx1: float = 23.6
	var zz0: float = -1.7
	var zz1: float = 5.2
	var zy: float = 0.034
	paint.append({"x": (zx0 + zx1) * 0.5, "y": zy, "z": zz0, "sx": zx1 - zx0, "sz": 0.18, "rot": 0.0, "col": yel})
	paint.append({"x": (zx0 + zx1) * 0.5, "y": zy, "z": zz1, "sx": zx1 - zx0, "sz": 0.18, "rot": 0.0, "col": yel_worn})
	paint.append({"x": zx0, "y": zy, "z": (zz0 + zz1) * 0.5, "sx": 0.18, "sz": zz1 - zz0, "rot": 0.0, "col": yel})
	paint.append({"x": zx1, "y": zy, "z": (zz0 + zz1) * 0.5, "sx": 0.18, "sz": zz1 - zz0, "rot": 0.0, "col": yel_worn})
	for cx3 in [zx0, zx1 - 0.9]:
		for cz3 in [zz0 + 0.05, zz1 - 0.95]:
			paint.append({"x": cx3 + 0.45, "y": 0.0342, "z": cz3 + 0.45, "sx": 1.15, "sz": 0.14, "rot": PI * 0.25, "col": Color(0.10, 0.10, 0.11, 1.0)})
	# 6c) per-hopper loading bay frames (one yellow U-frame in front of every hopper)
	for def3 in CONVEYOR_LANES:
		var hx3: float = float(def3["x"])
		paint.append({"x": hx3, "y": 0.034, "z": 2.35, "sx": 4.8, "sz": 0.16, "rot": 0.0, "col": yel})
		for sx3 in [-2.4, 2.4]:
			paint.append({"x": hx3 + sx3, "y": 0.034, "z": 0.9, "sx": 0.16, "sz": 2.9, "rot": 0.0, "col": yel_worn})
	# 6d) long walkway lines from the spawn apron toward the west/east apron (two dashed lanes)
	for side4 in [-1.0, 1.0]:
		for i4 in range(8):
			var wx4: float = -14.0 + side4 * (6.0 + float(i4) * 5.6)
			paint.append({"x": wx4, "y": 0.0335, "z": 6.2, "sx": 0.14, "sz": 2.6, "rot": 0.0, "col": yel_worn})
	# ---------- 7) WALL-BOTTOM WEATHERING (grime gradient strips) ----------
	var dk_bot := Color(0.13, 0.11, 0.085, 0.42)
	var dk_top := Color(0.13, 0.11, 0.085, 0.0)
	var wet_bot := Color(0.06, 0.07, 0.06, 0.40)
	# north wall (inner face z = W_Z0 + 0.4): strip from west to east, normal +Z
	var x_c: float = W_X0 + 1.0
	while x_c < W_X1 - 1.0:
		var wseg: float = 9.0 + rng.next() * 9.0
		var x_end: float = minf(W_X1 - 1.0, x_c + wseg)
		if x_end - x_c > 2.0:
			var dk: bool = rng.next() < 0.6
			grime.append({"strip": true, "a": Vector3(x_c, 0.0, W_Z0 + 0.42), "b": Vector3(x_end, 0.0, W_Z0 + 0.42), "h": 1.9 + rng.next() * 1.9, "cb": (wet_bot if dk else dk_bot), "ct": dk_top, "nx": 0.0, "nz": 1.0})
		x_c = x_end + 0.3 + rng.next() * 1.5
	# west wall inner face x = W_X0 + 0.4, normal +X
	var z_c: float = W_Z0 + 1.0
	while z_c < W_Z1 - 1.0:
		var wseg2: float = 8.0 + rng.next() * 8.0
		var z_end: float = minf(W_Z1 - 1.0, z_c + wseg2)
		if z_end - z_c > 2.0:
			grime.append({"strip": true, "a": Vector3(W_X0 + 0.42, 0.0, z_c), "b": Vector3(W_X0 + 0.42, 0.0, z_end), "h": 1.7 + rng.next() * 1.7, "cb": (wet_bot if rng.next() < 0.45 else dk_bot), "ct": dk_top, "nx": 1.0, "nz": 0.0})
		z_c = z_end + 0.3 + rng.next() * 1.4
	# east wall inner face x = W_X1 - 0.4, normal -X
	z_c = W_Z0 + 1.0
	while z_c < W_Z1 - 1.0:
		var wseg3: float = 8.0 + rng.next() * 8.0
		var z_end2: float = minf(W_Z1 - 1.0, z_c + wseg3)
		if z_end2 - z_c > 2.0:
			grime.append({"strip": true, "a": Vector3(W_X1 - 0.42, 0.0, z_end2), "b": Vector3(W_X1 - 0.42, 0.0, z_c), "h": 1.7 + rng.next() * 1.6, "cb": (wet_bot if rng.next() < 0.45 else dk_bot), "ct": dk_top, "nx": -1.0, "nz": 0.0})
		z_c = z_end2 + 0.3 + rng.next() * 1.4
	# south wall inner face z = W_Z1 - 0.4, normal -Z
	x_c = W_X0 + 1.0
	while x_c < W_X1 - 1.0:
		var wseg4: float = 9.0 + rng.next() * 9.0
		var x_end2: float = minf(W_X1 - 1.0, x_c + wseg4)
		if x_end2 - x_c > 2.0:
			grime.append({"strip": true, "a": Vector3(x_end2, 0.0, W_Z1 - 0.42), "b": Vector3(x_c, 0.0, W_Z1 - 0.42), "h": 1.9 + rng.next() * 1.8, "cb": (wet_bot if rng.next() < 0.5 else dk_bot), "ct": dk_top, "nx": 0.0, "nz": -1.0})
		x_c = x_end2 + 0.3 + rng.next() * 1.5
	# ---------- materials + emit 3 batched meshes ----------
	var stain_mat := StandardMaterial3D.new()
	stain_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	stain_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	stain_mat.albedo_texture = _blob_tex
	stain_mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
	stain_mat.vertex_color_use_as_albedo = true
	stain_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	stain_mat.render_priority = 1
	stain_mat.disable_receive_shadows = true
	stain_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var stain_mi: MeshInstance3D = _fx_quad_batch_mesh(stains, stain_mat, "FloorStainAO")
	var paint_mat := StandardMaterial3D.new()
	paint_mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
	paint_mat.vertex_color_use_as_albedo = true
	paint_mat.roughness = 0.72
	paint_mat.metallic = 0.0
	paint_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var paint_mi: MeshInstance3D = _fx_quad_batch_mesh(paint, paint_mat, "FloorSafetyPaint")
	var grime_mat := StandardMaterial3D.new()
	grime_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	grime_mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
	grime_mat.vertex_color_use_as_albedo = true
	grime_mat.roughness = 0.95
	grime_mat.metallic = 0.0
	grime_mat.metallic_specular = 0.05
	grime_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	grime_mat.disable_receive_shadows = false
	var grime_mi: MeshInstance3D = _fx_quad_batch_mesh(grime, grime_mat, "WallWeatheringStrips")
	# ---------- 8) column base bumper collars (yellow/black) + taped hazard bands on the south columns ----------
	var bumper_y_mat := StandardMaterial3D.new()
	bumper_y_mat.albedo_color = Color(0.86, 0.66, 0.10)
	bumper_y_mat.roughness = 0.62
	bumper_y_mat.metallic = 0.0
	for col_x in range(-96, 101, 18):
		if absf(float(col_x) - PILE_CENTER.x) < 8.0:
			continue
		var czc: float = W_Z1 - 0.55
		var cb1: MeshInstance3D = _add_box(self, Vector3(1.5, 0.62, 1.5), Vector3(float(col_x), 0.31, czc), bumper_y_mat)
		cb1.set_meta("no_shadow", true)
		var cb2: MeshInstance3D = _add_box(self, Vector3(1.54, 0.20, 1.54), Vector3(float(col_x), 0.70, czc), _mat_painted_dark)
		cb2.set_meta("no_shadow", true)
	env_dressing_stats = {"stains": stains.size(), "paint": paint.size(), "grime": grime.size(), "batches": [stain_mi != null, paint_mi != null, grime_mi != null], "collars": 0}
	_dbg("env dressing: stains=%d paint=%d grime=%d" % [stains.size(), paint.size(), grime.size()])


func _build_warehouse() -> void:
	# Real photo-scanned CC0 concrete (ambientCG Concrete031, 2K PBR, NormalGL + AO) — uniform
	# natural matte gray slab with saw-cut joints, no repeating dark blotches.
	var concrete := _pbr("res://textures/concrete_albedo.png", "res://textures/concrete_normal.png", "res://textures/concrete_roughness.png", 0.15, true, Color(0.96, 0.97, 1.0), 0.0, 1.35, "res://textures/concrete_ao.png")
	_wall_low_mat = concrete
	# Painted corrugated steel walls & roof — real CC0 CorrugatedSteel003 albedo + NormalGL + roughness
	_wall_up_mat = _mat_corrugated
	_roof_mat = _mat_corrugated_roof
	# 3) scratched / oiled bare steel beams (ambientCG Metal038) instead of flat colour
	_beam_mat = _mat_steel_bare
	_shutter_mat = _mat_painted_yellow
	_slat_mat = _mat_steel_light
	_led_mat = _emissive(Color(1.0, 0.98, 0.94), Color(1.0, 0.95, 0.88), 2.4)
	_yellow_line_mat = _std(Color(0.8, 0.64, 0.08), 0.05, 0.72)
	_white_line_mat = _std(Color(0.78, 0.8, 0.83), 0.0, 0.75)

	var asphalt := _pbr("res://textures/asphalt_albedo.png", "res://textures/asphalt_normal.png", "res://textures/asphalt_roughness.png", 0.28, true, Color(1.0, 1.0, 1.0), 0.0, 1.35)
	var gravel := _pbr("res://textures/gravel_albedo.png", "", "", 0.14, true, Color(1.0, 1.0, 1.0), 0.0, 1.0)

	var len_x: float = W_X1 - W_X0
	var mid_x: float = (W_X0 + W_X1) * 0.5
	var len_z: float = W_Z1 - W_Z0
	var mid_z: float = (W_Z0 + W_Z1) * 0.5

	# --- Concrete mega floor slab (top at y = 0, carved pile rests on it)
	_add_box(self, Vector3(len_x, 0.4, len_z), Vector3(mid_x, -0.2, mid_z), concrete)
	# --- Exterior crushed-gravel yard far beyond the walls
	_add_plane(self, 720.0, 720.0, Vector3(2.0, -0.06, 0.0), gravel)

	# --- WEST entrance wall + EAST exit wall, each with 3 matching roll-up gates (one per horizontal
	#     truck road, 13 m wide x 11.85 m clear so even the 450t mega haul truck fits through BOTH).
	#     One-way drive-through: trucks enter through the WEST (left) gates and exit through the EAST
	#     (right) gates, driving straight +X the whole way with zero reversing.
	for wall_side in [W_X0, W_X1]:
		var wx: float = wall_side
		var w_cur_z: float = W_Z0
		for li_e in range(LANE_ROAD_Z.size()):
			var rz_e: float = float(LANE_ROAD_Z[li_e])
			var eg_z0: float = rz_e - EAST_GATE_HALF
			var eg_z1: float = rz_e + EAST_GATE_HALF
			var eg_seg: float = eg_z0 - w_cur_z
			if eg_seg > 0.1:
				_wall_segment(eg_seg, wx, w_cur_z + eg_seg * 0.5, PI * 0.5)
			var eg_top: float = GATE_TOP_NORTH
			var eg_hdr: float = W_H - eg_top
			_add_box(self, Vector3(0.8, eg_hdr, (eg_z1 - eg_z0) + 0.4), Vector3(wx, eg_top + eg_hdr * 0.5, rz_e), _wall_up_mat)
			_add_box(self, Vector3(1.15, eg_top, 0.75), Vector3(wx, eg_top * 0.5, eg_z0), _shutter_mat)
			_add_box(self, Vector3(1.15, eg_top, 0.75), Vector3(wx, eg_top * 0.5, eg_z1), _shutter_mat)
			_add_box(self, Vector3(1.15, 0.85, (eg_z1 - eg_z0) + 0.85), Vector3(wx, eg_top, rz_e), _shutter_mat)
			_add_cyl(self, 0.65, 0.65, eg_z1 - eg_z0, 16, Vector3(wx, eg_top - 0.6, rz_e), _slat_mat, Vector3(PI * 0.5, 0.0, 0.0))
			_add_box(self, Vector3(0.5, 0.9, (eg_z1 - eg_z0) - 0.5), Vector3(wx, eg_top - 1.35, rz_e), _slat_mat)
			w_cur_z = eg_z1
		var w_rest: float = W_Z1 - w_cur_z
		if w_rest > 0.1:
			_wall_segment(w_rest, wx, w_cur_z + w_rest * 0.5, PI * 0.5)

	# --- North & South walls are FULL SOLID WALLS: ZERO shutters / gates on them. Trucks only enter
	#     through the 3 WEST entrance shutters and leave through the 3 EAST exit shutters along the 3
	#     horizontal roads (ㅡ / ㅡ / ㅡ); there are no vertical roads or north/south doors anywhere.
	#     The upper NORTH wall carries the giant 2x2 CCTV Jumbotron (田) from y = 13 up to y = 49.
	for wz_v in [W_Z0, W_Z1]:
		_wall_segment(len_x, mid_x, float(wz_v), 0.0)

	# --- 3 independent HORIZONTAL TRUCK ROADS (straight along X), each with its own asphalt lane on the
	#     concrete floor, yellow safety edge stripes and a dashed white centre line leading out through
	#     its own east roll-up gate (road i serves conveyor lane i only, 18 m apart along Z).
	for li_r in range(CONVEYOR_LANES.size()):
		var rz_r: float = float(LANE_ROAD_Z[li_r])
		var rx0: float = float(LANE_ROAD_X0[li_r])
		var rin_len: float = W_X1 - rx0
		_add_plane(self, rin_len, ROAD_HALF_W * 2.0, Vector3(rx0 + rin_len * 0.5, 0.022, rz_r), asphalt)
		for off_r in [-(ROAD_HALF_W - 0.3), ROAD_HALF_W - 0.3]:
			_add_plane(self, rin_len, 0.30, Vector3(rx0 + rin_len * 0.5, 0.032, rz_r + off_r), _yellow_line_mat)
		var dxm: float = rx0 + 2.6
		while dxm < W_X1 - 1.2:
			_add_plane(self, 2.6, 0.22, Vector3(dxm, 0.033, rz_r), _white_line_mat)
			dxm += 5.4

	# --- Exterior asphalt aprons outside the WEST entrance gates and the EAST exit gates (both sides
	#     get the same lane markings and concrete kerbs so trucks approach and leave on finished road)
	for apron_side in [-1.0, 1.0]:
		var ext_len_x: float = 78.0
		var ext_x0: float = (W_X0 - ext_len_x) if apron_side < 0.0 else W_X1
		var ext_cx: float = ext_x0 + ext_len_x * 0.5
		for li_e2 in range(CONVEYOR_LANES.size()):
			var rz_o: float = float(LANE_ROAD_Z[li_e2])
			_add_plane(self, ext_len_x, ROAD_HALF_W * 2.0 + 1.0, Vector3(ext_cx, 0.02, rz_o), asphalt)
			for off_y in [-(ROAD_HALF_W - 0.1), ROAD_HALF_W - 0.1]:
				_add_plane(self, ext_len_x, 0.32, Vector3(ext_cx, 0.035, rz_o + off_y), _yellow_line_mat)
			var dxe: float = ext_x0 + 4.0
			while dxe < ext_x0 + ext_len_x - 4.0:
				_add_plane(self, 3.0, 0.26, Vector3(dxe, 0.036, rz_o), _white_line_mat)
				dxe += 8.4
			for cz_o in [rz_o - ROAD_HALF_W - 0.45, rz_o + ROAD_HALF_W + 0.45]:
				_add_box(self, Vector3(ext_len_x, 0.32, 1.0), Vector3(ext_cx, 0.16, cz_o), _mat_concrete_prop)

	# --- Vertical structural H-beam columns along the inside of the SOUTH wall only: the NORTH wall
	#     face is filled edge-to-edge by the giant 2x2 CCTV Jumbotron (田), so no pillar may stand in
	#     front of it. The column nearest the woodchip shredder (x = PILE_CENTER.x) is skipped so the
	#     south-wall shredder housing / chute stays 100% clear.
	var col_x: float = W_X0
	while col_x <= W_X1:
		if absf(col_x - PILE_CENTER.x) < 8.0:
			col_x += 18.0
			continue
		var cz: float = W_Z1 - 0.55
		_add_box(self, Vector3(0.9, W_H, 0.9), Vector3(col_x, W_H * 0.5, cz), _beam_mat)
		_add_box(self, Vector3(1.4, 0.35, 1.4), Vector3(col_x, 0.175, cz), _beam_mat)
		# 4) contact AO blob grounding every pillar base on the concrete slab
		_add_blob(Vector2(2.8, 2.8), Vector3(col_x, 0.022, cz), 0.6)
		col_x += 18.0

	# --- Roof ceiling + overhead steel trusses + glowing high-bay LED fixtures
	#     `no_cctv_top` rig: the CH1 orthographic camera now hovers ABOVE the roof (y = 62) to fit the
	#     whole layout (3 roads + 3 staggered conveyors + 44 m pile). Roof/trusses/LEDs stay visible to
	#     the player camera (layer 1) and CH4 (layer 4) but are hidden from the overhead CH1 feed.
	var ceil_rig := _node(self, "CeilingRig")
	ceil_rig.set_meta("no_cctv_top", true)
	_add_box(ceil_rig, Vector3(len_x, 0.4, len_z), Vector3(mid_x, W_H + 0.2, mid_z), _roof_mat)
	var fix_x: Array = [-78.0, -52.0, -26.0, 0.0, 26.0, 52.0, 78.0]
	var tz: float = -66.0
	while tz <= W_Z1 - 6.0:
		_add_box(ceil_rig, Vector3(len_x, 1.5, 1.1), Vector3(mid_x, W_H - 1.1, tz), _beam_mat)
		_add_box(ceil_rig, Vector3(len_x, 0.22, 0.22), Vector3(mid_x, W_H - 2.6, tz), _beam_mat)
		for fx in fix_x:
			_add_box(ceil_rig, Vector3(6.8, 0.3, 1.8), Vector3(fx, W_H - 1.8, tz), _led_mat)
			# suspension rods
			_add_box(ceil_rig, Vector3(0.08, 0.8, 0.08), Vector3(fx - 2.6, W_H - 1.25, tz), _beam_mat)
			_add_box(ceil_rig, Vector3(0.08, 0.8, 0.08), Vector3(fx + 2.6, W_H - 1.25, tz), _beam_mat)
		tz += 24.0
	# NOTE: NO retaining wall (옹벽) — the full wide pile is shifted south and never touches a road.
	# --- 1차 실사 마감: floor stains/AO, yellow safety paint, wall weathering strips, column bumpers
	_build_env_dressing()


# ---------------------------------------------------------------------------
#  TERRAIN — 27 m WIDE low woodchip pile (fullpile27_v1): ellipse centred at (-6, +53.7),
#  X semi-axis 72 m (skirt -77.5 .. +65.5), Z semi-axis 46 m (skirt +8.0 .. +99.4), peak ~27 m.
#  Grid 149 x 177 = 1 m cells (X -80..+68, Z -64..+112).
# ---------------------------------------------------------------------------
func _pile_profile(dx: float, dz: float) -> float:
	# Normalised elliptical distance from PILE_CENTER: 0 at the peak, 1 at the skirt edge.
	var ux: float = dx / PILE_RADIUS_X
	var uz: float = dz / PILE_RADIUS
	return sqrt(ux * ux + uz * uz)


func _init_mountain_heights() -> void:
	# WIDE low pile: same chip volume as the old 44 m cone, spread far wider left/right and lowered
	# to ~27 m. h = PILE_HEIGHT * (1 - u)^1.32 with u = elliptical distance, plus a ridge noise
	# scaled by PILE_NOISE so the grid peak stays in 26.5 .. 28.0 m. North skirt starts at z ~ +8.0,
	# keeping a 24.5 m flat concrete apron south of ROAD 3 (south edge z = -15.5); the south skirt ends
	# at z ~ +99.4 (8.6 m inside the south wall, clear of the shredder trestle at z = 102).
	heights.resize(STRIDE * ROWS)
	for gz in range(ROWS):
		var z: float = GRID_Z0 + float(gz)
		for gx in range(STRIDE):
			var x: float = GRID_X0 + float(gx)
			var u: float = _pile_profile(x - PILE_CENTER.x, z - PILE_CENTER.y)
			var core: float = maxf(0.0, 1.0 - u)
			# SMOOTH FLOOR SKIRT: a wide C1 "toe" window (core 0 .. 0.30 ≈ 13 m of run-out) eases the
			# slope to zero at the rim, then the slab offset is subtracted -> the pile feathers smoothly
			# onto the concrete (max rim step 0.06 m instead of the old 0.26 m sawtooth triangles).
			var wc: float = clampf(core / 0.30, 0.0, 1.0)
			var toe: float = wc * wc * (3.0 - 2.0 * wc)
			var h: float = pow(core, PILE_EXP) * PILE_HEIGHT * toe
			if h > 0.05:
				h += (sin(x * 0.2 + z * 0.12) * 0.95 + cos(z * 0.24 - x * 0.15) * 0.82) * minf(1.0, core * 1.8) * PILE_NOISE * toe
			heights[gz * STRIDE + gx] = maxf(-0.02, h - 0.02) if core > 0.0 else -0.02


func _setup_terrain() -> void:
	_woodchip_albedo = load("res://textures/woodchip_albedo.png")
	_woodchip_normal = load("res://textures/woodchip_normal.png")
	_woodchip_rough = load("res://textures/woodchip_roughness.png")
	_woodchip_ao = load("res://textures/woodchip_ao.png")
	# 0.30 -> one 2K scan tile spans ~3.3 m: individual photo-scanned chips read ~3-5 cm
	# (chunky woodchips up close and across the 44 m pile, never fine powder).
	_terrain_mat = _woodchip_mat(0.30, true, 2.6)
	_terrain_mi = MeshInstance3D.new()
	_terrain_mi.name = "WoodchipPile"
	_terrain_mi.material_override = _terrain_mat
	add_child(_terrain_mi)
	_terrain_verts.resize(STRIDE * ROWS)
	_terrain_normals.resize(STRIDE * ROWS)
	for gz in range(ROWS):
		var wz: float = GRID_Z0 + float(gz)
		for gx in range(STRIDE):
			var i: int = gz * STRIDE + gx
			_terrain_verts[i] = Vector3(GRID_X0 + float(gx), heights[i], wz)
			_terrain_normals[i] = Vector3.UP
	_terrain_indices.resize(M_SEG_X * M_SEG_Z * 6)
	var k: int = 0
	for gz in range(M_SEG_Z):
		for gx in range(M_SEG_X):
			var i00: int = gz * STRIDE + gx
			var i10: int = i00 + 1
			var i01: int = i00 + STRIDE
			var i11: int = i01 + 1
			_terrain_indices[k] = i00
			_terrain_indices[k + 1] = i10
			_terrain_indices[k + 2] = i01
			_terrain_indices[k + 3] = i10
			_terrain_indices[k + 4] = i11
			_terrain_indices[k + 5] = i01
			k += 6
	_terrain_mesh = ArrayMesh.new()
	_sync_terrain_region(0, M_SEG_X, 0, M_SEG_Z)


func _sync_terrain_region(gx0: int, gx1: int, gz0: int, gz1: int) -> void:
	gx0 = clampi(gx0, 0, M_SEG_X)
	gx1 = clampi(gx1, 0, M_SEG_X)
	gz0 = clampi(gz0, 0, M_SEG_Z)
	gz1 = clampi(gz1, 0, M_SEG_Z)
	for gz in range(gz0, gz1 + 1):
		var base: int = gz * STRIDE
		var wz: float = GRID_Z0 + float(gz)
		for gx in range(gx0, gx1 + 1):
			var i: int = base + gx
			_terrain_verts[i] = Vector3(GRID_X0 + float(gx), heights[i], wz)
	var n0x: int = maxi(0, gx0 - 1)
	var n1x: int = mini(M_SEG_X, gx1 + 1)
	var n0z: int = maxi(0, gz0 - 1)
	var n1z: int = mini(M_SEG_Z, gz1 + 1)
	for gz in range(n0z, n1z + 1):
		var base2: int = gz * STRIDE
		for gx in range(n0x, n1x + 1):
			var i2: int = base2 + gx
			var hx_div: float = 2.0
			if gx == 0 or gx == M_SEG_X:
				hx_div = 1.0
			var hz_div: float = 2.0
			if gz == 0 or gz == M_SEG_Z:
				hz_div = 1.0
			var hl: float = heights[base2 + maxi(gx - 1, 0)]
			var hr: float = heights[base2 + mini(gx + 1, M_SEG_X)]
			var hu: float = heights[maxi(gz - 1, 0) * STRIDE + gx]
			var hd: float = heights[mini(gz + 1, M_SEG_Z) * STRIDE + gx]
			var dhdx: float = (hr - hl) / hx_div
			var dhdz: float = (hd - hu) / hz_div
			_terrain_normals[i2] = Vector3(-dhdx, 1.0, -dhdz).normalized()
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _terrain_verts
	arrays[Mesh.ARRAY_NORMAL] = _terrain_normals
	arrays[Mesh.ARRAY_INDEX] = _terrain_indices
	_terrain_mesh.clear_surfaces()
	_terrain_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_terrain_mi.mesh = _terrain_mesh


func _get_height_at(x: float, z: float) -> float:
	if x < GRID_X0 or x > GRID_X1 or z < GRID_Z0 or z > GRID_Z1:
		return 0.0
	var fx: float = clampf((x - GRID_X0) / (GRID_X1 - GRID_X0) * float(M_SEG_X), 0.0, float(M_SEG_X) - 0.000001)
	var fz: float = clampf((z - GRID_Z0) / (GRID_Z1 - GRID_Z0) * float(M_SEG_Z), 0.0, float(M_SEG_Z) - 0.000001)
	var x0: int = int(fx)
	var z0: int = int(fz)
	var x1: int = mini(M_SEG_X, x0 + 1)
	var z1: int = mini(M_SEG_Z, z0 + 1)
	var tx: float = fx - x0
	var tz: float = fz - z0
	var h00: float = maxf(0.0, heights[z0 * STRIDE + x0])
	var h10: float = maxf(0.0, heights[z0 * STRIDE + x1])
	var h01: float = maxf(0.0, heights[z1 * STRIDE + x0])
	var h11: float = maxf(0.0, heights[z1 * STRIDE + x1])
	return (h00 * (1.0 - tx) + h10 * tx) * (1.0 - tz) + (h01 * (1.0 - tx) + h11 * tx) * tz


# ---------------------------------------------------------------------------
#  PROPS: timber log stack, wall-mounted shredder chute, workbench, cones
# ---------------------------------------------------------------------------
func _build_shredder() -> void:
	# Industrial woodchip shredder mounted through the SOUTH wall at x = -6 (PILE_CENTER.x), LOWERED to
	# the new 27 m pile: housing centre y = SHRED_Y (30.35), discharge chute centreline y = SHRED_CHUTE_Y
	# (28.65) at z = 77.6 tilted -0.055 rad so its hood mouth sits right on the ~27 m peak at (-6, 53.7).
	# Every solid part is registered as a height-aware player collider (XZ + real Y extents) so the
	# player standing on the pile can never walk through the chute, hood, housing or hanger posts.
	var ch_x: float = PILE_CENTER.x
	var ch_wall_z: float = W_Z1 - 0.4
	var ch_body_mat: Material = _mat_painted_blue
	var ch_duct_mat: Material = _mat_steel_bare
	var ch_seal_mat: Material = _mat_painted_dark
	var sy: float = SHRED_HOUSING_Y
	var cy: float = SHRED_CHUTE_Y
	var cz: float = SHRED_CHUTE_CZ
	var clen: float = SHRED_CHUTE_LEN
	var ctilt: float = SHRED_CHUTE_TILT
	# --- wall bracket frame + seal plate + yellow top/bottom rails
	_add_box(self, Vector3(15.6, 10.2, 1.1), Vector3(ch_x, sy, ch_wall_z), _beam_mat)
	_add_box(self, Vector3(11.6, 6.8, 1.25), Vector3(ch_x, sy, ch_wall_z), ch_seal_mat)
	_add_box(self, Vector3(16.2, 0.9, 1.4), Vector3(ch_x, sy + 4.9, ch_wall_z - 0.15), _shutter_mat)
	_add_box(self, Vector3(16.2, 0.9, 1.4), Vector3(ch_x, sy - 4.9, ch_wall_z - 0.15), _shutter_mat)
	# --- blue shredder housing + top duct box + front inspection box + hazard chevron plates
	_add_box(self, Vector3(10.8, 5.8, 6.4), Vector3(ch_x, sy, ch_wall_z - 3.2), ch_body_mat)
	_add_box(self, Vector3(7.6, 0.6, 5.2), Vector3(ch_x, sy + 3.1, ch_wall_z - 3.0), ch_duct_mat)
	_add_box(self, Vector3(3.6, 2.2, 1.0), Vector3(ch_x, sy + 0.5, ch_wall_z - 6.5), ch_seal_mat)
	for hx in [-3.4, -1.1, 1.1, 3.4]:
		_add_box(self, Vector3(1.5, 0.7, 0.16), Vector3(ch_x + hx, sy - 2.6, ch_wall_z - 6.5), _shutter_mat)
	# --- continuous discharge chute from the housing mouth to the peak (south wall -> z = 53.6)
	_add_box(self, Vector3(4.2, 3.0, clen), Vector3(ch_x, cy, cz), ch_duct_mat, Vector3(ctilt, 0.0, 0.0))
	for ox in [-2.4, 2.4]:
		_add_box(self, Vector3(0.38, 3.4, 0.7), Vector3(ch_x + ox, cy + 0.3, PILE_CENTER.y + 2.0), _shutter_mat)
	# hanger posts from the chute top up to the wall-bracket top rail level (both sides)
	for hz in [74.0, 92.0]:
		var hcy: float = cy - sin(ctilt) * (hz - cz)
		var post_bot: float = hcy + 1.6
		var post_top: float = sy + 5.65
		var post_h: float = maxf(1.0, post_top - post_bot)
		for ox2 in [-2.4, 2.4]:
			_add_box(self, Vector3(0.34, post_h, 0.34), Vector3(ch_x + ox2, post_bot + post_h * 0.5, hz), _beam_mat)
	# --- discharge hood at the chute mouth, resting right on the pile peak
	_add_box(self, Vector3(4.6, 1.8, 3.2), Vector3(ch_x, cy - 2.2, PILE_CENTER.y + 2.0), _shutter_mat, Vector3(-0.42, 0.0, 0.0))
	# --- floor trestle under the chute near the south wall (on concrete at z = 102, clear of the skirt)
	var trestle: Material = _mat_steel_bare
	var wall_side_y: float = cy - sin(ctilt) * (102.0 - cz)
	var trestle_h: float = wall_side_y - 1.7
	_add_box(self, Vector3(0.4, trestle_h, 0.4), Vector3(ch_x - 2.2, trestle_h * 0.5, 102.0), trestle)
	_add_box(self, Vector3(0.4, trestle_h, 0.4), Vector3(ch_x + 2.2, trestle_h * 0.5, 102.0), trestle)
	_add_box(self, Vector3(5.2, 0.4, 0.4), Vector3(ch_x, trestle_h, 102.0), trestle)
	# --- height-aware player colliders (real XZ + Y extents of the real meshes above)
	_static_col_yboxes.clear()
	# 1) housing block (blue housing 10.8 x 5.8 x 6.4 + inspection box + seal): x +-5.9, z 100.9 .. 107.7
	_static_col_yboxes.append([ch_x - 5.9, 100.9, ch_x + 5.9, 107.7, sy - 3.1, sy + 3.4])
	# 2) discharge chute + side cheeks, split along Z so the Y band follows the tilted chute exactly
	var nseg: int = 8
	var z_a: float = cz - clen * 0.5 - 0.35
	var z_b: float = ch_wall_z - 6.0
	for si in range(nseg):
		var z0: float = lerpf(z_a, z_b, float(si) / float(nseg))
		var z1: float = lerpf(z_a, z_b, float(si + 1) / float(nseg))
		var zm: float = (z0 + z1) * 0.5
		var ym: float = cy - sin(ctilt) * (zm - cz)
		_static_col_yboxes.append([ch_x - 2.62, z0, ch_x + 2.62, z1, ym - 1.72, ym + 1.72])
	# 3) discharge hood over the peak: x +-2.55, z 54.0 .. 57.4, y band around its tilted body
	_static_col_yboxes.append([ch_x - 2.55, PILE_CENTER.y + 0.25, ch_x + 2.55, PILE_CENTER.y + 3.85, cy - 3.75, cy - 0.9])
	# 4) hanger posts (thin, only where the player could stand high on the pile)
	for hz2 in [74.0, 92.0]:
		var pcy: float = cy - sin(ctilt) * (hz2 - cz)
		_static_col_yboxes.append([ch_x - 2.62, hz2 - 0.22, ch_x + 2.62, hz2 + 0.22, pcy + 1.5, sy + 5.7])


func _build_props() -> void:
	# --- Raw timber log stack against the west side (real wood grain PBR instead of flat colour)
	var bark: Material = _pbr_tex(TEX_WOOD_A, TEX_WOOD_N, TEX_WOOD_R, Vector3(1.1, 1.1, 1.1), true, Color(0.36, 0.27, 0.20), 0.0, 2.0)
	var cut_end: Material = _pbr_tex(TEX_WOOD_A, TEX_WOOD_N, TEX_WOOD_R, Vector3(1.4, 1.4, 1.4), true, Color(1.05, 0.9, 0.68), 0.0, 1.0)
	for row in range(3):
		var count: int = 4 - row
		for k in range(count):
			var lz: float = -70.5 + (float(k) - float(count - 1) * 0.5) * 1.62
			var ly: float = 0.78 + row * 1.28
			_add_cyl(self, 0.75, 0.82, 11.5, 16, Vector3(-76.0, ly, lz), bark, Vector3(0.0, 0.0, PI * 0.5))
			_add_cyl(self, 0.76, 0.76, 0.10, 16, Vector3(-76.0 - 5.75, ly, lz), cut_end, Vector3(0.0, 0.0, PI * 0.5))
			_add_cyl(self, 0.75, 0.75, 0.10, 16, Vector3(-76.0 + 5.75, ly, lz), cut_end, Vector3(0.0, 0.0, PI * 0.5))
	# log stack steel chocks (moved to the clear north-west spot, out of Road #2's corridor)
	var chock: Material = _mat_steel_bare
	for cz in [-73.9, -67.1]:
		_add_box(self, Vector3(11.8, 0.35, 0.5), Vector3(-76.0, 0.175, cz), chock)

	# --- Wall-mounted industrial woodchip shredder lowered to the 27 m pile (was 46.5 m on the 44 m pile)
	_build_shredder()

	# --- Jersey barriers along the south wall (clear concrete south of the full round pile skirt z=96.3)
	var barrier: Material = _mat_concrete_prop
	for bx in [-86.0, -72.0, -58.0, -44.0, 20.0, 34.0, 48.0, 62.0, 76.0, 90.0]:
		_add_box(self, Vector3(4.2, 0.95, 0.65), Vector3(bx, 0.475, W_Z1 - 2.6), barrier)

	# --- Orange construction safety cones with white reflective collars
	var cone_mat: Material = _painted(Color(0.92, 0.30, 0.08), 0.05, 0.40, 1.1, true)   # clean traffic orange
	var collar_mat := _std(Color(0.92, 0.94, 0.96), 0.0, 0.38)
	var dark_steel: Material = _mat_painted_dark
	# 6 safety cones ring the cyclone + hose reel footprint (relative to CYCLONE_POS; all on flat
	# concrete, clear of hopper 3, the reel pads, the carrier street z 5.6 / drop column x 12.8 / the pile):
	#   (11.6, 0.2) (25.0, -1.7) (11.6, 4.4) (25.0, 5.4) (26.0, 4.0) (24.0, 1.6)
	var cone_pos: Array = [Vector2(CYCLONE_POS.x - 8.4, CYCLONE_POS.z - 1.6), Vector2(CYCLONE_POS.x + 5.0, CYCLONE_POS.z - 3.5), Vector2(CYCLONE_POS.x - 8.4, CYCLONE_POS.z + 2.6), Vector2(CYCLONE_POS.x + 5.0, CYCLONE_POS.z + 3.6), Vector2(CYCLONE_POS.x + 6.0, CYCLONE_POS.z + 2.2), Vector2(CYCLONE_POS.x + 4.0, CYCLONE_POS.z - 0.2)]
	for cp in cone_pos:
		var cn := _node(self, "Cone", Vector3(cp.x, 0.0, cp.y))
		_add_box(cn, Vector3(0.52, 0.08, 0.52), Vector3(0.0, 0.04, 0.0), dark_steel)
		_add_cyl(cn, 0.05, 0.2, 0.72, 14, Vector3(0.0, 0.42, 0.0), cone_mat)
		_add_cyl(cn, 0.115, 0.15, 0.14, 14, Vector3(0.0, 0.48, 0.0), collar_mat)

# ---------------------------------------------------------------------------
#  INCLINED CONVEYOR BELT + SUPPORTS + U-SHAPED INTAKE HOPPER
# ---------------------------------------------------------------------------

func _add_conveyor_machine(idx: int, lane_x: float, intake: Vector3, exit: Vector3, _compact: bool) -> Dictionary:
	# Complete self-contained inclined trough conveyor machine: trough rubber belt, steel truss lattice,
	# rotating idler rollers, head/tail pulley drums, motor, A-frame legs and its own woodchip ridge pool.
	var vec: Vector3 = exit - intake
	var blen: float = vec.length()
	var cn := Node3D.new()
	cn.name = "Conveyor" if idx == 0 else ("ConveyorMachine%d" % (idx + 1))
	cn.position = (intake + exit) * 0.5
	add_child(cn)
	cn.look_at(exit, Vector3.UP)
	# NOTE: after look_at(), local -Z points at EXIT (u=1), +Z is the INTAKE (u=0).
	# Local X runs across the belt (world Z) and local Y is the belt-normal, tilted with the incline.

	# --- Real CC0 PBR materials (ambientCG Metal038 steel / PaintedMetal014 / PaintedMetal009 / Concrete031)
	var frame_steel: Material = _mat_steel_bare
	var roller: Material = _mat_steel_light
	var safety_yellow: Material = _mat_painted_yellow
	var motor: Material = _mat_painted_blue
	var leg_mat: Material = _mat_steel_bare
	var pad_mat: Material = _mat_concrete_prop
	var rubber: Material = _std(Color(0.032, 0.033, 0.036), 0.0, 0.9)
	if idx == 0:
		_roller_mat = _mat_steel_light
		_motor_mat = _mat_painted_blue
	var belt_y: float = 0.175
	var belt_w: float = 1.02
	var wing_w: float = 0.46
	var wing_ang: float = 0.56
	var wcos: float = cos(wing_ang)
	var wsin: float = sin(wing_ang)

	# --- Rubber belt surface: flat centre strip + two inclined V-trough wing strips (no flat carpet slab!)
	var surf_mat := StandardMaterial3D.new()
	surf_mat.albedo_texture = load("res://textures/belt_albedo.png")
	surf_mat.normal_enabled = true
	surf_mat.normal_texture = load("res://textures/belt_normal.png")
	surf_mat.normal_scale = 1.0
	surf_mat.roughness = 0.86
	surf_mat.metallic = 0.05
	# belt texture repeat scales with the real belt length so every staggered lane shows the same
	# chevron pitch (~2.6 m per tile) whether the run is 56 m, 74 m or 92 m.
	var belt_tiles: float = maxf(6.0, blen / 2.62)
	surf_mat.uv1_scale = Vector3(1.0, belt_tiles, 1.0)
	surf_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_add_plane(cn, belt_w, blen - 0.15, Vector3(0.0, belt_y, 0.0), surf_mat)
	var wing_mat := surf_mat.duplicate() as StandardMaterial3D
	wing_mat.uv1_scale = Vector3(0.46, belt_tiles, 1.0)
	var wing_cx: float = belt_w * 0.5 + (wing_w * wcos) * 0.5
	var wing_cy: float = belt_y + (wing_w * wsin) * 0.5
	# NOTE: the V-trough wing surfaces are PlaneMesh strips (NOT BoxMesh): BoxMesh's atlas UVs run the
	# opposite way along Z, which made the wing rubber scroll BACKWARDS (downhill) while the centre ran
	# uphill. With PlaneMesh both the chevrons and the UV scroll now travel intake (u=0) -> exit (u=1).
	_add_plane(cn, wing_w, blen - 0.12, Vector3(wing_cx, wing_cy + 0.01, 0.0), wing_mat, Vector3(0.0, 0.0, wing_ang))
	_add_plane(cn, wing_w, blen - 0.12, Vector3(-wing_cx, wing_cy + 0.01, 0.0), wing_mat, Vector3(0.0, 0.0, -wing_ang))
	_add_box(cn, Vector3(wing_w * 0.96, 0.03, blen - 0.12), Vector3(wing_cx - wsin * 0.03, wing_cy - wcos * 0.03, 0.0), rubber, Vector3(0.0, 0.0, wing_ang))
	_add_box(cn, Vector3(wing_w * 0.96, 0.03, blen - 0.12), Vector3(-wing_cx + wsin * 0.03, wing_cy - wcos * 0.03, 0.0), rubber, Vector3(0.0, 0.0, -wing_ang))
	# raised rubber edge lips capping the outer trough edges (left & right inclined side lips, full length)
	var lip_x: float = belt_w * 0.5 + wing_w * wcos
	var lip_y: float = belt_y + wing_w * wsin
	_add_box(cn, Vector3(0.075, 0.13, blen), Vector3(lip_x + 0.02, lip_y + 0.045, 0.0), rubber, Vector3(0.0, 0.0, wing_ang))
	_add_box(cn, Vector3(0.075, 0.13, blen), Vector3(-lip_x - 0.02, lip_y + 0.045, 0.0), rubber, Vector3(0.0, 0.0, -wing_ang))
	# rubber side skirt guards around the intake mouth
	var skirt_len: float = minf(5.0, blen * 0.46)
	var skirt_z: float = blen * 0.5 - skirt_len * 0.56
	for sx in [-1.0, 1.0]:
		_add_box(cn, Vector3(0.055, 0.60, skirt_len), Vector3(sx * 0.985, 0.36, skirt_z), rubber)
		_add_box(cn, Vector3(0.11, 0.09, skirt_len + 0.06), Vector3(sx * 0.985, 0.68, skirt_z), frame_steel)
	_add_box(cn, Vector3(1.9, 0.34, 0.05), Vector3(0.0, 0.66, blen * 0.5 - 0.62), rubber)

	# --- Steel trough side channels under the wing edges (painted safety yellow PBR)
	_add_box(cn, Vector3(0.09, 0.24, blen), Vector3(0.955, 0.20, 0.0), safety_yellow)
	_add_box(cn, Vector3(0.09, 0.24, blen), Vector3(-0.955, 0.20, 0.0), safety_yellow)

	# --- Industrial steel truss lattice side frames (chords + verticals + diagonal cross-bracing struts)
	for sx in [-1.0, 1.0]:
		_add_box(cn, Vector3(0.09, 0.09, blen), Vector3(sx * 1.03, -0.18, 0.0), frame_steel)
		_add_box(cn, Vector3(0.08, 0.08, blen), Vector3(sx * 1.03, 0.78, 0.0), frame_steel)
	var bay_step: float = 2.0
	var n_bay: int = int(floor(blen / bay_step))
	var bay_z0: float = -float(n_bay) * bay_step * 0.5
	for bi in range(n_bay + 1):
		var vz: float = bay_z0 + float(bi) * bay_step
		for sx in [-1.0, 1.0]:
			_add_box(cn, Vector3(0.07, 0.98, 0.07), Vector3(sx * 1.03, 0.30, vz), frame_steel)
		_add_box(cn, Vector3(2.15, 0.08, 0.08), Vector3(0.0, -0.18, vz), frame_steel)
		if bi < n_bay:
			var d_len: float = sqrt(bay_step * bay_step + 0.92 * 0.92)
			var d_ang: float = atan2(0.92, bay_step) * (1.0 if bi % 2 == 0 else -1.0)
			for sx in [-1.0, 1.0]:
				_add_box(cn, Vector3(0.06, 0.06, d_len), Vector3(sx * 1.03, 0.30, vz + bay_step * 0.5), frame_steel, Vector3(d_ang, 0.0, 0.0))

	# --- Visible rotating trough idler rollers (flat centre roller + 2 inclined wing rollers per station)
	var rollers: Array = []
	var roll_station: float = 1.85 if not _compact else 1.55
	var n_roll: int = maxi(2, int(floor((blen - 1.2) / roll_station)))
	var roll_z0: float = -float(n_roll - 1) * roll_station * 0.5
	for ri in range(n_roll):
		var rz: float = roll_z0 + float(ri) * roll_station
		var piv_c := Node3D.new()
		piv_c.rotation = Vector3(0.0, 0.0, PI * 0.5)
		piv_c.position = Vector3(0.0, 0.06, rz)
		cn.add_child(piv_c)
		var rc: MeshInstance3D = _add_cyl(piv_c, 0.105, 0.105, 0.98, 14, Vector3.ZERO, roller)
		rollers.append({"node": rc, "radius": 0.105})
		for sx in [-1.0, 1.0]:
			var piv_w := Node3D.new()
			piv_w.rotation = Vector3(0.0, 0.0, (wing_ang - PI * 0.5) if sx > 0.0 else (PI * 0.5 - wing_ang))
			piv_w.position = Vector3(sx * 0.744, 0.235, rz)
			cn.add_child(piv_w)
			var rw: MeshInstance3D = _add_cyl(piv_w, 0.085, 0.085, 0.36, 12, Vector3.ZERO, roller)
			rollers.append({"node": rw, "radius": 0.085})

	# --- Head & tail pulley drums (spinning) with shafts and bearing blocks
	for ez in [-blen * 0.5, blen * 0.5]:
		var pv := Node3D.new()
		pv.rotation = Vector3(0.0, 0.0, PI * 0.5)
		pv.position = Vector3(0.0, -0.02, ez)
		cn.add_child(pv)
		var drum: MeshInstance3D = _add_cyl(pv, 0.28, 0.28, 1.92, 20, Vector3.ZERO, roller)
		rollers.append({"node": drum, "radius": 0.28})
		_add_cyl(cn, 0.06, 0.06, 2.36, 10, Vector3(0.0, -0.02, ez), frame_steel, Vector3(0.0, 0.0, PI * 0.5))
		for sx in [-1.0, 1.0]:
			_add_box(cn, Vector3(0.16, 0.34, 0.42), Vector3(sx * 1.08, -0.02, ez), frame_steel)
	_add_box(cn, Vector3(0.62, 0.58, 0.88), Vector3(1.48, 0.05, -blen * 0.5 + 0.35), motor)
	_add_box(cn, Vector3(1.70, 0.90, 1.10), Vector3(0.0, -0.50, -blen * 0.5 - 0.32), frame_steel, Vector3(0.42, 0.0, 0.0))

	# Heavy-duty A-frame support legs with concrete footings & cross braces (own root so a locked
	# auxiliary machine hides its legs together with the truss/belt/hoppers)
	var legs_root := Node3D.new()
	legs_root.name = "ConveyorLegs%d" % (idx + 1)
	add_child(legs_root)
	var bdir := Vector3(exit.x - intake.x, 0.0, exit.z - intake.z).normalized()
	var bperp := Vector3(-bdir.z, 0.0, bdir.x)
	# Keep every A-frame support leg OUT of the 3 horizontal truck roads (road band + 0.9 m margin) so
	# the short staggered belts cross over the one-way drive-through lanes cleanly — zero pillars
	# standing in any driving lane. Scan along the run every 0.5 m and place a leg whenever the spot is
	# outside every road band and at least 3.0 m from the previous leg (each gap between roads gets its
	# own support pair, the pile-side apron gets legs every 3 m).
	var chosen_us: Array = []
	var leg_min_gap: float = 3.0
	var d_leg: float = 2.0
	var last_d: float = -1.0
	while d_leg <= blen - 1.5:
		var cu: float = d_leg / blen
		var zc_leg: float = lerpf(intake.z, exit.z, cu)
		var safe_leg: bool = true
		for rz_l in LANE_ROAD_Z:
			if absf(zc_leg - float(rz_l)) < ROAD_HALF_W + 0.9:
				safe_leg = false
				break
		if safe_leg and (last_d < 0.0 or d_leg - last_d >= leg_min_gap - 0.001):
			chosen_us.append(cu)
			last_d = d_leg
		d_leg += 0.5
	for u_v in chosen_us:
		var u: float = float(u_v)
		var p: Vector3 = intake.lerp(exit, u)
		# leg frame straddles the belt PERPENDICULAR to the conveyor run
		var lf := Node3D.new()
		lf.name = "LegFrame"
		lf.position = Vector3(p.x, 0.0, p.z)
		lf.rotation.y = atan2(bperp.x, bperp.z)
		legs_root.add_child(lf)
		for zo in [-0.86, 0.86]:
			_add_box(lf, Vector3(0.24, p.y, 0.24), Vector3(0.0, p.y * 0.5, zo), leg_mat)
			_add_box(lf, Vector3(0.58, 0.24, 0.58), Vector3(0.0, 0.12, zo), pad_mat)
		_add_box(lf, Vector3(0.18, 0.18, 1.72), Vector3(0.0, p.y * 0.48, 0.0), leg_mat)
		var diag_len: float = sqrt(1.72 * 1.72 + pow(p.y * 0.46, 2.0))
		_add_box(lf, Vector3(0.11, diag_len, 0.11), Vector3(0.0, p.y * 0.72, 0.0), safety_yellow, Vector3(atan2(1.72, p.y * 0.46), 0.0, 0.0))
	# discharge hood below the head drum: replaced by the dedicated 90° head transfer chute / short
	# lengthwise feeder belt built in _build_head_transfer_chute() (Option 1: discharge turns +90°
	# and travels +X along the truck road axis, rear -> front over the dump bed).

	# --- Sculpted 3D woodchip pile segments riding inside the trough (up to MAX_BELT_SEGS disjoint spans)
	var belt_chip_mat := _woodchip_mat(0.50, false, 1.85)
	var lump_mat_a := _woodchip_mat(0.60, false, 1.8)
	var lump_mat_b := _woodchip_mat(0.60, false, 1.8)
	lump_mat_b.albedo_color = Color(0.52, 0.49, 0.46)
	var lump_meshes: Array = [_box_mesh(Vector3(0.17, 0.10, 0.22)), _box_mesh(Vector3(0.13, 0.08, 0.17)), _box_mesh(Vector3(0.20, 0.11, 0.15))]
	var segs: Array = []
	var ridges: Array = []
	var lumps_out: Array = []
	var keys: Array = []
	for i in range(MAX_BELT_SEGS):
		var wrap := Node3D.new()
		wrap.name = "BeltSeg%d" % i
		wrap.visible = false
		wrap.position = Vector3(0.0, 0.186, 0.0)
		cn.add_child(wrap)
		var ridge := MeshInstance3D.new()
		ridge.name = "Ridge"
		ridge.material_override = belt_chip_mat
		ridge.mesh = _build_ridge_mesh(2.0, MOUND_W, MOUND_H)
		wrap.add_child(ridge)
		var lumps: Array = []
		for li in range(6):
			var lm := MeshInstance3D.new()
			lm.name = "Lump%d" % li
			lm.mesh = lump_meshes[li % lump_meshes.size()]
			lm.material_override = lump_mat_a if li % 2 == 0 else lump_mat_b
			lm.rotation = Vector3(randf() * 0.9 - 0.45, randf() * TAU, randf() * 0.9 - 0.45)
			wrap.add_child(lm)
			lumps.append({"node": lm, "t": 0.14 + 0.72 * (float(li) + 0.5) / 6.0 + (randf() - 0.5) * 0.06, "ux": (randf() * 2.0 - 1.0) * 0.62})
		segs.append(wrap)
		ridges.append(ridge)
		lumps_out.append(lumps)
		keys.append("")
	return {
		"idx": idx, "lane_x": lane_x, "node": cn, "legs": legs_root, "intake": intake, "exit": exit, "length": blen,
		"surface_mat": surf_mat, "wing_mat": wing_mat, "rollers": rollers,
		"segs": segs, "ridges": ridges, "lumps": lumps_out, "keys": keys,
		"hopper": null, "blob": null, "hopper_pos": Vector3.ZERO, "flow_phase": 0.0, "active": idx == 0,
	}


func _build_conveyor() -> void:
	conv_machines.clear()
	# 21625 final layout: 3 SHORT staggered vertical conveyors centred in front of the woodchip pile
	# (same intake line z = -5.0): lane 1 (x=-28, left) runs 53 m up to ROAD 1 (z=-58, farthest north),
	# lane 2 (x=-6, centre) runs 35 m up to ROAD 2 (z=-40), lane 3 (x=+16, right) runs 17 m up to
	# ROAD 3 (z=-22, closest to the pile). All rise 10.5 m from the hopper line (y = 0.85).
	for li in range(CONVEYOR_LANES.size()):
		var lx: float = float(CONVEYOR_LANES[li]["x"])
		var ez: float = float(LANE_EXIT_Z[li])
		var m: Dictionary = _add_conveyor_machine(li, lx, Vector3(lx, CONV_INTAKE_Y, CONV_INTAKE_Z), Vector3(lx, CONV_EXIT_Y, ez), false)
		conv_machines.append(m)
		# 90° head transfer chute / short lengthwise feeder belt at the top exit (turns +X, rear -> front)
		m["head_chute"] = _build_head_transfer_chute(li, lx, ez)
	# Legacy alias into machine #1 (used by HUD / audio / fallbacks)
	conv_node = conv_machines[0]["node"]
	belt_len = float(conv_machines[0]["length"])


func _build_head_transfer_chute(li: int, lx: float, ez: float) -> Dictionary:
	# OPTION 1 — realistic industrial 90° head transfer chute + short lengthwise feeder belt at the
	# top exit of conveyor `li`. The main belt arrives moving -Z; the transfer hood wraps its head
	# pulley and turns the woodchip stream +90° so it rides the short trough feeder toward +X —
	# along the horizontal truck road axis, lengthwise over the dump bed (tailgate -> cab).
	# Belt UV scroll & rollers run the same forward direction as the main conveyor (intake -> snout).
	var dir: Vector3 = Vector3(cos(CHUTE_TILT), -sin(CHUTE_TILT), 0.0).normalized()
	var p_intake: Vector3 = Vector3(lx + CHUTE_START_DX, CHUTE_START_Y, ez)
	var L: float = CHUTE_LEN
	var mid: Vector3 = p_intake + dir * (L * 0.5)
	var p_end: Vector3 = p_intake + dir * L
	var ch := Node3D.new()
	ch.name = "HeadChute%d" % (li + 1)
	ch.position = mid
	add_child(ch)
	ch.look_at(p_end, Vector3.UP)
	# NOTE: after look_at(), local -Z points at the discharge snout (world +X, toward the truck cab),
	# +Z is the intake end; local X runs across the road (world Z) and local Y is the belt normal.
	var belt_w: float = 0.82
	var wing_w: float = 0.34
	var wing_ang: float = 0.54
	var wcos: float = cos(wing_ang)
	var wsin: float = sin(wing_ang)
	var belt_y: float = 0.11
	var steel: Material = _mat_steel_bare
	var roller_m: Material = _mat_steel_light
	var yellow: Material = _mat_painted_yellow
	var rubber: Material = _std(Color(0.032, 0.033, 0.036), 0.0, 0.9)
	var motor_m: Material = _mat_painted_blue
	# --- rubber belt surface: flat centre + 2 inclined V-trough wing strips (PlaneMesh, same UV sense
	#     as the main conveyor: growing uv1_offset.y moves texels toward local -Z = discharge snout)
	var surf_mat := StandardMaterial3D.new()
	surf_mat.albedo_texture = load("res://textures/belt_albedo.png")
	surf_mat.normal_enabled = true
	surf_mat.normal_texture = load("res://textures/belt_normal.png")
	surf_mat.normal_scale = 1.0
	surf_mat.roughness = 0.86
	surf_mat.metallic = 0.05
	var ftiles: float = maxf(1.0, L / 2.62)
	surf_mat.uv1_scale = Vector3(1.0, ftiles, 1.0)
	surf_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_add_plane(ch, belt_w, L - 0.08, Vector3(0.0, belt_y, 0.0), surf_mat)
	var wing_mat := surf_mat.duplicate() as StandardMaterial3D
	wing_mat.uv1_scale = Vector3(0.42, ftiles, 1.0)
	var wing_cx: float = belt_w * 0.5 + (wing_w * wcos) * 0.5
	var wing_cy: float = belt_y + (wing_w * wsin) * 0.5
	_add_plane(ch, wing_w, L - 0.08, Vector3(wing_cx, wing_cy + 0.008, 0.0), wing_mat, Vector3(0.0, 0.0, wing_ang))
	_add_plane(ch, wing_w, L - 0.08, Vector3(-wing_cx, wing_cy + 0.008, 0.0), wing_mat, Vector3(0.0, 0.0, -wing_ang))
	_add_box(ch, Vector3(wing_w * 0.95, 0.025, L - 0.08), Vector3(wing_cx - wsin * 0.022, wing_cy - wcos * 0.022, 0.0), rubber, Vector3(0.0, 0.0, wing_ang))
	_add_box(ch, Vector3(wing_w * 0.95, 0.025, L - 0.08), Vector3(-wing_cx + wsin * 0.022, wing_cy - wcos * 0.022, 0.0), rubber, Vector3(0.0, 0.0, -wing_ang))
	var lip_x: float = belt_w * 0.5 + wing_w * wcos
	var lip_y: float = belt_y + wing_w * wsin
	_add_box(ch, Vector3(0.06, 0.11, L), Vector3(lip_x + 0.015, lip_y + 0.035, 0.0), rubber, Vector3(0.0, 0.0, wing_ang))
	_add_box(ch, Vector3(0.06, 0.11, L), Vector3(-lip_x - 0.015, lip_y + 0.035, 0.0), rubber, Vector3(0.0, 0.0, -wing_ang))
	# --- safety-yellow trough side channels + steel frame rails and cross members
	_add_box(ch, Vector3(0.075, 0.2, L), Vector3(0.78, 0.06, 0.0), yellow)
	_add_box(ch, Vector3(0.075, 0.2, L), Vector3(-0.78, 0.06, 0.0), yellow)
	for sx in [-1.0, 1.0]:
		_add_box(ch, Vector3(0.07, 0.07, L), Vector3(sx * 0.80, -0.15, 0.0), steel)
	for cz in [-0.72, 0.0, 0.72]:
		_add_box(ch, Vector3(1.62, 0.065, 0.07), Vector3(0.0, -0.16, cz), steel)
	# --- tail + head drums and trough idler rollers (spin about their own axis; rotation.y += ...)
	var rollers: Array = []
	for ez2 in [L * 0.5 - 0.06, -L * 0.5 + 0.06]:
		var pv := Node3D.new()
		pv.rotation = Vector3(0.0, 0.0, PI * 0.5)
		pv.position = Vector3(0.0, -0.03, ez2)
		ch.add_child(pv)
		var drum: MeshInstance3D = _add_cyl(pv, 0.16, 0.16, 1.44, 16, Vector3.ZERO, roller_m)
		drum.set_meta("no_shadow", true)
		drum.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rollers.append({"node": drum, "radius": 0.16})
	for rz in [-0.55, 0.0, 0.55]:
		var piv := Node3D.new()
		piv.rotation = Vector3(0.0, 0.0, PI * 0.5)
		piv.position = Vector3(0.0, 0.03, rz)
		ch.add_child(piv)
		var rc: MeshInstance3D = _add_cyl(piv, 0.075, 0.075, 0.8, 12, Vector3.ZERO, roller_m)
		rc.set_meta("no_shadow", true)
		rc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rollers.append({"node": rc, "radius": 0.075})
	# --- drive motor at the intake side, discharge snout lip + rubber skirt at the head
	_add_box(ch, Vector3(0.34, 0.32, 0.52), Vector3(1.03, -0.04, 0.62), motor_m)
	_add_box(ch, Vector3(1.12, 0.05, 0.42), Vector3(0.0, -0.08, -L * 0.5 - 0.2), steel, Vector3(-0.35, 0.0, 0.0))
	for sx2 in [-1.0, 1.0]:
		_add_box(ch, Vector3(0.05, 0.26, 0.44), Vector3(sx2 * 0.62, 0.05, -L * 0.5 - 0.2), yellow)
	_add_box(ch, Vector3(1.14, 0.2, 0.035), Vector3(0.0, -0.2, -L * 0.5 - 0.4), rubber, Vector3(-0.5, 0.0, 0.0))
	# --- 90° transfer hood around the main head pulley: encloses the drum, its downstream wall catches
	#     the arriving chips and the sloped catch pan feeds them onto the feeder intake (all steel panels).
	#     In chute-local coords the main head drum sits at ~ (x 0, y 0.19, z +2.15).
	var hood_top: float = 0.92
	_add_box(ch, Vector3(1.26, 1.14, 0.06), Vector3(-0.24, 0.35, 3.16), yellow)      # far end wall
	_add_box(ch, Vector3(0.06, 1.14, 2.08), Vector3(-0.86, 0.35, 2.12), yellow)     # downstream wall (world -Z)
	_add_box(ch, Vector3(1.28, 0.06, 2.14), Vector3(-0.24, hood_top, 2.12), yellow) # top cover
	_add_box(ch, Vector3(1.32, 0.10, 0.12), Vector3(-0.24, hood_top + 0.05, 1.10), steel) # mouth brow
	_add_box(ch, Vector3(1.22, 0.06, 2.05), Vector3(-0.25, -0.19, 2.14), steel, Vector3(-0.07, 0.0, 0.0)) # catch pan
	# --- woodchip carpet riding the short feeder belt (visible while the lane belt is running)
	var chip_mat: Material = _woodchip_mat(0.55, false, 1.8)
	var ridge := MeshInstance3D.new()
	ridge.name = "FeederChips"
	ridge.mesh = _build_ridge_mesh(L - 0.25, 0.98, 0.30)
	ridge.material_override = chip_mat
	ridge.position = Vector3(0.0, belt_y + 0.014, 0.0)
	ridge.visible = false
	ch.add_child(ridge)
	return {"idx": li, "node": ch, "start": p_intake, "end": p_end, "dir": dir, "length": L,
		"surface_mat": surf_mat, "wing_mat": wing_mat, "rollers": rollers, "ridge": ridge, "end_pos": p_end}


func _build_ridge_mesh(length: float, width: float, height: float) -> ArrayMesh:
	# Sculpted woodchip ridge in metres: arched cross-section (cos^0.72) with rounded tapered ends.
	# Built at the actual span length so the CC0 WoodChips002 triplanar chips keep true world scale.
	var cols: int = 10
	var rows: int = 16
	var cols1: int = cols + 1
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	verts.resize((rows + 1) * cols1)
	norms.resize((rows + 1) * cols1)
	for r in range(rows + 1):
		var t: float = float(r) / float(rows)
		var z: float = (t - 0.5) * length
		var lprof: float = pow(maxf(0.0001, sin(t * PI)), 0.42)
		var ws: float = 0.80 + 0.20 * lprof
		var t2: float = clampf(t + 0.04, 0.0, 1.0)
		var t1: float = clampf(t - 0.04, 0.0, 1.0)
		var dl_dt: float = (pow(maxf(0.0001, sin(t2 * PI)), 0.42) - pow(maxf(0.0001, sin(t1 * PI)), 0.42)) / maxf(0.0001, (t2 - t1) * length)
		for c_i in range(cols1):
			var u: float = float(c_i) / float(cols) * 2.0 - 1.0
			var x: float = u * 0.5 * width * ws
			var cprof: float = pow(maxf(0.0, cos(u * PI * 0.5)), 0.72)
			var y: float = height * lprof * cprof + 0.004
			verts[r * cols1 + c_i] = Vector3(x, y, z)
			var u2: float = clampf(u + 0.06, -1.0, 1.0)
			var u1: float = clampf(u - 0.06, -1.0, 1.0)
			var dc_du: float = (pow(maxf(0.0, cos(u2 * PI * 0.5)), 0.72) - pow(maxf(0.0, cos(u1 * PI * 0.5)), 0.72)) / maxf(0.0001, (u2 - u1) * 0.5 * width * ws)
			var dy_dx: float = height * lprof * dc_du
			var dy_dz: float = height * cprof * dl_dt
			norms[r * cols1 + c_i] = Vector3(-dy_dx, 1.0, -dy_dz).normalized()
	var idx := PackedInt32Array()
	idx.resize(rows * cols * 6)
	var k: int = 0
	for r in range(rows):
		for c_i in range(cols):
			var a: int = r * cols1 + c_i
			var b: int = a + 1
			var c: int = a + cols1
			var d: int = c + 1
			idx[k] = a
			idx[k + 1] = b
			idx[k + 2] = c
			idx[k + 3] = b
			idx[k + 4] = d
			idx[k + 5] = c
			k += 6
	var arr: Array = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_INDEX] = idx
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return am


func _build_hopper_at(nm: String, pos: Vector3, hs: float, hy: float, with_ring: bool) -> Node3D:
	# Enlarged U-shaped open intake hopper with generous sloped funnel mouth, beefier steel walls,
	# top rim rails, stiffener ribs and caution stripes — clean gunmetal body, safety-yellow accents.
	var hopper := _node(self, nm, pos)
	hopper.scale = Vector3(hs, hy, hs)
	var hopper_mat: Material = _mat_gunmetal
	var slat: Material = _mat_steel_bare
	var dark: Material = _mat_painted_dark
	var rim_steel: Material = _mat_steel_light
	# Open-mouth sloped U-shaped funnel: back / left / right flared walls, NO blocking crossbar
	_add_box(hopper, Vector3(0.18, 1.14, 2.34), Vector3(-1.28, 0.70, 0.0), hopper_mat, Vector3(0.0, 0.0, 0.22))
	_add_box(hopper, Vector3(2.30, 1.02, 0.18), Vector3(-0.26, 0.64, -1.04), hopper_mat, Vector3(-0.22, 0.0, 0.0))
	_add_box(hopper, Vector3(2.30, 1.02, 0.18), Vector3(-0.26, 0.64, 1.04), hopper_mat, Vector3(0.22, 0.0, 0.0))
	# heavy steel floor chute + base skid
	_add_box(hopper, Vector3(2.42, 0.20, 2.02), Vector3(-0.24, 0.34, 0.0), dark)
	_add_box(hopper, Vector3(2.60, 0.30, 2.30), Vector3(-0.24, 0.15, 0.0), slat)
	# top rim steel rails capping the flared funnel mouth
	_add_box(hopper, Vector3(0.17, 0.14, 2.66), Vector3(-1.42, 1.27, 0.0), rim_steel)
	_add_box(hopper, Vector3(2.40, 0.14, 0.16), Vector3(-0.14, 1.16, -1.155), rim_steel, Vector3(-0.22, 0.0, 0.0))
	_add_box(hopper, Vector3(2.40, 0.14, 0.16), Vector3(-0.14, 1.16, 1.155), rim_steel, Vector3(0.22, 0.0, 0.0))
	# vertical stiffener ribs outside each wall
	for rx in [-1.10, -0.45, 0.20, 0.80]:
		_add_box(hopper, Vector3(0.09, 0.90, 0.07), Vector3(rx, 0.62, -1.145), slat, Vector3(-0.22, 0.0, 0.0))
		_add_box(hopper, Vector3(0.09, 0.90, 0.07), Vector3(rx, 0.62, 1.145), slat, Vector3(0.22, 0.0, 0.0))
	for rz in [-0.75, 0.0, 0.75]:
		_add_box(hopper, Vector3(0.08, 0.92, 0.09), Vector3(-1.40, 0.68, rz), slat, Vector3(0.0, 0.0, 0.22))
	# hazard caution stripes along the hopper lip (painted safety yellow PBR)
	for hz in [-1.0, 1.0]:
		for hx in [-1.05, -0.45, 0.15, 0.75]:
			_add_box(hopper, Vector3(0.38, 0.15, 0.05), Vector3(hx, 1.03, hz * 1.185), _shutter_mat, Vector3(hz * 0.22, 0.0, 0.0))
	for hz2 in [-0.85, -0.25, 0.35, 0.95]:
		_add_box(hopper, Vector3(0.05, 0.15, 0.38), Vector3(-1.44, 1.10, hz2), _shutter_mat, Vector3(0.0, 0.0, 0.22))
	if with_ring:
		_hopper_ring_mat = _unshaded_alpha(Color(0.82, 0.62, 0.18, 0.32))
		_add_torus(hopper, 2.15, 2.48, Vector3(-0.25, 0.05, 0.0), _hopper_ring_mat, Vector3.ZERO, 40, 8)
	return hopper


func _build_hopper() -> void:
	# All three intake hoppers: identical enlarged open funnels (1.6x footprint), one per lane, in a row
	# directly in front of the pile. Rotated +90 deg so the open mouth faces -Z (the belt intake at
	# z = -5.0) and the funnel sits SOUTH of it (z = -5.1 .. -1.2) — the player pours from the apron.
	for li in range(conv_machines.size()):
		var m: Dictionary = conv_machines[li]
		var lx: float = float(m["lane_x"])
		var hp: Vector3 = Vector3(lx, 0.0, HOPPER_NODE_Z)
		var hopper: Node3D = _build_hopper_at("IntakeHopper%d" % (li + 1), hp, 1.6, 1.32, true)
		hopper.rotation.y = PI * 0.5
		m["hopper"] = hopper
		m["hopper_pos"] = Vector3(lx, 0.0, HOPPER_CENTER_Z)
		m["blob"] = _add_blob(Vector2(7.2, 6.2), Vector3(lx, 0.024, HOPPER_CENTER_Z + 0.1), 0.58)


# ---------------------------------------------------------------------------
#  TRUCKS, 3-LANE CONVOY QUEUES, GANTRIES, FALLING CHUTE CHIPS
# ---------------------------------------------------------------------------
func _init_truck_materials() -> void:
	# High-detail Korean flat-front cab-over dump truck (Hyundai Mighty / Mega / Pavise style),
	# built procedurally in _build_korean_truck() — no external model/license dependencies.
	_truck_mats.clear()
	_truck_mats["beacon"] = _emissive(Color(1.0, 0.62, 0.08), Color(1.0, 0.52, 0.06), 2.2)
	_truck_beacon_mat = _truck_mats["beacon"]
	_truck_mats["glass"] = _std(Color(0.028, 0.05, 0.08), 0.55, 0.07)
	_truck_mats["seal"] = _std(Color(0.022, 0.022, 0.025), 0.0, 0.86)
	# Clean zero-rust factory paint (procedural clean paint maps, object-space triplanar so it rides
	# with each truck): dump bed paint, chassis, cab accents and trim. No blood-like rust splotches.
	_truck_mats["bed_dark"] = _painted(Color(0.16, 0.19, 0.23), 0.30, 0.50, 0.7, false)
	# Random per-truck dump bed paint: clean deep forest green or clean industrial slate gray.
	_truck_mats["bed_green"] = _painted(BED_GREEN, 0.25, 0.48, 0.55, false)
	_truck_mats["bed_green_trim"] = _painted(BED_GREEN_TRIM, 0.25, 0.48, 0.7, false)
	_truck_mats["bed_gray"] = _painted(BED_GRAY, 0.25, 0.48, 0.55, false)
	_truck_mats["bed_gray_trim"] = _painted(BED_GRAY_TRIM, 0.25, 0.48, 0.7, false)
	_truck_mats["chassis"] = _painted(Color(0.13, 0.15, 0.175), 0.30, 0.50, 0.8, false)
	_truck_mats["black"] = _std(Color(0.042, 0.045, 0.05), 0.05, 0.72)
	_truck_mats["tire"] = _std(Color(0.03, 0.031, 0.034), 0.0, 0.93)
	_truck_mats["rim"] = _pbr_tex(TEX_STEEL_A, TEX_STEEL_N, TEX_STEEL_R, Vector3(1.5, 1.5, 1.5), false, Color(0.98, 1.0, 1.03), 0.70, 0.9)
	_truck_mats["hub"] = _pbr_tex(TEX_STEEL_A, TEX_STEEL_N, TEX_STEEL_R, Vector3(1.5, 1.5, 1.5), false, Color(0.86, 0.89, 0.93), 0.65, 0.9)
	_truck_mats["chrome"] = _pbr_tex(TEX_STEEL_A, TEX_STEEL_N, TEX_STEEL_R, Vector3(1.8, 1.8, 1.8), false, Color(1.12, 1.15, 1.20), 0.90, 0.8)
	_truck_mats["alu"] = _pbr_tex(TEX_STEEL_A, TEX_STEEL_N, TEX_STEEL_R, Vector3(1.4, 1.4, 1.4), false, Color(1.0, 1.03, 1.07), 0.72, 0.9)
	_truck_mats["plate"] = _std(Color(0.90, 0.90, 0.86), 0.1, 0.58)
	_truck_mats["lamp_white"] = _emissive(Color(1.0, 0.97, 0.9), Color(1.0, 0.95, 0.85), 1.8)
	_truck_mats["lamp_amber"] = _emissive(Color(1.0, 0.55, 0.08), Color(1.0, 0.48, 0.05), 1.5)
	_truck_mats["lamp_red"] = _emissive(Color(0.85, 0.08, 0.06), Color(1.0, 0.08, 0.05), 1.4)
	# Cab paints: clean factory paint per truck tier (industrial white / metallic silver / industrial blue / deep navy)
	_truck_mats["paint_0"] = _painted(Color(0.90, 0.91, 0.92), 0.15, 0.34, 0.5, false)   # crisp industrial white
	_truck_mats["paint_1"] = _painted(Color(0.74, 0.77, 0.81), 0.35, 0.34, 0.5, false)   # metallic silver
	_truck_mats["paint_2"] = _painted(Color(0.16, 0.38, 0.62), 0.22, 0.36, 0.5, false)   # industrial blue
	_truck_mats["paint_3"] = _painted(Color(0.10, 0.22, 0.44), 0.25, 0.34, 0.5, false)   # deep navy
	# 450t BelAZ-style mega haul truck: clean safety-yellow body, white upper deck, blue ladder,
	# bright white steel rims, dark charcoal chassis — all ZERO-RUST factory paint.
	_truck_mats["belaz_yellow"] = _painted(Color(0.88, 0.68, 0.12), 0.18, 0.40, 0.42, false)
	_truck_mats["belaz_yellow_dk"] = _painted(Color(0.71, 0.52, 0.07), 0.22, 0.44, 0.5, false)
	_truck_mats["belaz_white"] = _painted(Color(0.90, 0.91, 0.89), 0.14, 0.36, 0.5, false)
	_truck_mats["belaz_blue"] = _painted(Color(0.08, 0.30, 0.64), 0.26, 0.36, 0.6, false)
	_truck_mats["belaz_rim"] = _painted(Color(0.93, 0.94, 0.95), 0.42, 0.30, 1.1, false)
	_truck_mats["belaz_char"] = _painted(Color(0.10, 0.115, 0.135), 0.38, 0.46, 0.7, false)
	_truck_mats["chip"] = _woodchip_mat(0.34, false, 1.75)
	_chip_mat_a = _woodchip_mat(0.46, false, 1.75)
	_chip_mat_b = _woodchip_mat(0.46, false, 1.75)
	_chip_mat_b.albedo_color = Color(0.54, 0.51, 0.48)


func _add_truck_wheel(g: Node3D, wheels: Array, x: float, z: float, dual: bool, side: float) -> void:
	var tire: Material = _truck_mats["tire"]
	var rim: Material = _truck_mats["rim"]
	var hub: Material = _truck_mats["hub"]
	var blk: Material = _truck_mats["black"]
	var wg := _node(g, "Wheel", Vector3(x, 0.55, z))
	var face_x: float = side * 0.215
	if dual:
		for ox in [-0.165, 0.165]:
			_add_cyl(wg, 0.50, 0.50, 0.30, 20, Vector3(ox, 0.0, 0.0), tire, Vector3(0.0, 0.0, PI * 0.5))
			_add_torus(wg, 0.40, 0.55, Vector3(ox, 0.0, 0.0), tire, Vector3(0.0, 0.0, PI * 0.5), 24, 6)
		face_x = side * 0.34
	else:
		_add_cyl(wg, 0.50, 0.50, 0.30, 20, Vector3.ZERO, tire, Vector3(0.0, 0.0, PI * 0.5))
		_add_torus(wg, 0.40, 0.55, Vector3.ZERO, tire, Vector3(0.0, 0.0, PI * 0.5), 24, 6)
	# deep-dish steel rim + hub + lug bolts on the outer face
	_add_cyl(wg, 0.31, 0.31, 0.06, 18, Vector3(face_x, 0.0, 0.0), rim, Vector3(0.0, 0.0, PI * 0.5))
	_add_cyl(wg, 0.155, 0.19, 0.11, 16, Vector3(face_x + side * 0.03, 0.0, 0.0), hub, Vector3(0.0, 0.0, PI * 0.5))
	_add_cyl(wg, 0.085, 0.10, 0.14, 12, Vector3(face_x + side * 0.05, 0.0, 0.0), blk, Vector3(0.0, 0.0, PI * 0.5))
	for bi in range(6):
		var ang: float = float(bi) * TAU / 6.0
		_add_cyl(wg, 0.022, 0.022, 0.035, 6, Vector3(face_x + side * 0.035, sin(ang) * 0.225, cos(ang) * 0.225), hub, Vector3(0.0, 0.0, PI * 0.5))
	wheels.append(wg)


func _add_wheel_arch(g: Node3D, x: float, cz: float, width: float, mat: Material) -> void:
	# curved wheel-arch eyebrow / fender flare over a wheel (radius 0.69 around axle y=0.55)
	var rf: float = 0.69
	for deg in [-74.0, -40.0, -6.0, 28.0, 62.0]:
		var th: float = deg_to_rad(deg)
		_add_box(g, Vector3(width, 0.06, 0.48), Vector3(x, 0.55 + rf * cos(th), cz + rf * sin(th)), mat, Vector3(th, 0.0, 0.0))


func _build_korean_truck(g: Node3D, wheels: Array, tier: int, bed_variant: String = "") -> Node3D:
	var paint: Material = _truck_mats["paint_%d" % clampi(tier, 0, 3)]
	var glass: Material = _truck_mats["glass"]
	var seal: Material = _truck_mats["seal"]
	# dump bed body/tailgate/headboard + ribs and rails: randomly deep construction green or slate gray
	var bvar: String = bed_variant if (bed_variant == "green" or bed_variant == "gray") else ("green" if (randi() % 2) == 0 else "gray")
	var bed: Material = _truck_mats["bed_" + bvar]
	var bed_trim: Material = _truck_mats["bed_green_trim"] if bvar == "green" else _truck_mats["bed_gray_trim"]
	var bed_dark: Material = _truck_mats["bed_dark"]
	var chassis: Material = _truck_mats["chassis"]
	var blk: Material = _truck_mats["black"]
	var chrome: Material = _truck_mats["chrome"]
	var alu: Material = _truck_mats["alu"]
	var plate: Material = _truck_mats["plate"]
	var lamp_w: Material = _truck_mats["lamp_white"]
	var lamp_a: Material = _truck_mats["lamp_amber"]
	var lamp_r: Material = _truck_mats["lamp_red"]
	var heavy: bool = tier >= 2
	# ------------------------------------------------------------------ wheels
	for side in [-1.0, 1.0]:
		_add_truck_wheel(g, wheels, side * 0.98, 2.85, false, side)
		_add_wheel_arch(g, side * 1.19, 2.85, 0.07, paint)
		if heavy:
			_add_truck_wheel(g, wheels, side * 0.88, -1.55, true, side)
			_add_truck_wheel(g, wheels, side * 0.88, -2.90, true, side)
		else:
			_add_truck_wheel(g, wheels, side * 0.88, -2.35, true, side)
	# ------------------------------------------------------------------ chassis rails + axles
	for side in [-1.0, 1.0]:
		_add_box(g, Vector3(0.14, 0.30, 7.6), Vector3(side * 0.42, 0.95, -0.15), chassis)
		# flat rear mudguard over the duals + hanging mudflap behind the last axle
		_add_box(g, Vector3(0.70, 0.05, 1.62), Vector3(side * 0.88, 1.17, -2.22 if heavy else -2.35), blk)
		_add_box(g, Vector3(0.62, 0.56, 0.035), Vector3(side * 0.88, 0.52, (-3.70 if heavy else -3.15)), blk)
	for cz in [-3.95, -2.2, -0.6, 1.0, 3.35]:
		_add_box(g, Vector3(0.92, 0.12, 0.16), Vector3(0.0, 0.95, cz), chassis)
	_add_box(g, Vector3(1.55, 0.14, 0.18), Vector3(0.0, 0.55, 2.85), chassis)
	for az in ([-1.55, -2.90] if heavy else [-2.35]):
		_add_box(g, Vector3(1.42, 0.20, 0.22), Vector3(0.0, 0.55, az), chassis)
		_add_sphere(g, 0.25, Vector3(0.0, 0.55, az), chassis, 12)
	# front leaf-spring hangers / shock mounts
	for side in [-1.0, 1.0]:
		_add_box(g, Vector3(0.10, 0.16, 1.05), Vector3(side * 0.55, 0.63, 2.85), chassis)
	# ------------------------------------------------------------------ front bumper + lights
	_add_box(g, Vector3(2.50, 0.46, 0.30), Vector3(0.0, 0.66, 4.14), paint)
	_add_box(g, Vector3(2.40, 0.13, 0.24), Vector3(0.0, 0.42, 4.10), blk)
	_add_box(g, Vector3(0.52, 0.13, 0.025), Vector3(0.0, 0.62, 4.30), plate)
	for side in [-1.0, 1.0]:
		_add_cyl(g, 0.075, 0.075, 0.06, 12, Vector3(side * 0.74, 0.66, 4.30), lamp_w, Vector3(PI * 0.5, 0.0, 0.0))
		_add_box(g, Vector3(0.10, 0.10, 0.14), Vector3(side * 0.42, 0.44, 4.27), chassis)
	# ------------------------------------------------------------------ flat-front cab-over shell
	# main cab shell (x ±1.18, z 2.27..3.89) + flat front panel (x ±1.06, z 3.89..4.01)
	# joined by 45° beveled corner columns -> cab-over flat vertical face with soft corners
	_add_box(g, Vector3(2.36, 1.88, 1.62), Vector3(0.0, 2.08, 3.08), paint)
	_add_box(g, Vector3(2.12, 1.88, 0.12), Vector3(0.0, 2.08, 3.95), paint)
	_add_box(g, Vector3(2.06, 0.30, 0.12), Vector3(0.0, 1.04, 3.99), paint)
	for side in [-1.0, 1.0]:
		_add_box(g, Vector3(0.10, 1.88, 0.22), Vector3(side * 1.086, 2.08, 3.906), paint, Vector3(0.0, -side * PI * 0.25, 0.0))
		# roof drip rail + cab side lower skirt
		_add_box(g, Vector3(0.05, 0.08, 1.62), Vector3(side * 1.19, 2.97, 3.08), seal)
		_add_box(g, Vector3(0.06, 0.26, 1.52), Vector3(side * 1.185, 1.27, 3.08), chassis)
		# door seams (front / rear / bottom)
		_add_box(g, Vector3(0.02, 1.68, 0.03), Vector3(side * 1.192, 2.10, 3.70), seal)
		_add_box(g, Vector3(0.02, 1.68, 0.03), Vector3(side * 1.192, 2.10, 2.56), seal)
		_add_box(g, Vector3(0.02, 0.03, 1.16), Vector3(side * 1.192, 1.26, 3.13), seal)
		# recessed door handle
		_add_box(g, Vector3(0.035, 0.10, 0.26), Vector3(side * 1.198, 2.02, 2.72), blk)
		_add_box(g, Vector3(0.045, 0.05, 0.18), Vector3(side * 1.212, 2.02, 2.72), chrome)
		# side window + rubber frame
		_add_quad(g, 0.90, 0.60, Vector3(side * 1.186, 2.48, 3.12), glass, Vector3(0.0, side * PI * 0.5, 0.0))
		_add_box(g, Vector3(0.04, 0.06, 0.98), Vector3(side * 1.192, 2.81, 3.12), seal)
		_add_box(g, Vector3(0.04, 0.06, 0.98), Vector3(side * 1.192, 2.15, 3.12), seal)
		_add_box(g, Vector3(0.04, 0.70, 0.06), Vector3(side * 1.192, 2.48, 3.61), seal)
		_add_box(g, Vector3(0.04, 0.70, 0.06), Vector3(side * 1.192, 2.48, 2.63), seal)
		# entry steps + brackets
		_add_box(g, Vector3(0.46, 0.045, 0.26), Vector3(side * 1.15, 1.00, 3.46), bed_dark)
		_add_box(g, Vector3(0.46, 0.045, 0.26), Vector3(side * 1.15, 0.72, 3.46), bed_dark)
		_add_box(g, Vector3(0.05, 0.44, 0.05), Vector3(side * 0.94, 0.83, 3.46), chassis)
		# outrigger mirrors on black tubular arms
		_add_cyl(g, 0.022, 0.022, 0.48, 8, Vector3(side * 1.33, 2.74, 3.90), blk, Vector3(0.0, 0.0, PI * 0.5))
		_add_cyl(g, 0.022, 0.022, 0.48, 8, Vector3(side * 1.33, 2.36, 3.90), blk, Vector3(0.0, 0.0, PI * 0.5))
		_add_cyl(g, 0.022, 0.022, 0.44, 8, Vector3(side * 1.55, 2.55, 3.90), blk)
		_add_box(g, Vector3(0.11, 0.50, 0.24), Vector3(side * 1.55, 2.66, 3.88), blk)
		_add_quad(g, 0.19, 0.42, Vector3(side * 1.608, 2.66, 3.88), chrome, Vector3(0.0, side * PI * 0.5, 0.0))
		_add_box(g, Vector3(0.09, 0.24, 0.20), Vector3(side * 1.55, 2.18, 3.92), blk)
		_add_quad(g, 0.15, 0.19, Vector3(side * 1.598, 2.18, 3.92), chrome, Vector3(0.0, side * PI * 0.5, 0.0))
		# rectangular headlight cluster + amber turn signal
		_add_box(g, Vector3(0.44, 0.27, 0.06), Vector3(side * 0.80, 1.48, 4.02), blk)
		_add_quad(g, 0.34, 0.145, Vector3(side * 0.80, 1.52, 4.052), lamp_w)
		_add_box(g, Vector3(0.34, 0.055, 0.03), Vector3(side * 0.80, 1.385, 4.05), lamp_a)
		_add_box(g, Vector3(0.07, 0.05, 0.03), Vector3(side * 0.975, 1.60, 4.05), lamp_a)
		# roof clearance marker lamps
		_add_box(g, Vector3(0.16, 0.05, 0.07), Vector3(side * 0.88, 3.085, 3.95), lamp_a)
		# fog-light reflector recess in bumper
		_add_box(g, Vector3(0.24, 0.14, 0.04), Vector3(side * 0.74, 0.66, 4.28), blk)
	# roof + brow visor + marker lamps
	_add_box(g, Vector3(2.40, 0.10, 1.76), Vector3(0.0, 3.03, 3.08), paint)
	_add_box(g, Vector3(2.26, 0.09, 0.34), Vector3(0.0, 2.985, 3.99), paint, Vector3(-0.18, 0.0, 0.0))
	for rx in [-0.32, 0.0, 0.32]:
		_add_box(g, Vector3(0.16, 0.05, 0.07), Vector3(rx, 3.085, 3.96), lamp_a)
	# panoramic windshield + rubber seal + wipers
	_add_quad(g, 1.86, 0.84, Vector3(0.0, 2.42, 4.022), glass, Vector3(-0.07, 0.0, 0.0))
	_add_box(g, Vector3(1.98, 0.06, 0.05), Vector3(0.0, 2.90, 4.025), seal)
	_add_box(g, Vector3(1.98, 0.06, 0.05), Vector3(0.0, 1.94, 4.025), seal)
	for side in [-1.0, 1.0]:
		_add_box(g, Vector3(0.06, 0.94, 0.05), Vector3(side * 0.97, 2.42, 4.025), seal)
	_add_box(g, Vector3(0.025, 0.52, 0.025), Vector3(-0.36, 2.19, 4.058), blk, Vector3(0.0, 0.0, 0.95))
	_add_box(g, Vector3(0.025, 0.52, 0.025), Vector3(0.30, 2.19, 4.058), blk, Vector3(0.0, 0.0, 0.95))
	_add_box(g, Vector3(0.03, 0.03, 0.28), Vector3(-0.52, 2.01, 4.05), blk, Vector3(0.0, 0.0, 0.1))
	_add_box(g, Vector3(0.03, 0.03, 0.28), Vector3(0.14, 2.01, 4.05), blk, Vector3(0.0, 0.0, 0.1))
	# recessed black grille with horizontal slats + chrome bar
	_add_box(g, Vector3(1.10, 0.40, 0.06), Vector3(0.0, 1.62, 4.02), blk)
	for gy in [1.72, 1.62, 1.52]:
		_add_box(g, Vector3(1.04, 0.03, 0.035), Vector3(0.0, gy, 4.055), bed_dark)
	_add_box(g, Vector3(0.44, 0.06, 0.04), Vector3(0.0, 1.845, 4.04), chrome)
	# roof beacon lamp (blinks with the game state)
	var beacon := _add_cyl(g, 0.10, 0.13, 0.20, 12, Vector3(0.0, 3.18, 2.62), _truck_beacon_mat)
	# ------------------------------------------------------------------ underbody: tank, box, guards, exhaust
	_add_cyl(g, 0.30, 0.30, 1.25, 16, Vector3(-0.98, 0.82, 0.35), alu, Vector3(PI * 0.5, 0.0, 0.0))
	_add_cyl(g, 0.315, 0.315, 0.06, 16, Vector3(-0.98, 0.82, 0.02), bed_dark, Vector3(PI * 0.5, 0.0, 0.0))
	_add_cyl(g, 0.315, 0.315, 0.06, 16, Vector3(-0.98, 0.82, 0.70), bed_dark, Vector3(PI * 0.5, 0.0, 0.0))
	_add_cyl(g, 0.06, 0.06, 0.08, 8, Vector3(-0.98, 1.13, 0.58), chrome)
	_add_box(g, Vector3(0.52, 0.42, 0.72), Vector3(0.98, 0.80, 0.28), chassis)
	_add_box(g, Vector3(0.56, 0.05, 0.76), Vector3(0.98, 1.03, 0.28), bed_dark)
	_add_cyl(g, 0.17, 0.17, 0.62, 12, Vector3(0.98, 0.72, -0.62), alu, Vector3(PI * 0.5, 0.0, 0.0))
	for side in [-1.0, 1.0]:
		_add_box(g, Vector3(0.07, 0.17, 1.55), Vector3(side * 1.12, 0.62, 0.05), bed_dark)
		_add_box(g, Vector3(0.06, 0.50, 0.07), Vector3(side * 1.08, 0.88, -0.55), chassis)
		_add_box(g, Vector3(0.06, 0.50, 0.07), Vector3(side * 1.08, 0.88, 0.65), chassis)
	_add_cyl(g, 0.065, 0.065, 1.75, 10, Vector3(1.00, 1.95, 2.10), chrome)
	_add_cyl(g, 0.085, 0.085, 0.30, 10, Vector3(1.00, 2.83, 2.10), bed_dark)
	# ------------------------------------------------------------------ heavy ribbed dump bed (random green / slate gray)
	_add_box(g, Vector3(2.44, 0.14, 5.55), Vector3(0.0, 1.31, BED_CZ), bed_trim)
	_add_box(g, Vector3(2.44, 1.98, 0.14), Vector3(0.0, 2.37, 1.37), bed)
	_add_box(g, Vector3(2.52, 0.09, 0.22), Vector3(0.0, 3.39, 1.37), bed_trim)
	_add_box(g, Vector3(1.30, 0.46, 0.03), Vector3(0.0, 2.86, 1.295), bed_trim)
	for side in [-1.0, 1.0]:
		_add_box(g, Vector3(0.12, 1.35, 5.55), Vector3(side * 1.16, 2.055, BED_CZ), bed)
		_add_box(g, Vector3(0.18, 0.10, 5.62), Vector3(side * 1.17, 2.78, BED_CZ), bed)
		_add_box(g, Vector3(0.16, 0.12, 5.62), Vector3(side * 1.17, 1.42, BED_CZ), bed_trim)
		for rz in [-3.95, -3.20, -2.45, -1.70, -0.95, -0.20, 0.55, 1.25]:
			_detail(_add_box(g, Vector3(0.09, 1.27, 0.16), Vector3(side * 1.235, 2.05, rz), bed_trim))
		# rear tail lights + mudflaps
		_add_box(g, Vector3(0.46, 0.19, 0.06), Vector3(side * 0.92, 0.95, -4.14), blk)
		_add_box(g, Vector3(0.18, 0.12, 0.025), Vector3(side * 1.00, 0.95, -4.175), lamp_r)
		_add_box(g, Vector3(0.11, 0.12, 0.025), Vector3(side * 0.82, 0.95, -4.175), lamp_a)
		_add_box(g, Vector3(0.08, 0.10, 0.025), Vector3(side * 0.71, 0.95, -4.175), lamp_w)
	# tailgate with ribs, hinges and latches
	_add_box(g, Vector3(2.30, 1.24, 0.10), Vector3(0.0, 2.00, -4.16), bed)
	_add_box(g, Vector3(2.30, 0.10, 0.05), Vector3(0.0, 1.62, -4.215), bed_trim)
	_add_box(g, Vector3(2.30, 0.10, 0.05), Vector3(0.0, 2.38, -4.215), bed_trim)
	_add_box(g, Vector3(0.12, 1.20, 0.05), Vector3(0.0, 2.00, -4.215), bed_trim)
	for hx in [-0.95, 0.0, 0.95]:
		_add_cyl(g, 0.055, 0.055, 0.24, 10, Vector3(hx, 1.42, -4.235), chassis, Vector3(0.0, 0.0, PI * 0.5))
	for side in [-1.0, 1.0]:
		_add_box(g, Vector3(0.09, 0.26, 0.10), Vector3(side * 1.08, 2.45, -4.20), bed_trim)
	# rear hinge beam + telescopic hydraulic lift ram under the bed
	_add_box(g, Vector3(2.20, 0.16, 0.14), Vector3(0.0, 1.22, -4.05), chassis)
	_add_cyl(g, 0.17, 0.17, 1.60, 14, Vector3(0.0, 1.10, 0.45), chassis, Vector3(PI * 0.5, 0.0, 0.0))
	_add_cyl(g, 0.10, 0.10, 1.05, 12, Vector3(0.0, 1.10, 1.35), chrome, Vector3(PI * 0.5, 0.0, 0.0))
	_add_box(g, Vector3(0.46, 0.34, 0.16), Vector3(0.0, 1.10, -0.30), bed_dark)
	_add_box(g, Vector3(0.46, 0.34, 0.16), Vector3(0.0, 1.22, 1.64), bed_dark)
	# rear underrun safety bar + plate
	_add_box(g, Vector3(2.20, 0.14, 0.10), Vector3(0.0, 0.58, -4.30), bed_dark)
	for bx in [-0.72, 0.72]:
		_add_box(g, Vector3(0.08, 0.52, 0.08), Vector3(bx, 0.84, -4.28), chassis)
	_add_box(g, Vector3(0.52, 0.13, 0.025), Vector3(0.0, 0.58, -4.36), plate)
	return beacon


func _bed_dims_for_tier(ti: int) -> Dictionary:
	if ti >= 5:
		# 450t BelAZ-style mega haul truck: V-shaped ribbed safety-yellow body, 8.3 m wide bed interior
		# (local 4.1 m x 1.95 = 8.0 m wide, 9.0 m long), floor higher than the giant 3.6 m tires.
		return {"w": 4.10, "l": 4.60, "h": 0.80, "cz": -1.30, "base": 3.40, "peak_z": 2.15, "model_len": BELAZ_MODEL_LEN, "rear": BELAZ_REAR, "ky": 0.78, "kx": 1.0}
	if ti >= 4:
		# 50t articulated dump trailer: long 6.8 m (local) dump body riding over a tri-axle bogie
		return {"w": BED_W, "l": 6.8, "h": BED_H, "cz": -0.8, "base": BED_BASE_Y, "peak_z": 2.9, "model_len": TRAILER_MODEL_LEN, "rear": TRAILER_REAR, "ky": 0.90, "kx": 1.0}
	return {"w": BED_W, "l": BED_L, "h": BED_H, "cz": BED_CZ, "base": BED_BASE_Y, "peak_z": 2.25, "model_len": TRUCK_MODEL_LEN, "rear": 4.36, "ky": 1.0, "kx": 1.0}


func _build_trailer_truck(g: Node3D, wheels: Array, bed_variant: String = "") -> Node3D:
	# 50t articulated dump trailer: crisp white cab-over tractor + long deep-green / slate-gray dump
	# trailer (same zero-rust clean painted steel as the smaller trucks). Local model spans
	# z = -4.48 (tail) .. +9.60 (front bumper) -> 14.1 m x 1.72 scale = 24.2 m long.
	var paint: Material = _truck_mats["paint_0"]
	var glass: Material = _truck_mats["glass"]
	var seal: Material = _truck_mats["seal"]
	var bvar: String = bed_variant if (bed_variant == "green" or bed_variant == "gray") else ("green" if (randi() % 2) == 0 else "gray")
	var bed: Material = _truck_mats["bed_" + bvar]
	var bed_trim: Material = _truck_mats["bed_green_trim"] if bvar == "green" else _truck_mats["bed_gray_trim"]
	var bed_dark: Material = _truck_mats["bed_dark"]
	var chassis: Material = _truck_mats["chassis"]
	var blk: Material = _truck_mats["black"]
	var chrome: Material = _truck_mats["chrome"]
	var alu: Material = _truck_mats["alu"]
	var plate: Material = _truck_mats["plate"]
	var lamp_w: Material = _truck_mats["lamp_white"]
	var lamp_a: Material = _truck_mats["lamp_amber"]
	var lamp_r: Material = _truck_mats["lamp_red"]
	# ------------------------------------------------------------------ wheels (front single + tractor duals + trailer tri-axle duals)
	for side in [-1.0, 1.0]:
		_add_truck_wheel(g, wheels, side * 0.98, 8.15, false, side)
		_add_wheel_arch(g, side * 1.19, 8.15, 0.07, paint)
		_add_truck_wheel(g, wheels, side * 0.88, 2.95, true, side)
		_add_box(g, Vector3(0.70, 0.05, 1.90), Vector3(side * 0.88, 1.17, 2.95), blk)
		_add_box(g, Vector3(0.62, 0.56, 0.035), Vector3(side * 0.88, 0.52, 1.90), blk)
		for az in [-1.2, -2.3, -3.4]:
			_add_truck_wheel(g, wheels, side * 0.88, az, true, side)
		_add_box(g, Vector3(0.70, 0.05, 3.60), Vector3(side * 0.88, 1.17, -2.30), blk)
		_add_box(g, Vector3(0.62, 0.56, 0.035), Vector3(side * 0.88, 0.52, -4.05), blk)
	# ------------------------------------------------------------------ tractor chassis + axles
	for side in [-1.0, 1.0]:
		_add_box(g, Vector3(0.14, 0.30, 6.9), Vector3(side * 0.42, 0.95, 6.0), chassis)
	for cz in [2.95, 4.4, 5.9, 7.4, 8.15, 9.0]:
		_add_box(g, Vector3(0.92, 0.12, 0.16), Vector3(0.0, 0.95, cz), chassis)
	_add_box(g, Vector3(1.55, 0.14, 0.18), Vector3(0.0, 0.55, 8.15), chassis)
	_add_box(g, Vector3(1.42, 0.20, 0.22), Vector3(0.0, 0.55, 2.95), chassis)
	_add_sphere(g, 0.25, Vector3(0.0, 0.55, 2.95), chassis, 12)
	for side in [-1.0, 1.0]:
		_add_box(g, Vector3(0.10, 0.16, 1.05), Vector3(side * 0.55, 0.63, 8.15), chassis)
	# front bumper + lights + plate
	_add_box(g, Vector3(2.50, 0.46, 0.30), Vector3(0.0, 0.66, 9.44), paint)
	_add_box(g, Vector3(2.40, 0.13, 0.24), Vector3(0.0, 0.42, 9.40), blk)
	_add_box(g, Vector3(0.52, 0.13, 0.025), Vector3(0.0, 0.62, 9.60), plate)
	for side in [-1.0, 1.0]:
		_add_cyl(g, 0.075, 0.075, 0.06, 12, Vector3(side * 0.74, 0.66, 9.60), lamp_w, Vector3(PI * 0.5, 0.0, 0.0))
		_add_box(g, Vector3(0.10, 0.10, 0.14), Vector3(side * 0.42, 0.44, 9.57), chassis)
	# ------------------------------------------------------------------ flat-front cab-over shell (cab shifted forward to z 8.38)
	_add_box(g, Vector3(2.36, 1.88, 1.62), Vector3(0.0, 2.08, 8.38), paint)
	_add_box(g, Vector3(2.12, 1.88, 0.12), Vector3(0.0, 2.08, 9.25), paint)
	_add_box(g, Vector3(2.06, 0.30, 0.12), Vector3(0.0, 1.04, 9.29), paint)
	for side in [-1.0, 1.0]:
		_add_box(g, Vector3(0.10, 1.88, 0.22), Vector3(side * 1.086, 2.08, 9.206), paint, Vector3(0.0, -side * PI * 0.25, 0.0))
		_add_box(g, Vector3(0.05, 0.08, 1.62), Vector3(side * 1.19, 2.97, 8.38), seal)
		_add_box(g, Vector3(0.06, 0.26, 1.52), Vector3(side * 1.185, 1.27, 8.38), chassis)
		_add_box(g, Vector3(0.02, 1.68, 0.03), Vector3(side * 1.192, 2.10, 9.00), seal)
		_add_box(g, Vector3(0.02, 1.68, 0.03), Vector3(side * 1.192, 2.10, 7.86), seal)
		_add_box(g, Vector3(0.02, 0.03, 1.16), Vector3(side * 1.192, 1.26, 8.43), seal)
		_add_box(g, Vector3(0.035, 0.10, 0.26), Vector3(side * 1.198, 2.02, 8.02), blk)
		_add_box(g, Vector3(0.045, 0.05, 0.18), Vector3(side * 1.212, 2.02, 8.02), chrome)
		_add_quad(g, 0.90, 0.60, Vector3(side * 1.186, 2.48, 8.42), glass, Vector3(0.0, side * PI * 0.5, 0.0))
		_add_box(g, Vector3(0.04, 0.06, 0.98), Vector3(side * 1.192, 2.81, 8.42), seal)
		_add_box(g, Vector3(0.04, 0.06, 0.98), Vector3(side * 1.192, 2.15, 8.42), seal)
		_add_box(g, Vector3(0.04, 0.70, 0.06), Vector3(side * 1.192, 2.48, 8.91), seal)
		_add_box(g, Vector3(0.04, 0.70, 0.06), Vector3(side * 1.192, 2.48, 7.93), seal)
		_add_box(g, Vector3(0.46, 0.045, 0.26), Vector3(side * 1.15, 1.00, 8.76), bed_dark)
		_add_box(g, Vector3(0.46, 0.045, 0.26), Vector3(side * 1.15, 0.72, 8.76), bed_dark)
		_add_box(g, Vector3(0.05, 0.44, 0.05), Vector3(side * 0.94, 0.83, 8.76), chassis)
		_add_cyl(g, 0.022, 0.022, 0.48, 8, Vector3(side * 1.33, 2.74, 9.20), blk, Vector3(0.0, 0.0, PI * 0.5))
		_add_cyl(g, 0.022, 0.022, 0.48, 8, Vector3(side * 1.33, 2.36, 9.20), blk, Vector3(0.0, 0.0, PI * 0.5))
		_add_cyl(g, 0.022, 0.022, 0.44, 8, Vector3(side * 1.55, 2.55, 9.20), blk)
		_add_box(g, Vector3(0.11, 0.50, 0.24), Vector3(side * 1.55, 2.66, 9.18), blk)
		_add_quad(g, 0.19, 0.42, Vector3(side * 1.608, 2.66, 9.18), chrome, Vector3(0.0, side * PI * 0.5, 0.0))
		_add_box(g, Vector3(0.09, 0.24, 0.20), Vector3(side * 1.55, 2.18, 9.22), blk)
		_add_quad(g, 0.15, 0.19, Vector3(side * 1.598, 2.18, 9.22), chrome, Vector3(0.0, side * PI * 0.5, 0.0))
		_add_box(g, Vector3(0.44, 0.27, 0.06), Vector3(side * 0.80, 1.48, 9.32), blk)
		_add_quad(g, 0.34, 0.145, Vector3(side * 0.80, 1.52, 9.352), lamp_w)
		_add_box(g, Vector3(0.34, 0.055, 0.03), Vector3(side * 0.80, 1.385, 9.35), lamp_a)
		_add_box(g, Vector3(0.07, 0.05, 0.03), Vector3(side * 0.975, 1.60, 9.35), lamp_a)
		_add_box(g, Vector3(0.16, 0.05, 0.07), Vector3(side * 0.88, 3.085, 9.25), lamp_a)
		_add_box(g, Vector3(0.24, 0.14, 0.04), Vector3(side * 0.74, 0.66, 9.58), blk)
	_add_box(g, Vector3(2.40, 0.10, 1.76), Vector3(0.0, 3.03, 8.38), paint)
	_add_box(g, Vector3(2.26, 0.09, 0.34), Vector3(0.0, 2.985, 9.29), paint, Vector3(-0.18, 0.0, 0.0))
	for rx in [-0.32, 0.0, 0.32]:
		_add_box(g, Vector3(0.16, 0.05, 0.07), Vector3(rx, 3.085, 9.26), lamp_a)
	_add_quad(g, 1.86, 0.84, Vector3(0.0, 2.42, 9.322), glass, Vector3(-0.07, 0.0, 0.0))
	_add_box(g, Vector3(1.98, 0.06, 0.05), Vector3(0.0, 2.90, 9.325), seal)
	_add_box(g, Vector3(1.98, 0.06, 0.05), Vector3(0.0, 1.94, 9.325), seal)
	for side in [-1.0, 1.0]:
		_add_box(g, Vector3(0.06, 0.94, 0.05), Vector3(side * 0.97, 2.42, 9.325), seal)
	_add_box(g, Vector3(0.025, 0.52, 0.025), Vector3(-0.36, 2.19, 9.358), blk, Vector3(0.0, 0.0, 0.95))
	_add_box(g, Vector3(0.025, 0.52, 0.025), Vector3(0.30, 2.19, 9.358), blk, Vector3(0.0, 0.0, 0.95))
	_add_box(g, Vector3(1.10, 0.40, 0.06), Vector3(0.0, 1.62, 9.32), blk)
	for gy in [1.72, 1.62, 1.52]:
		_add_box(g, Vector3(1.04, 0.03, 0.035), Vector3(0.0, gy, 9.355), bed_dark)
	_add_box(g, Vector3(0.44, 0.06, 0.04), Vector3(0.0, 1.845, 9.34), chrome)
	var beacon := _add_cyl(g, 0.10, 0.13, 0.20, 12, Vector3(0.0, 3.18, 7.92), _truck_beacon_mat)
	# tractor underbody: fuel tanks, battery box, twin exhaust stacks, fifth-wheel coupling
	for side in [-1.0, 1.0]:
		_add_cyl(g, 0.30, 0.30, 1.25, 16, Vector3(side * 0.98, 0.82, 5.65), alu, Vector3(PI * 0.5, 0.0, 0.0))
		_add_cyl(g, 0.315, 0.315, 0.06, 16, Vector3(side * 0.98, 0.82, 5.02), bed_dark, Vector3(PI * 0.5, 0.0, 0.0))
		_add_cyl(g, 0.315, 0.315, 0.06, 16, Vector3(side * 0.98, 0.82, 6.28), bed_dark, Vector3(PI * 0.5, 0.0, 0.0))
		_add_cyl(g, 0.065, 0.065, 1.9, 10, Vector3(side * 1.0, 2.05, 7.40), chrome)
		_add_cyl(g, 0.085, 0.085, 0.30, 10, Vector3(side * 1.0, 2.95, 7.40), bed_dark)
	_add_box(g, Vector3(0.52, 0.42, 0.72), Vector3(0.0, 0.80, 5.0), chassis)
	_add_cyl(g, 0.62, 0.68, 0.16, 18, Vector3(0.0, 1.20, 3.60), bed_dark)
	# ------------------------------------------------------------------ long articulated dump trailer
	for side in [-1.0, 1.0]:
		_add_box(g, Vector3(0.20, 0.42, 7.30), Vector3(side * 0.62, 1.02, -0.70), chassis)
	for cz2 in [-4.20, -3.30, -2.40, -1.50, -0.60, 0.30, 1.20, 2.10, 2.80]:
		_add_box(g, Vector3(1.50, 0.14, 0.16), Vector3(0.0, 1.02, cz2), chassis)
	for az2 in [-1.2, -2.3, -3.4]:
		_add_box(g, Vector3(1.42, 0.20, 0.22), Vector3(0.0, 0.55, az2), chassis)
	_add_box(g, Vector3(1.30, 0.42, 1.30), Vector3(0.0, 1.28, 2.35), chassis, Vector3(0.18, 0.0, 0.0))
	_add_box(g, Vector3(2.44, 0.14, 7.00), Vector3(0.0, 1.31, -0.80), bed_trim)
	_add_box(g, Vector3(2.44, 1.98, 0.14), Vector3(0.0, 2.37, 2.67), bed)
	_add_box(g, Vector3(2.52, 0.09, 0.22), Vector3(0.0, 3.39, 2.67), bed_trim)
	_add_box(g, Vector3(1.30, 0.46, 0.03), Vector3(0.0, 2.86, 2.595), bed_trim)
	for side in [-1.0, 1.0]:
		_add_box(g, Vector3(0.12, 1.35, 7.00), Vector3(side * 1.16, 2.055, -0.80), bed)
		_add_box(g, Vector3(0.18, 0.10, 7.06), Vector3(side * 1.17, 2.78, -0.80), bed)
		_add_box(g, Vector3(0.16, 0.12, 7.06), Vector3(side * 1.17, 1.42, -0.80), bed_trim)
		var rz2: float = -4.0
		while rz2 <= 2.5:
			_detail(_add_box(g, Vector3(0.09, 1.27, 0.16), Vector3(side * 1.235, 2.05, rz2), bed_trim))
			rz2 += 0.72
		_add_box(g, Vector3(0.46, 0.19, 0.06), Vector3(side * 0.92, 0.95, -4.38), blk)
		_add_box(g, Vector3(0.18, 0.12, 0.025), Vector3(side * 1.00, 0.95, -4.415), lamp_r)
		_add_box(g, Vector3(0.11, 0.12, 0.025), Vector3(side * 0.82, 0.95, -4.415), lamp_a)
		_add_box(g, Vector3(0.08, 0.10, 0.025), Vector3(side * 0.71, 0.95, -4.415), lamp_w)
	_add_box(g, Vector3(2.30, 1.24, 0.10), Vector3(0.0, 2.00, -4.24), bed)
	_add_box(g, Vector3(2.30, 0.10, 0.05), Vector3(0.0, 1.62, -4.295), bed_trim)
	_add_box(g, Vector3(2.30, 0.10, 0.05), Vector3(0.0, 2.38, -4.295), bed_trim)
	_add_box(g, Vector3(0.12, 1.20, 0.05), Vector3(0.0, 2.00, -4.295), bed_trim)
	for hx in [-0.95, 0.0, 0.95]:
		_add_cyl(g, 0.055, 0.055, 0.24, 10, Vector3(hx, 1.42, -4.315), chassis, Vector3(0.0, 0.0, PI * 0.5))
	for side in [-1.0, 1.0]:
		_add_box(g, Vector3(0.09, 0.26, 0.10), Vector3(side * 1.08, 2.45, -4.28), bed_trim)
	_add_cyl(g, 0.17, 0.17, 1.70, 14, Vector3(0.0, 1.10, 0.35), chassis, Vector3(PI * 0.5, 0.0, 0.0))
	_add_cyl(g, 0.10, 0.10, 1.10, 12, Vector3(0.0, 1.10, 1.30), chrome, Vector3(PI * 0.5, 0.0, 0.0))
	_add_box(g, Vector3(0.46, 0.34, 0.16), Vector3(0.0, 1.10, -0.40), bed_dark)
	_add_box(g, Vector3(2.20, 0.14, 0.10), Vector3(0.0, 0.58, -4.42), bed_dark)
	for bx in [-0.72, 0.72]:
		_add_box(g, Vector3(0.08, 0.52, 0.08), Vector3(bx, 0.84, -4.40), chassis)
	_add_box(g, Vector3(0.52, 0.13, 0.025), Vector3(0.0, 0.58, -4.48), plate)
	return beacon


func _add_belaz_wheel(g: Node3D, wheels: Array, side: float, ax_z: float, nm: String) -> void:
	# One corner of the 450t mega haul truck: DUAL giant rubber tires on a bright white steel rim.
	# Local model units: tire radius 1.55 m -> 1.95 scale = 3.02 m radius / 6.05 m tall dual tires.
	var tire: Material = _truck_mats["tire"]
	var rim: Material = _truck_mats["belaz_rim"]
	var blk: Material = _truck_mats["black"]
	var R: float = 1.55
	var wg := _node(g, nm, Vector3(side * 1.62, R, ax_z))
	for di in range(2):
		var ox: float = -0.45 if di == 0 else 0.45
		_add_cyl(wg, R - 0.02, R - 0.02, 0.86, 26, Vector3(ox, 0.0, 0.0), tire, Vector3(0.0, 0.0, PI * 0.5))
		_add_torus(wg, R * 0.58, R, Vector3(ox, 0.0, 0.0), tire, Vector3(0.0, 0.0, PI * 0.5), 26, 10)
		# deep tread rings: 22 raised rubber lugs around each tire
		for li in range(22):
			var ang: float = float(li) * TAU / 22.0
			_detail(_add_box(wg, Vector3(0.82, 0.10, 0.21), Vector3(ox, cos(ang) * (R - 0.03), sin(ang) * (R - 0.03)), tire, Vector3(ang, 0.0, 0.0)))
	# bright white steel rim faces (flush with the tire), hub and 10 lug bolts
	for di2 in range(2):
		var fx: float = (-0.45 - 0.38) if di2 == 0 else (0.45 + 0.38)
		var fsg: float = -1.0 if di2 == 0 else 1.0
		_add_cyl(wg, R * 0.55, R * 0.55, 0.10, 24, Vector3(fx, 0.0, 0.0), rim, Vector3(0.0, 0.0, PI * 0.5))
		_add_cyl(wg, R * 0.24, R * 0.28, 0.16, 18, Vector3(fx + fsg * 0.07, 0.0, 0.0), rim, Vector3(0.0, 0.0, PI * 0.5))
		_add_cyl(wg, R * 0.11, R * 0.13, 0.16, 14, Vector3(fx + fsg * 0.11, 0.0, 0.0), blk, Vector3(0.0, 0.0, PI * 0.5))
		for bi in range(10):
			var ba: float = float(bi) * TAU / 10.0
			_detail(_add_cyl(wg, 0.055, 0.055, 0.05, 8, Vector3(fx + fsg * 0.08, sin(ba) * R * 0.39, cos(ba) * R * 0.39), blk, Vector3(0.0, 0.0, PI * 0.5)))
	wheels.append(wg)


func _build_belaz_truck(g: Node3D, wheels: Array, _bed_variant: String = "") -> Node3D:
	# 450t BelAZ 75710-inspired mega haul truck — procedural high-detail model, ZERO rust factory paint.
	# Local model units (+Z = front/deck end; at the loading bay rotation PI -> front faces north -Z,
	# tailgate faces the conveyor chute at world z ~ 10). Local extents: z -3.87 .. +6.01 (9.9 m),
	# x +/-2.64 max (5.28 m wide -> 1.95 scale = 10.3 m wide), top y 4.98 (9.7 m tall).
	# Layout: 4 corners x DUAL giant tires (R 1.55), white upper deck riding above the front tires,
	# side-mounted left operator cab, blue access ladder + safety handrails, ribbed safety-yellow
	# V-shaped dump body with an angled canopy protector over the cab. Every part is kept clear of
	# the tires, the gantry rails and the 18 m lane spacing.
	var yel: Material = _truck_mats["belaz_yellow"]
	var yel_dk: Material = _truck_mats["belaz_yellow_dk"]
	var wht: Material = _truck_mats["belaz_white"]
	var blu: Material = _truck_mats["belaz_blue"]
	var chr_m: Material = _truck_mats["belaz_char"]
	var chassis: Material = _truck_mats["chassis"]
	var blk: Material = _truck_mats["black"]
	var chrome: Material = _truck_mats["chrome"]
	var steel: Material = _truck_mats["alu"]
	var glass: Material = _truck_mats["glass"]
	var lamp_w: Material = _truck_mats["lamp_white"]
	var lamp_a: Material = _truck_mats["lamp_amber"]
	var lamp_r: Material = _truck_mats["lamp_red"]
	var beacon_mat: Material = _truck_beacon_mat
	var R: float = 1.55
	var axle_f: float = 3.35
	var axle_r: float = -1.75
	# ------------------------------------------------------------------ giant dual tires (4 corners x 2)
	for side in [-1.0, 1.0]:
		_add_belaz_wheel(g, wheels, side, axle_f, "WheelF" + ("L" if side < 0.0 else "R"))
		_add_belaz_wheel(g, wheels, side, axle_r, "WheelR" + ("L" if side < 0.0 else "R"))
	# ------------------------------------------------------------------ axles, diffs, hydropneumatic struts
	for az in [axle_f, axle_r]:
		_add_cyl(g, 0.26, 0.26, 3.9, 18, Vector3(0.0, R, az), chassis, Vector3(0.0, 0.0, PI * 0.5))
		_add_sphere(g, 0.40, Vector3(0.0, R, az), chassis, 16)
		_add_cyl(g, 0.34, 0.34, 0.26, 16, Vector3(0.72, R, az), chassis, Vector3(0.0, 0.0, PI * 0.5))
		for side in [-1.0, 1.0]:
			_add_cyl(g, 0.15, 0.15, 0.80, 14, Vector3(side * 0.62, 1.72, az), chr_m)
			_add_cyl(g, 0.08, 0.08, 0.50, 12, Vector3(side * 0.62, 1.20, az), chrome)
			_add_box(g, Vector3(0.30, 0.22, 0.30), Vector3(side * 0.62, 2.16, az), chassis)
			# steering tie rod (kept between the frame rail and the inner tire face)
			_add_cyl(g, 0.055, 0.055, 0.42, 10, Vector3(side * 0.40, 1.08, az + 0.34), steel, Vector3(0.0, 0.0, PI * 0.5))
	# ------------------------------------------------------------------ heavy ladder frame + cross members (between the tires)
	for side in [-1.0, 1.0]:
		_add_box(g, Vector3(0.30, 0.50, 8.90), Vector3(side * 0.42, 1.42, 0.95), chassis)
		_add_box(g, Vector3(0.09, 0.18, 8.40), Vector3(side * 0.42, 1.20, 0.95), chr_m)
	for cz in [-3.45, -2.45, -1.45, -0.45, 0.15, 1.45, 2.35, 3.25, 4.15, 5.05, 5.45]:
		_add_box(g, Vector3(0.95, 0.24, 0.22), Vector3(0.0, 1.42, cz), chassis)
	# wide lateral frame member in the clear gap between the front & rear tire pairs
	_add_box(g, Vector3(3.70, 0.26, 0.24), Vector3(0.0, 1.28, 0.80), chassis)
	_add_box(g, Vector3(2.60, 0.46, 0.32), Vector3(0.0, 1.22, -3.82), chassis)
	# fuel / hydraulic tanks tucked in the gap between the axles
	for side in [-1.0, 1.0]:
		_add_cyl(g, 0.30, 0.30, 1.10, 18, Vector3(side * 2.02, 1.05, 0.78), steel, Vector3(PI * 0.5, 0.0, 0.0))
		for tz in [0.32, 0.78, 1.24]:
			_add_torus(g, 0.29, 0.33, Vector3(side * 2.02, 1.05, tz), chr_m, Vector3(PI * 0.5, 0.0, 0.0), 18, 6)
		_add_cyl(g, 0.06, 0.06, 0.10, 10, Vector3(side * 2.02, 1.38, 0.78), chrome)
	# ------------------------------------------------------------------ white upper deck (front platform above the front tires)
	_add_box(g, Vector3(4.90, 0.22, 4.62), Vector3(0.0, 3.28, 3.34), wht)
	_add_box(g, Vector3(4.94, 0.10, 4.66), Vector3(0.0, 3.15, 3.34), chr_m)
	for side in [-1.0, 1.0]:
		_add_box(g, Vector3(0.10, 0.72, 4.5), Vector3(side * 2.45, 2.80, 3.30), wht)
		_add_box(g, Vector3(0.12, 0.10, 4.5), Vector3(side * 2.47, 2.44, 3.30), yel)
		# deck support pillars running up from the frame between the front tires
		_add_box(g, Vector3(0.22, 1.52, 4.40), Vector3(side * 0.55, 2.42, 3.30), chassis)
	_add_box(g, Vector3(4.4, 0.30, 0.26), Vector3(0.0, 2.98, 5.40), chassis)
	# front bumper, under-runner blade and tow hooks
	_add_box(g, Vector3(5.0, 0.52, 0.36), Vector3(0.0, 1.10, 5.68), yel_dk)
	_add_box(g, Vector3(4.86, 0.30, 0.30), Vector3(0.0, 0.72, 5.66), chr_m)
	for side in [-1.0, 1.0]:
		_add_box(g, Vector3(0.16, 0.20, 0.22), Vector3(side * 1.55, 0.96, 5.90), chrome)
	# front radiator grille with horizontal slats + headlight clusters
	_add_box(g, Vector3(2.35, 0.98, 0.14), Vector3(0.62, 2.48, 5.52), chr_m)
	for gy in range(6):
		_add_box(g, Vector3(2.24, 0.075, 0.08), Vector3(0.62, 2.09 + float(gy) * 0.155, 5.60), steel)
	_add_box(g, Vector3(2.46, 0.10, 0.16), Vector3(0.62, 3.02, 5.56), yel_dk)
	for side in [-1.0, 1.0]:
		_add_box(g, Vector3(0.46, 0.30, 0.10), Vector3(side * 2.06, 2.66, 5.60), blk)
		_add_quad(g, 0.34, 0.18, Vector3(side * 2.06, 2.68, 5.66), lamp_w)
		_add_box(g, Vector3(0.14, 0.07, 0.05), Vector3(side * 2.06, 2.48, 5.65), lamp_a)
		_add_box(g, Vector3(0.26, 0.12, 0.06), Vector3(side * 1.85, 1.12, 5.88), lamp_w)
		_add_box(g, Vector3(0.16, 0.07, 0.05), Vector3(side * 2.20, 1.12, 5.88), lamp_a)
	# ------------------------------------------------------------------ side-mounted operator cab (left front, under the canopy)
	var cab_y: float = 3.39
	_add_box(g, Vector3(1.60, 0.24, 2.04), Vector3(-1.55, cab_y + 0.12, 2.95), wht)
	_add_box(g, Vector3(1.46, 1.10, 1.88), Vector3(-1.55, cab_y + 0.66, 2.95), glass)
	for px in [-0.73, 0.73]:
		for pz in [-0.95, 0.95]:
			_add_box(g, Vector3(0.11, 1.26, 0.11), Vector3(-1.55 + px, cab_y + 0.66, 2.95 + pz), wht)
	_add_box(g, Vector3(1.66, 0.13, 2.10), Vector3(-1.55, cab_y + 1.29, 2.95), wht)
	_add_box(g, Vector3(1.62, 0.10, 2.02), Vector3(-1.55, cab_y + 0.16, 2.95), wht)
	_add_box(g, Vector3(1.68, 0.07, 0.20), Vector3(-1.55, cab_y + 1.24, 3.98), wht, Vector3(-0.16, 0.0, 0.0))
	# door seams + recessed handle (right face of cab) and roof work lights
	_add_box(g, Vector3(0.025, 1.06, 0.03), Vector3(-0.815, cab_y + 0.64, 3.20), blk)
	_add_box(g, Vector3(0.025, 1.06, 0.03), Vector3(-0.815, cab_y + 0.64, 2.52), blk)
	_add_box(g, Vector3(0.05, 0.09, 0.22), Vector3(-0.805, cab_y + 0.52, 2.72), chrome)
	for wx in [-2.10, -1.55, -1.00]:
		_add_box(g, Vector3(0.26, 0.16, 0.10), Vector3(wx, cab_y + 1.40, 3.86), blk)
		_add_quad(g, 0.20, 0.10, Vector3(wx, cab_y + 1.40, 3.915), lamp_w)
	# outrigger mirror on the cab's right front corner
	_add_cyl(g, 0.028, 0.028, 0.42, 8, Vector3(-0.72, cab_y + 0.92, 3.98), blk, Vector3(0.0, 0.0, PI * 0.5))
	_add_cyl(g, 0.028, 0.028, 0.36, 8, Vector3(-0.90, cab_y + 0.76, 4.06), blk)
	_add_box(g, Vector3(0.14, 0.36, 0.07), Vector3(-0.90, cab_y + 0.84, 4.10), blk)
	_add_quad(g, 0.11, 0.30, Vector3(-0.90, cab_y + 0.84, 4.14), chrome)
	# amber roof beacon (returns blinking node) in front of the canopy edge
	var beacon := _add_cyl(g, 0.11, 0.13, 0.20, 12, Vector3(-1.55, cab_y + 1.48, 3.45), beacon_mat)
	_add_cyl(g, 0.14, 0.14, 0.05, 12, Vector3(-1.55, cab_y + 1.38, 3.45), blk)
	# ------------------------------------------------------------------ twin exhaust stacks on the right walkway
	for exz in [3.55, 4.05]:
		_add_cyl(g, 0.10, 0.10, 1.10, 14, Vector3(2.10, 3.75, exz), chr_m)
		_add_cyl(g, 0.12, 0.12, 0.16, 14, Vector3(2.10, 4.30, exz), chrome)
		_add_cyl(g, 0.08, 0.08, 0.22, 12, Vector3(2.10, 4.43, exz + 0.07), chrome, Vector3(-0.5, 0.0, 0.0))
	_add_box(g, Vector3(0.28, 0.08, 0.86), Vector3(2.10, 3.86, 3.80), chr_m)
	_add_box(g, Vector3(0.26, 0.06, 0.22), Vector3(2.10, 3.42, 3.80), chr_m)
	# ------------------------------------------------------------------ blue access ladder + safety handrails
	for lz in [1.28, 1.70]:
		_add_box(g, Vector3(0.06, 3.05, 0.06), Vector3(2.56, 2.42, lz), blu)
		for by in [3.05, 3.50]:
			_add_box(g, Vector3(0.14, 0.06, 0.06), Vector3(2.50, by, lz), blu)
	for ri in range(9):
		_add_box(g, Vector3(0.055, 0.05, 0.46), Vector3(2.56, 1.00 + float(ri) * 0.30, 1.49), blu)
	# ladder top loop handrail curving onto the deck
	_add_box(g, Vector3(0.06, 0.06, 0.62), Vector3(2.24, 4.02, 1.49), blu)
	_add_box(g, Vector3(0.06, 0.90, 0.06), Vector3(1.96, 3.58, 1.49), blu)
	# upper safety handrails along the white deck front (ahead of the canopy protector)
	for side in [-1.0, 1.0]:
		for pz in [3.10, 3.89, 4.68, 5.48]:
			_add_cyl(g, 0.035, 0.035, 1.00, 8, Vector3(side * 2.42, 3.89, pz), blu)
		_add_box(g, Vector3(0.07, 0.07, 2.52), Vector3(side * 2.42, 4.36, 4.29), blu)
		_add_box(g, Vector3(0.065, 0.065, 2.52), Vector3(side * 2.42, 3.92, 4.29), blu)
	_add_box(g, Vector3(4.88, 0.07, 0.07), Vector3(0.0, 4.36, 5.50), blu)
	_add_box(g, Vector3(4.88, 0.065, 0.065), Vector3(0.0, 3.92, 5.50), blu)
	# short rear grab rail behind the bed front (right side walkway, ahead of the canopy edge)
	for pz2 in [0.22, 0.84]:
		_add_cyl(g, 0.035, 0.035, 1.08, 8, Vector3(2.42, 3.93, pz2), blu)
	_add_box(g, Vector3(0.07, 0.07, 0.70), Vector3(2.42, 4.44, 0.53), blu)
	# ------------------------------------------------------------------ V-shaped ribbed dump body (sits above the rear tires)
	# V floor: shallow trough meeting above the frame, outer edges on the 2.02 m line
	_add_box(g, Vector3(2.06, 0.14, 4.70), Vector3(-0.99, 3.215, -1.37), yel, Vector3(0.0, 0.0, -0.094))
	_add_box(g, Vector3(2.06, 0.14, 4.70), Vector3(0.99, 3.215, -1.37), yel, Vector3(0.0, 0.0, 0.094))
	_add_box(g, Vector3(0.30, 0.16, 4.70), Vector3(0.0, 3.11, -1.37), yel_dk)
	# slanted side walls + top rim rails
	_add_box(g, Vector3(0.14, 0.99, 4.70), Vector3(-2.27, 3.735, -1.37), yel, Vector3(0.0, 0.0, 0.532))
	_add_box(g, Vector3(0.14, 0.99, 4.70), Vector3(2.27, 3.735, -1.37), yel, Vector3(0.0, 0.0, -0.532))
	for side in [-1.0, 1.0]:
		_add_box(g, Vector3(0.24, 0.14, 4.78), Vector3(side * 2.52, 4.16, -1.37), yel_dk)
		_add_box(g, Vector3(0.10, 0.12, 4.78), Vector3(side * 2.34, 3.76, -1.37), yel_dk, Vector3(0.0, 0.0, -side * 0.532))
		# outer vertical stiffening ribs following the slanted wall
		for rzi in range(7):
			var rzz: float = -3.55 + float(rzi) * 0.71
			_add_box(g, Vector3(0.11, 0.99, 0.15), Vector3(side * 2.35, 3.72, rzz), yel, Vector3(0.0, 0.0, -side * 0.532))
		# under-floor longitudinal box beams between the rear tires
		_add_box(g, Vector3(0.22, 0.26, 4.5), Vector3(side * 0.55, 2.98, -1.37), chr_m)
	# front headboard + canopy protector: steep lower flare + flat roof over the cab
	_add_box(g, Vector3(4.90, 0.92, 0.16), Vector3(0.0, 3.735, 0.96), yel)
	_add_box(g, Vector3(5.0, 0.16, 0.24), Vector3(0.0, 4.16, 0.96), yel_dk)
	_add_box(g, Vector3(4.90, 0.15, 0.88), Vector3(0.0, 4.52, 1.205), yel, Vector3(-0.973, 0.0, 0.0))
	_add_box(g, Vector3(4.90, 0.16, 1.55), Vector3(0.0, 4.88, 2.20), yel)
	for side in [-1.0, 1.0]:
		_add_box(g, Vector3(0.16, 0.22, 0.90), Vector3(side * 2.40, 4.50, 1.205), yel_dk, Vector3(-0.973, 0.0, 0.0))
		_add_box(g, Vector3(0.16, 0.22, 1.58), Vector3(side * 2.40, 4.86, 2.20), yel_dk)
	_add_box(g, Vector3(4.94, 0.20, 0.16), Vector3(0.0, 4.86, 2.94), yel_dk)
	# rear tailgate wall with ribs/hinges + tail lamps
	_add_box(g, Vector3(4.90, 1.04, 0.18), Vector3(0.0, 3.66, -3.66), yel)
	_add_box(g, Vector3(5.0, 0.16, 0.26), Vector3(0.0, 4.16, -3.66), yel_dk)
	for rxi in [-1.65, -0.55, 0.55, 1.65]:
		_add_box(g, Vector3(0.15, 0.90, 0.12), Vector3(rxi, 3.64, -3.77), yel_dk)
	for hxx in [-1.9, -0.65, 0.65, 1.9]:
		_add_cyl(g, 0.13, 0.13, 0.42, 12, Vector3(hxx, 3.16, -3.74), chassis, Vector3(0.0, 0.0, PI * 0.5))
	for side in [-1.0, 1.0]:
		_add_box(g, Vector3(0.52, 0.22, 0.08), Vector3(side * 2.15, 3.05, -3.80), blk)
		_add_box(g, Vector3(0.20, 0.15, 0.03), Vector3(side * 2.24, 3.05, -3.85), lamp_r)
		_add_box(g, Vector3(0.14, 0.15, 0.03), Vector3(side * 2.02, 3.05, -3.85), lamp_a)
	return beacon


func _build_truck_entity() -> Dictionary:
	var chip: Material = _truck_mats["chip"]
	var t_idx: int = clampi(truck_idx, 0, TRUCKS.size() - 1)
	var sc: float = float(TRUCKS[t_idx]["scale"])
	var bd: Dictionary = _bed_dims_for_tier(t_idx)
	var bed_variant: String = "green" if (randi() % 2) == 0 else "gray"
	var g := Node3D.new()
	g.name = "Truck"
	add_child(g)
	var wheels: Array = []
	var beacon: Node3D
	if t_idx >= 5:
		beacon = _build_belaz_truck(g, wheels, bed_variant)
		# contact AO blob: local footprint 5.05 x 9.7 m centred under the 18.9 m long body
		_add_blob_child(g, Vector2(5.05, 9.7), Vector3(0.0, 0.035 / sc, 1.08), 0.5)
	elif t_idx >= 4:
		beacon = _build_trailer_truck(g, wheels, bed_variant)
		_add_blob_child(g, Vector2(3.4, 14.2), Vector3(0.0, 0.035 / sc, 2.5), 0.5)
	else:
		beacon = _build_korean_truck(g, wheels, t_idx, bed_variant)
		# 4) contact AO blob under each truck so the heavy chassis sits into the concrete.
		# Child of the scaled truck group: its footprint scales 1:1 with the truck, while y is divided
		# by the scale so the decal always stays 0.035 m above the slab.
		_add_blob_child(g, Vector2(3.3, 9.0), Vector3(0.0, 0.035 / sc, -0.1), 0.5)
	# Dynamic woodchip load inside the dump bed (aligned to this truck's bed interior)
	var fill := _add_box(g, Vector3(float(bd["w"]), 1.0, float(bd["l"])), Vector3(0.0, float(bd["base"]) + 0.15, float(bd["cz"])), chip)
	fill.visible = false
	var peak := _add_cyl(g, 0.02, 1.0, 1.65, 18, Vector3(0.0, float(bd["base"]) + 0.85, float(bd["cz"])), chip)
	peak.visible = false
	peak.scale = Vector3(0.12, 0.06, 0.12)
	g.scale = Vector3(sc, sc, sc)
	# All trucks park on the horizontal road lanes facing +X (east, out toward their own east road gate)
	g.rotation.y = PI * 0.5
	g.position = Vector3(_truck_bay_x(0), 0.0, _lane_road_z(0))
	_apply_shadow_policy(g)
	return {"group": g, "wheels": wheels, "beacon": beacon, "fill": fill, "peak": peak, "speed": 0.0, "bed_variant": bed_variant, "bed_mat": _truck_mats["bed_" + bed_variant], "bed": bd}


func _cur_truck() -> Dictionary:
	return TRUCKS[clampi(truck_idx, 0, TRUCKS.size() - 1)]


func _cur_container() -> Dictionary:
	return CONTAINERS[clampi(container_idx, 0, CONTAINERS.size() - 1)]


func _cur_tier() -> Dictionary:
	return CLIP_TIERS[clampi(tier_idx, 0, CLIP_TIERS.size() - 1)]


func _manual_weapon_index() -> int:
	# Up to the 300 kg Air Vacuum the tool is held in the player's hands. From the mini excavator
	# (index 3) upward the equipment becomes an autonomous 3D world machine, while the hands keep
	# using the best manual tool.
	return mini(weapon_idx, 2)


func _cur_weapon() -> Variant:
	var wi: int = _manual_weapon_index()
	if wi >= 0 and wi < WEAPONS.size():
		return WEAPONS[wi]
	return null


func _cur_animal() -> Variant:
	if animal_idx >= 0 and animal_idx < ANIMALS.size():
		return ANIMALS[animal_idx]
	return null


func _truck_slot_gap() -> float:
	# Bumper-to-bumper convoy spacing: full model length at the current tier scale + 2.8 m clearance.
	var bd: Dictionary = _bed_dims_for_tier(truck_idx)
	return roundf((float(bd["model_len"]) * float(_cur_truck()["scale"]) + TRUCK_SLOT_MARGIN) * 10.0) / 10.0


func _lane_road_z(li: int) -> float:
	return float(LANE_ROAD_Z[clampi(li, 0, LANE_ROAD_Z.size() - 1)])


func _bay_chute_local_z() -> float:
	# Truck-local z where conveyor i's exit chute lands inside the dump bed. The truck is rotated +90 deg
	# about Y on the horizontal road (cab toward +X / east, local +Z -> world +X), so a local z maps to
	# world x = bay_x + z * scale. Standard trucks take the chute near the tailgate, the very long 50t
	# trailer takes it in the front half of its bed and the 450t BelAZ takes it mid-body, which keeps
	# the nose of every tier safely inside the east wall / road gate.
	if truck_idx >= 5:
		return -0.9
	if truck_idx >= 4:
		return 0.70
	return -2.7


func _truck_bay_x(li: int) -> float:
	# World x of the truck's origin on horizontal road `li` so its dump bed sits right under conveyor
	# `li`'s exit chute (x = lane x).
	var ti: int = clampi(truck_idx, 0, TRUCKS.size() - 1)
	var sc: float = float(TRUCKS[ti]["scale"])
	return float(CONVEYOR_LANES[clampi(li, 0, CONVEYOR_LANES.size() - 1)]["x"]) - _bay_chute_local_z() * sc


func _truck_front_extent() -> float:
	# How far the truck body reaches forward (+X, its cab) from its origin at the current tier.
	var bd: Dictionary = _bed_dims_for_tier(truck_idx)
	return (float(bd["model_len"]) - float(bd["rear"])) * float(_cur_truck()["scale"])


func _truck_rear_extent() -> float:
	# How far the truck body reaches back (-X, its tailgate) from its origin at the current tier.
	var bd: Dictionary = _bed_dims_for_tier(truck_idx)
	return float(bd["rear"]) * float(_cur_truck()["scale"])


func _truck_spawn_x() -> float:
	# ONE-WAY DRIVE-THROUGH: fresh empty trucks appear on the WEST asphalt apron outside their own
	# west entrance shutter, already facing +X (east), and drive straight FORWARD in through the
	# west gate to their bay under the 90° head chute — zero reversing at any point.
	return W_X0 - 2.6 - _truck_front_extent()


func _queue_slot_x(li: int, i: int, gap: float) -> float:
	# One dedicated horizontal road per conveyor: slot 0 is the loading bay directly under conveyor `li`'s
	# exit chute; any further slot simply steps east along the same road (never used for convoys).
	return _truck_bay_x(li) + float(i) * gap


func _build_lanes() -> void:
	_init_truck_materials()
	var lev_steel: Material = _mat_steel_bare
	var lev_yellow: Material = _mat_painted_yellow
	var lev_blade: Material = _mat_painted_dark
	var chip_box := _box_mesh(Vector3(0.2, 0.09, 0.28))
	lanes.clear()
	for def in CONVEYOR_LANES:
		var l_idx: int = int(def["idx"])
		var lx: float = float(def["x"])
		var lrz: float = _lane_road_z(l_idx)
		var lbay: float = _truck_bay_x(l_idx)
		var q: Array = []
		var gap: float = _truck_slot_gap()
		# ONE dedicated truck per horizontal road lane (no convoy queue behind it: zero truck-to-truck
		# blocking, the next empty truck only pulls in after this one has driven straight out east).
		for i in range(1):
			var tr: Dictionary = _build_truck_entity()
			tr["group"].position = Vector3(_queue_slot_x(l_idx, i, gap), 0.0, lrz)
			tr["group"].rotation.y = PI * 0.5
			q.append(tr)
		# overhead one-shot leveling scraper gantry — built in truck-local units and rotated +90 deg like
		# the truck (so local -Z is the tailgate, +Z the cab) and scaled with the current truck tier
		var lg := _node(self, "Leveler%d" % l_idx, Vector3(lbay, 0.0, lrz))
		lg.rotation.y = PI * 0.5
		var r_len: float = 9.2
		var r_y: float = 5.6
		var r_off: float = 2.85
		for ox in [-r_off, r_off]:
			_add_box(lg, Vector3(0.18, 0.22, r_len), Vector3(ox, r_y, 0.0), lev_steel)
			for oz in [-r_len * 0.5 + 0.2, r_len * 0.5 - 0.2]:
				_add_box(lg, Vector3(0.18, r_y, 0.18), Vector3(ox, r_y * 0.5, oz), lev_steel)
		var carriage := _node(lg, "Carriage", Vector3(0.0, 0.0, -4.30))
		_add_box(carriage, Vector3(r_off * 2.0 + 0.3, 0.24, 0.32), Vector3(0.0, r_y + 0.18, 0.0), lev_yellow)
		var blade_wrap := _node(carriage, "BladeWrap", Vector3(0.0, r_y - 1.6, 0.0))
		for ax in [-1.28, 1.28]:
			_add_box(blade_wrap, Vector3(0.12, 2.2, 0.12), Vector3(ax, 1.1, 0.0), lev_steel)
		_add_box(blade_wrap, Vector3(BED_W + 0.16, 0.42, 0.14), Vector3(0.0, 0.08, 0.0), lev_blade)
		_add_box(blade_wrap, Vector3(BED_W + 0.19, 0.09, 0.17), Vector3(0.0, -0.10, 0.0), lev_yellow)
		# falling woodchip cascade chips (18 per lane)
		var chips: Array = []
		for ci in range(18):
			var cm := MeshInstance3D.new()
			cm.mesh = chip_box
			cm.material_override = _chip_mat_a if ci % 2 == 0 else _chip_mat_b
			cm.visible = false
			add_child(cm)
			chips.append({"mesh": cm, "p": randf(), "ox": (randf() - 0.5) * 0.75, "oz": (randf() - 0.5) * 0.95, "spd": 1.45 + randf() * 0.65})
		lanes.append({
			"idx": l_idx, "x": lx, "road_z": lrz, "bay_x": lbay, "respawn": false, "queue": q,
			"load_kg": 0.0, "visual_load_kg": 0.0, "pour_stream_timer": 0.0, "full_notified": false,
			"chute_chips": chips, "level_sweep": -1.0, "level_done": false, "flatness": 0.0,
			"gantry": lg, "carriage": carriage, "blade": blade_wrap,
			"pending": 0.0, "packets": [], "kick": 0.0, "last_spawn": -10.0, "belt_active": false, "belt_speed": 0.0,
		})
	_sync_truck_scale()
	_sync_lane_visibility()
	_sync_dump_pile()


func _unlocked_lanes() -> int:
	return clampi(conveyor_lanes, 1, 3)


func _lane_arrived(ln: Dictionary) -> bool:
	var q: Array = ln["queue"]
	if q.size() <= 0:
		return false
	var gp: Vector3 = q[0]["group"].position
	return absf(gp.x - float(ln["bay_x"])) < 0.35 and absf(gp.z - float(ln["road_z"])) < 0.35


func _lane_has_room(li: int) -> bool:
	if li < 0 or li >= lanes.size() or li >= _unlocked_lanes():
		return false
	return float(lanes[li]["load_kg"]) < float(_cur_truck()["cap"]) - 0.01


func _lane_can_accept(li: int) -> bool:
	# Strict per-hopper loading: lane li accepts chips only when its own conveyor is unlocked, its own
	# truck is parked at the bay and that truck still has room.
	if li < 0 or li >= lanes.size() or li >= _unlocked_lanes():
		return false
	return _lane_has_room(li) and _lane_arrived(lanes[li])


func _lane_blocked(li: int) -> bool:
	return not _lane_can_accept(li)


func _full_ready_lanes() -> Array:
	var cap: float = float(_cur_truck()["cap"])
	var out: Array = []
	for i in range(_unlocked_lanes()):
		var ln: Dictionary = lanes[i]
		if _lane_arrived(ln) and float(ln["load_kg"]) >= cap - 0.01:
			out.append(ln)
	return out


func _sync_lane_visibility() -> void:
	var cnt: int = _unlocked_lanes()
	for ln in lanes:
		var show: bool = int(ln["idx"]) < cnt
		for tr in ln["queue"]:
			tr["group"].visible = show
			tr["fill"].visible = tr["fill"].visible and show
		ln["gantry"].visible = show
		var li_v: int = int(ln["idx"])
		if li_v < conv_machines.size():
			var cm: Dictionary = conv_machines[li_v]
			cm["active"] = show
			if cm["node"] != null:
				(cm["node"] as Node3D).visible = show
			if cm["hopper"] != null:
				(cm["hopper"] as Node3D).visible = show
			if cm.has("legs") and cm["legs"] != null:
				(cm["legs"] as Node3D).visible = show
			if cm.has("blob") and cm["blob"] != null:
				(cm["blob"] as MeshInstance3D).visible = show
			if cm.has("head_chute") and cm["head_chute"] != null:
				var hc_v: Dictionary = cm["head_chute"]
				(hc_v["node"] as Node3D).visible = show
				if bool((hc_v["ridge"] as MeshInstance3D).visible) and not show:
					(hc_v["ridge"] as MeshInstance3D).visible = false
		if not show:
			for cc in ln["chute_chips"]:
				cc["mesh"].visible = false


func _sync_truck_scale() -> void:
	var sc: float = float(_cur_truck()["scale"])
	var bd: Dictionary = _bed_dims_for_tier(truck_idx)
	var ky: float = float(bd["ky"])
	var kx: float = float(bd["kx"])
	for ln in lanes:
		var li_s: int = int(ln["idx"])
		var bay_x: float = _truck_bay_x(li_s)
		var rz: float = _lane_road_z(li_s)
		ln["bay_x"] = bay_x
		# gantry rails, carriage, blade and sweep range all live in truck-local units -> scale the node
		# (the 50t trailer & 450t BelAZ compress the gantry in Y so the crossbar clears the conveyor truss;
		#  the leveler blade stretches in X to the full bed width of each tier) and keep it on the truck
		# origin on horizontal road `li`
		var lg_n: Node3D = ln["gantry"]
		lg_n.scale = Vector3(sc * kx, sc * ky, sc)
		lg_n.position = Vector3(bay_x, 0.0, rz)
		lg_n.rotation.y = PI * 0.5
		ln["blade"].scale = Vector3((float(bd["w"]) + 0.16) / (BED_W + 0.16), 1.0, 1.0)
		for i in range(ln["queue"].size()):
			var tr: Dictionary = ln["queue"][i]
			var g: Node3D = tr["group"]
			g.scale = Vector3(sc, sc, sc)
			g.rotation.y = PI * 0.5
			g.position.y = 0.0
			g.position.z = rz
			if i == 0 and absf(g.position.x - bay_x) < 0.5:
				g.position.x = bay_x
	_sync_lane_visibility()
	_sync_dump_pile()


func _rebuild_truck_queue() -> void:
	# Replaces the parked truck on every horizontal road with a fresh model for the current truck tier
	# (paint colour, single vs tandem rear axle, trailer / tow rig / 450t BelAZ) backed into its bay
	# right under its own conveyor's exit chute.
	for ln in lanes:
		var li_r: int = int(ln["idx"])
		var rz_r: float = _lane_road_z(li_r)
		var bay_x_r: float = _truck_bay_x(li_r)
		var q: Array = ln["queue"]
		for i in range(q.size()):
			var old_g: Variant = q[i]["group"]
			if old_g != null and is_instance_valid(old_g):
				(old_g as Node).queue_free()
		var nq: Array = []
		var tr: Dictionary = _build_truck_entity()
		tr["group"].position = Vector3(bay_x_r, 0.0, rz_r)
		tr["group"].rotation.y = PI * 0.5
		nq.append(tr)
		ln["queue"] = nq
		ln["respawn"] = false
		ln["level_sweep"] = -1.0
		ln["level_done"] = false
		ln["flatness"] = 0.0
	_sync_truck_scale()
	_sync_dump_pile()


func _apply_truck_load_visual(tr: Dictionary, frac: float, flatness: float) -> void:
	if frac <= 0.001:
		tr["fill"].visible = false
		tr["peak"].visible = false
		return
	var bd: Dictionary = tr["bed"]
	var bw: float = float(bd["w"])
	var bl: float = float(bd["l"])
	var bh: float = float(bd["h"])
	var bcz: float = float(bd["cz"])
	var bbase: float = float(bd["base"])
	var bpeakz: float = float(bd["peak_z"])
	var h: float = maxf(0.08, frac * (bh - 0.18))
	tr["fill"].visible = true
	tr["fill"].scale = Vector3(1.0, h, 1.0)
	tr["fill"].position = Vector3(0.0, bbase + 0.11 + h * 0.5, bcz)
	tr["peak"].visible = frac > 0.06 and flatness < 0.99
	var ps: float = clampf(frac * 1.15, 0.15, 1.05)
	var peak_y: float = ps * (0.95 * (1.0 - flatness) + 0.06 * flatness)
	tr["peak"].scale = Vector3(ps * (1.0 + flatness * 0.06), maxf(0.02, peak_y), ps * (bpeakz + flatness * 0.20))
	tr["peak"].position = Vector3(0.0, bbase + 0.11 + h + (1.65 * maxf(0.02, peak_y)) * 0.30, bcz)


func _sync_dump_pile() -> void:
	if lanes.is_empty():
		return
	var cap: float = float(_cur_truck()["cap"])
	for ln in lanes:
		var q: Array = ln["queue"]
		if q.is_empty():
			continue
		var frac: float = clampf(float(ln["visual_load_kg"]) / cap, 0.0, 1.0)
		_apply_truck_load_visual(q[0], frac, float(ln["flatness"]))

# ---------------------------------------------------------------------------
#  BURIED CLIP (6-tier), PHYSICAL COINS, RANDOM PICKUPS, PARTICLES
# ---------------------------------------------------------------------------
func _setup_clip_and_coins(_save: Dictionary) -> void:
	_clip_mat = StandardMaterial3D.new()
	_clip_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_clip_mat.metallic = 0.92
	_clip_mat.roughness = 0.2
	_clip_mat.metallic_specular = 0.65
	_clip_mat.emission_enabled = true
	_clip_mat.emission_energy_multiplier = 0.6
	_clip_glint_mat = _unshaded_alpha(Color(1.0, 0.89, 0.36, 0.7))
	nail_node = Node3D.new()
	nail_node.name = "BuriedClip"
	add_child(nail_node)
	var pts: Array = [
		Vector2(-0.07, -0.22), Vector2(-0.07, 0.22), Vector2(0.0, 0.30), Vector2(0.08, 0.22),
		Vector2(0.08, -0.20), Vector2(0.02, -0.27), Vector2(-0.03, -0.20), Vector2(-0.03, 0.14),
		Vector2(0.01, 0.19), Vector2(0.04, 0.14), Vector2(0.04, -0.10),
	]
	var tube := MeshInstance3D.new()
	tube.mesh = _build_tube(pts, 0.022, 10)
	tube.material_override = _clip_mat
	nail_node.add_child(tube)
	_add_torus(nail_node, 0.18, 0.28, Vector3(0.0, 0.02, 0.0), _clip_glint_mat, Vector3.ZERO, 24, 6)
	nail_node.rotation = Vector3(PI * 0.5 - 0.18, 0.7, 0.35)
	_sync_clip_material()
	_beacon_ring = _add_torus(self, 1.1, 1.55, Vector3.ZERO, _unshaded_alpha(Color(0.99, 0.88, 0.28, 0.7)), Vector3.ZERO, 32, 6)
	_beacon_ring.visible = false

	# coin assets
	_coin_geo = CylinderMesh.new()
	_coin_geo.top_radius = 0.16
	_coin_geo.bottom_radius = 0.16
	_coin_geo.height = 0.04
	_coin_geo.radial_segments = 18
	var m1 := StandardMaterial3D.new()
	m1.albedo_color = Color(0.85, 0.47, 0.02)
	m1.metallic = 0.78
	m1.roughness = 0.28
	m1.emission_enabled = true
	m1.emission = Color(0.17, 0.07, 0.0)
	m1.emission_energy_multiplier = 0.4
	var m5 := StandardMaterial3D.new()
	m5.albedo_color = Color(0.89, 0.91, 0.94)
	m5.metallic = 0.85
	m5.roughness = 0.22
	m5.emission_enabled = true
	m5.emission = Color(0.12, 0.16, 0.23)
	m5.emission_energy_multiplier = 0.4
	var m25 := StandardMaterial3D.new()
	m25.albedo_color = Color(0.98, 0.8, 0.08)
	m25.metallic = 0.9
	m25.roughness = 0.18
	m25.emission_enabled = true
	m25.emission = Color(0.26, 0.13, 0.02)
	m25.emission_energy_multiplier = 0.5
	_coin_mats[1] = m1
	_coin_mats[5] = m5
	_coin_mats[25] = m25


func _sync_clip_material() -> void:
	var t_info: Dictionary = _cur_tier()
	_clip_mat.albedo_color = t_info["col"]
	_clip_mat.metallic = float(t_info["metal"])
	_clip_mat.roughness = float(t_info["rough"])
	_clip_mat.emission = t_info["emis"]
	_clip_glint_mat.albedo_color = Color(t_info["ring_col"], 0.7)


func _build_tube(pts: Array, radius: float, sides: int = 10) -> ArrayMesh:
	var samples: Array = []
	var n: int = pts.size()
	for i in range(n - 1):
		var p0: Vector2 = pts[maxi(i - 1, 0)]
		var p1: Vector2 = pts[i]
		var p2: Vector2 = pts[i + 1]
		var p3: Vector2 = pts[mini(i + 2, n - 1)]
		for k in range(4):
			var tt: float = float(k) / 4.0
			var q: Vector2 = 0.5 * ((2.0 * p1) + (-p0 + p2) * tt + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * tt * tt + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * tt * tt * tt)
			samples.append(q)
	samples.append(pts[n - 1])
	var cnt: int = samples.size()
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var idx := PackedInt32Array()
	var n1 := Vector3(0.0, 0.0, 1.0)
	for i in range(cnt):
		var q2: Vector2 = samples[i]
		var prev_q: Vector2 = samples[maxi(i - 1, 0)]
		var next_q: Vector2 = samples[mini(i + 1, cnt - 1)]
		var tang := Vector3(next_q.x - prev_q.x, next_q.y - prev_q.y, 0.0).normalized()
		var n2: Vector3 = tang.cross(n1).normalized()
		for s in range(sides):
			var ang: float = TAU * float(s) / float(sides)
			var dir: Vector3 = n1 * cos(ang) + n2 * sin(ang)
			verts.append(Vector3(q2.x, q2.y, 0.0) + dir * radius)
			norms.append(dir)
	for i in range(cnt - 1):
		for s in range(sides):
			var a: int = i * sides + s
			var b: int = i * sides + (s + 1) % sides
			var c: int = (i + 1) * sides + s
			var d: int = (i + 1) * sides + (s + 1) % sides
			idx.append(a)
			idx.append(c)
			idx.append(b)
			idx.append(b)
			idx.append(c)
			idx.append(d)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return m


func _remaining() -> float:
	return maxf(0.0, round(TOTAL_GRAINS - grains_removed))


func _place_nail(seed_val: int) -> void:
	var s: int = seed_val
	if s <= 0:
		s = (randi() % 999999) + 1
	nail_seed_val = s
	var rng := LCG.new(s)
	for _k in range(40):
		var a: float = rng.next() * TAU
		var r: float = 1.5 + rng.next() * 9.5
		var nx: float = PILE_CENTER.x + cos(a) * r
		var nz: float = PILE_CENTER.y + sin(a) * r
		var surf: float = _get_height_at(nx, nz)
		if surf >= 6.0:
			nail_pos = Vector3(nx, 0.22 + rng.next() * 0.65, nz)
			break
	nail_node.position = nail_pos
	nail_exposed = false
	_check_nail_exposed()


func _check_nail_exposed() -> void:
	var surf: float = _get_height_at(nail_pos.x, nail_pos.z)
	if surf <= nail_pos.y + 0.14 or _remaining() <= 0.0:
		nail_exposed = true
	nail_node.visible = nail_exposed and not won


func _scatter_buried_coins(seed_val: int) -> void:
	buried_coins.clear()
	var found_set: Dictionary = {}
	for fc in found_coins:
		found_set[int(fc)] = true
	var base_seed: int = seed_val if seed_val > 0 else 123456
	var rng := LCG.new(base_seed + 777)
	# Stratified hex-grid scatter over the FULL 27 m ellipse pile (semi-axes 72 x 46 m, rho <= 0.88):
	# every quadrant gets EXACTLY 270 coins (balanced 360° coverage), minimum spacing ~2.0 m (hex cell
	# 2.4 m, tiny 16% jitter) with no clumps. Every coin sits on the pile (height > 1 m) and far from
	# the 3 horizontal roads (north skirt z = +8.0 is 24.5 m south of ROAD 3's south edge).
	var pdf: float = 0.88
	var ax: float = PILE_RADIUS_X * pdf
	var bz: float = PILE_RADIUS * pdf
	var cell_s: float = 2.4
	var row_h: float = cell_s * 0.8660254
	var q_spots: Array = [[], [], [], []]
	var row_i: int = 0
	var zz: float = -bz
	while zz <= bz:
		var offx: float = (cell_s * 0.5) if (row_i % 2 == 1) else 0.0
		var xx: float = -ax + offx
		while xx <= ax:
			var jx: float = (rng.next() - 0.5) * cell_s * 0.16
			var jz: float = (rng.next() - 0.5) * cell_s * 0.16
			var ex: float = clampf(xx + jx, -ax, ax)
			var ez: float = clampf(zz + jz, -bz, bz)
			if (ex * ex) / (ax * ax) + (ez * ez) / (bz * bz) <= 1.0:
				var q: int = (1 if ex >= 0.0 else 0) + (2 if ez >= 0.0 else 0)
				(q_spots[q] as Array).append(Vector2(ex, ez))
			xx += cell_s
		zz += row_h
		row_i += 1
	# deterministic per-quadrant shuffle -> 270 evenly spread coins from each quadrant
	var picked: Array = []
	var per_q: int = 1080 / 4
	for q in range(4):
		var spots: Array = q_spots[q]
		for si in range(spots.size() - 1, 0, -1):
			var sj: int = int(floor(rng.next() * float(si + 1)))
			var tmp_s: Vector2 = spots[si]
			spots[si] = spots[sj]
			spots[sj] = tmp_s
		for k in range(mini(per_q, spots.size())):
			picked.append(spots[k])
	# interleave the quadrants so index order (and therefore the 15 gold / 120 silver tiers) spreads 360°
	var ordered: Array = []
	for k in range(per_q):
		for q in range(4):
			if k < (q_spots[q] as Array).size():
				ordered.append(picked[q * per_q + k] if (k < (q_spots[q] as Array).size()) else Vector2.ZERO)
	# fallback safety (never expected): pad up to 1080 from whatever is available
	var guard: int = 0
	while ordered.size() < 1080 and guard < 100000:
		guard += 1
		ordered.append((picked[guard % maxi(1, picked.size())] as Vector2))
	for i in range(mini(1080, ordered.size())):
		var sp: Vector2 = ordered[i]
		var cx: float = PILE_CENTER.x + sp.x
		var cz: float = PILE_CENTER.y + sp.y
		var surf: float = _get_height_at(cx, cz)
		var cy: float = 0.0
		if i < 64:
			cy = maxf(0.08, surf - 0.015 - rng.next() * 0.16)
		else:
			cy = maxf(0.12, rng.next() * maxf(0.2, surf - 0.18))
		var val: int = 1
		if i < 15:
			val = 25
		elif i < 135:
			val = 5
		buried_coins.append({"id": i, "x": cx, "y": cy, "z": cz, "val": val, "found": found_set.has(i)})


func _check_buried_coins(wx: float, wz: float, rad: float) -> void:
	if _suppress_coin_reward:
		return
	var found_any: bool = false
	var pad: float = rad + 0.5
	for c in buried_coins:
		if c["found"]:
			continue
		if absf(float(c["x"]) - wx) > pad or absf(float(c["z"]) - wz) > pad:
			continue
		var surf: float = _get_height_at(float(c["x"]), float(c["z"]))
		if surf <= float(c["y"]) + 0.09:
			c["found"] = true
			found_any = true
			if not found_coins.has(int(c["id"])):
				found_coins.append(int(c["id"]))
			var gain: int = roundi(float(c["val"]) * _coin_mult())
			money += gain
			total_coins += gain
			var m := MeshInstance3D.new()
			m.mesh = _coin_geo
			m.material_override = _coin_mats.get(int(c["val"]), _coin_mats[1])
			m.position = Vector3(float(c["x"]), maxf(surf, float(c["y"])) + 0.12, float(c["z"]))
			m.rotation.z = PI * 0.5
			add_child(m)
			popped_coins.append({"node": m, "vy": 4.8 + randf() * 1.6, "life": 0.95})
			if int(c["val"]) >= 25:
				_play_sfx("coin_big", -4.0)
				_spawn_grain_pop(gain, _t("✨금화 +", "✨Gold +"), Color(0.99, 0.88, 0.28))
				_show_toast(_t("✨ 우드칩 속 금화 발굴! +", "✨ Gold Coin Found! +") + _fmt_money(gain), "rare")
			elif int(c["val"]) >= 5:
				_play_sfx("coin", -6.0)
				_spawn_grain_pop(gain, _t("🪙은화 +", "🪙Silver +"), Color(0.89, 0.91, 0.94))
			else:
				_play_sfx("coin", -8.0)
				_spawn_grain_pop(gain, _t("🪙동전 +", "🪙Coin +"), Color(0.98, 0.75, 0.14))
	if found_any:
		_mark_meta_dirty()
		_refresh_hud()


func _build_pickup_shape(kind: String) -> Node3D:
	# 45-item rework shapes: 3 auto-loader robot tiers (small / mid / big), a lightning booster bolt
	# and the bomb. (The old 5-way stream / dual-wield / rage pickups were removed completely.)
	var g := Node3D.new()
	g.name = "Pickup_" + kind
	var dark := _std(Color(0.12, 0.16, 0.23), 0.6, 0.55)
	if kind == "haul_s" or kind == "haul_m" or kind == "haul_b":
		var sc_b: float = 0.82
		var body_col := Color(0.96, 0.62, 0.04)
		var glow_col := Color(0.96, 0.62, 0.04)
		if kind == "haul_m":
			sc_b = 1.04
			body_col = Color(0.92, 0.42, 0.05)
			glow_col = Color(0.95, 0.48, 0.08)
		elif kind == "haul_b":
			sc_b = 1.32
			body_col = Color(0.80, 0.16, 0.10)
			glow_col = Color(0.95, 0.22, 0.12)
		var y_mat := _std(body_col, 0.35, 0.38)
		var glow := _emissive(Color(1.0, 0.94, 0.54), glow_col, 1.2)
		_add_box(g, Vector3(0.68, 0.36, 0.52), Vector3(0.0, 0.08, 0.0), y_mat)
		_add_box(g, Vector3(0.36, 0.26, 0.42), Vector3(-0.08, 0.34, 0.0), dark)
		_add_cyl(g, 0.08, 0.09, 0.14, 10, Vector3(-0.08, 0.52, 0.0), glow)
		_add_box(g, Vector3(0.34, 0.24, 0.56), Vector3(0.46, 0.04, 0.0), dark, Vector3(0.0, 0.0, 0.32))
		if kind != "haul_s":
			# extra load rack / lift mast so the bigger tiers read as heavier machines
			_add_box(g, Vector3(0.10, 0.56, 0.10), Vector3(0.30, 0.44, 0.20), dark)
			_add_box(g, Vector3(0.10, 0.56, 0.10), Vector3(0.30, 0.44, -0.20), dark)
			_add_box(g, Vector3(0.30, 0.10, 0.50), Vector3(0.30, 0.72, 0.0), y_mat)
		if kind == "haul_b":
			_add_box(g, Vector3(0.74, 0.16, 0.58), Vector3(0.0, 0.0, 0.0), dark)
		g.scale = Vector3(sc_b, sc_b, sc_b)
	elif kind == "bomb":
		_add_sphere(g, 0.42, Vector3.ZERO, _std(Color(0.12, 0.16, 0.23), 0.85, 0.35), 18)
		_add_cyl(g, 0.14, 0.16, 0.16, 10, Vector3(0.0, 0.4, 0.0), _std(Color(0.28, 0.33, 0.4), 0.8, 0.4))
		_add_cyl(g, 0.03, 0.03, 0.24, 6, Vector3(0.06, 0.56, 0.0), _std(Color(0.57, 0.25, 0.05), 0.0, 0.9), Vector3(0.0, 0.0, -0.35))
		_add_sphere(g, 0.085, Vector3(0.12, 0.68, 0.0), _emissive(Color(1.0, 0.94, 0.54), Color(0.94, 0.27, 0.27), 1.6), 10)
	else:
		# "boost": electric blue-yellow ⚡ lightning bolt (work speed x3 for 30 s)
		var outer := _emissive(Color(0.98, 0.82, 0.16), Color(0.98, 0.72, 0.06), 1.1)
		var core := _emissive(Color(0.72, 0.92, 1.0), Color(0.20, 0.62, 0.98), 1.4)
		_add_cyl(g, 0.02, 0.26, 0.62, 4, Vector3(0.07, 0.20, 0.0), outer, Vector3(0.0, 0.0, -0.30))
		_add_cyl(g, 0.02, 0.24, 0.60, 4, Vector3(-0.07, -0.20, 0.0), outer, Vector3(0.0, 0.0, PI - 0.30))
		_add_cyl(g, 0.02, 0.15, 0.44, 4, Vector3(0.05, 0.16, 0.04), core, Vector3(0.0, 0.0, -0.30))
		_add_cyl(g, 0.02, 0.14, 0.42, 4, Vector3(-0.05, -0.16, 0.04), core, Vector3(0.0, 0.0, PI - 0.30))
	return g


func _pickup_pool() -> Array:
	# 45 items: 10 small + 10 mid + 10 large auto-loaders, 10 boosters, 5 bombs.
	var pool: Array = []
	for _i in range(10):
		pool.append("haul_s")
	for _i in range(10):
		pool.append("haul_m")
	for _i in range(10):
		pool.append("haul_b")
	for _i in range(10):
		pool.append("boost")
	for _i in range(5):
		pool.append("bomb")
	return pool


func _spawn_round_pickups(seed_val: int) -> void:
	for c in crates:
		if is_instance_valid(c["node"]):
			c["node"].queue_free()
	crates.clear()
	last_autoload = {}
	var base_seed: int = seed_val if seed_val > 0 else 123456
	var rng := Rng32.new((base_seed ^ 0x5bd1e995) & 0xFFFFFFFF)
	var kind_pool: Array = _pickup_pool()
	for i in range(kind_pool.size() - 1, 0, -1):
		var j: int = int(floor(rng.next() * float(i + 1)))
		var tmp: String = kind_pool[i]
		kind_pool[i] = kind_pool[j]
		kind_pool[j] = tmp
	# Spread the 45 special pickups EVENLY across the full elliptical pile in 360°: one point per
	# 8° ellipse-parameter sector (equal-area sectors), elliptical radius fraction 0.12..0.88, with
	# rejection against a 4.5 m minimum horizontal spacing -> never clumped, all buried in the chips.
	var n_items: int = kind_pool.size()
	var chosen_pts: Array = []
	for i in range(n_items):
		var base_t: float = TAU * float(i) / float(n_items)
		var pick := Vector2(PILE_CENTER.x, PILE_CENTER.y)
		var best_pick := pick
		var best_clear: float = -1.0
		for _att in range(70):
			var t_a: float = base_t + (rng.next() - 0.5) * (TAU / float(n_items)) * 0.94
			var rho: float = sqrt(0.0144 + rng.next() * (0.7744 - 0.0144))   # area-uniform 0.12 .. 0.88
			var qx: float = PILE_CENTER.x + cos(t_a) * PILE_RADIUS_X * rho
			var qz: float = PILE_CENTER.y + sin(t_a) * PILE_RADIUS * rho
			if _get_height_at(qx, qz) < 1.2:
				continue
			var clear: float = 1.0e9
			for q in chosen_pts:
				var qv: Vector2 = q
				clear = minf(clear, Vector2(qx - qv.x, qz - qv.y).length())
			if clear > best_clear:
				best_clear = clear
				best_pick = Vector2(qx, qz)
			if clear >= 4.5:
				break
		pick = best_pick
		chosen_pts.append(pick)
		var cx: float = pick.x
		var cz: float = pick.y
		var base_surf: float = _get_height_at(cx, cz)
		var depth_frac: float = 0.08 + rng.next() * 0.42
		var cy: float = maxf(0.45, base_surf * (1.0 - depth_frac))
		if collected_pickups.has(i):
			continue
		var kind: String = kind_pool[i % kind_pool.size()]
		var node: Node3D = _build_pickup_shape(kind)
		node.position = Vector3(cx, cy + 0.25, cz)
		var vis: bool = _get_height_at(cx, cz) <= cy + 0.55
		node.visible = vis
		add_child(node)
		crates.append({"slot": i, "x": cx, "z": cz, "y": cy, "node": node, "kind": kind, "phase": rng.next() * 6.0, "exposed": vis})


func _setup_particle_assets() -> void:
	_particle_geo = SphereMesh.new()
	_particle_geo.radius = 0.022
	_particle_geo.height = 0.044
	_particle_geo.radial_segments = 6
	_particle_geo.rings = 3
	_clod_mat_a = StandardMaterial3D.new()
	_clod_mat_a.albedo_texture = _woodchip_albedo
	_clod_mat_a.albedo_color = Color(0.88, 0.78, 0.62)
	_clod_mat_a.roughness = 0.94
	_clod_mat_b = StandardMaterial3D.new()
	_clod_mat_b.albedo_texture = _woodchip_albedo
	_clod_mat_b.albedo_color = Color(0.6, 0.48, 0.34)
	_clod_mat_b.roughness = 0.95
	_fire_mat = _unshaded(Color(0.98, 0.45, 0.09))


func _spawn_burst(x: float, y: float, z: float, n: int, fiery: bool) -> void:
	# 9) real GPU particle burst at the impact point (woodchip flakes + sawdust puff)
	_fire_gpu_dig_burst(x, y, z, fiery)
	var cnt: int = mini(10, maxi(3, roundi(float(n) * 0.6))) if fiery else 1
	for _i in range(cnt):
		var m := MeshInstance3D.new()
		m.mesh = _particle_geo
		if fiery:
			m.material_override = _fire_mat
		else:
			m.material_override = _clod_mat_b if randf() < 0.35 else _clod_mat_a
		var sc: float = (1.4 + randf() * 1.1) if fiery else (0.78 + randf() * 0.42)
		m.scale = Vector3(sc * 1.1, sc * 0.52, sc * 0.9)
		m.position = Vector3(x + (randf() - 0.5) * 0.14, y + 0.04, z + (randf() - 0.5) * 0.14)
		add_child(m)
		particles.append({
			"node": m,
			"vx": (randf() - 0.5) * (6.5 if fiery else 1.1),
			"vy": (2.4 if fiery else 1.25) + randf() * (4.5 if fiery else 0.7),
			"vz": (randf() - 0.5) * (6.5 if fiery else 1.1),
			"rx": (randf() - 0.5) * 6.0,
			"ry": (randf() - 0.5) * 6.0,
			"life": 0.58 if fiery else 0.42,
		})


# ---------------------------------------------------------------------------
#  AUTOMATIC MINI LOADER (haul bot pickup: 5 trips x 2.5t = 12.5t)
# ---------------------------------------------------------------------------
func _setup_haul_bot() -> void:
	haul_bot_node = Node3D.new()
	haul_bot_node.name = "HaulBot"
	haul_bot_node.visible = false
	add_child(haul_bot_node)
	var yellow: Material = _mat_painted_yellow
	var dark: Material = _mat_painted_dark
	var steel: Material = _mat_steel_bare
	var glass := _std(Color(0.07, 0.14, 0.2), 0.6, 0.1)
	var beac_m := _emissive(Color(1.0, 0.94, 0.54), Color(0.96, 0.62, 0.04), 1.5)
	for tz in [-0.95, 0.95]:
		_add_box(haul_bot_node, Vector3(2.55, 0.62, 0.52), Vector3(0.0, 0.31, tz), dark)
		for wx in [-0.92, 0.0, 0.92]:
			_add_cyl(haul_bot_node, 0.28, 0.28, 0.56, 12, Vector3(wx, 0.31, tz), steel, Vector3(PI * 0.5, 0.0, 0.0))
	_add_box(haul_bot_node, Vector3(2.2, 1.05, 1.5), Vector3(0.0, 0.98, 0.0), yellow)
	_add_box(haul_bot_node, Vector3(1.1, 0.95, 1.25), Vector3(-0.35, 1.85, 0.0), dark)
	_add_box(haul_bot_node, Vector3(0.95, 0.58, 1.3), Vector3(-0.32, 1.92, 0.0), glass)
	hb_beacon = _add_cyl(haul_bot_node, 0.16, 0.18, 0.28, 12, Vector3(-0.35, 2.48, 0.0), beac_m)
	hb_arm = _node(haul_bot_node, "ArmPivot", Vector3(0.75, 1.25, 0.0))
	_add_box(hb_arm, Vector3(1.95, 0.26, 0.32), Vector3(0.92, 0.05, -0.55), yellow)
	_add_box(hb_arm, Vector3(1.95, 0.26, 0.32), Vector3(0.92, 0.05, 0.55), yellow)
	hb_bucket = _node(hb_arm, "BucketPivot", Vector3(1.88, 0.05, 0.0))
	_add_box(hb_bucket, Vector3(0.16, 0.75, 1.55), Vector3(0.0, 0.12, 0.0), steel)
	_add_box(hb_bucket, Vector3(0.98, 0.14, 1.55), Vector3(0.45, -0.22, 0.0), steel)
	hb_sand = _add_cyl(hb_bucket, 0.02, 0.62, 0.72, 12, Vector3(0.45, 0.15, 0.0), _truck_mats["chip"])
	hb_sand.scale = Vector3(0.85, 0.85, 1.15)
	hb_sand.visible = false
	_add_blob_child(haul_bot_node, Vector2(3.8, 3.4), Vector3(0.0, 0.03, 0.0), 0.55)


# ---------------------------------------------------------------------------
#  PLAYER CAMERA + FIRST-PERSON VIEWMODEL (SubViewport layer)
# ---------------------------------------------------------------------------
func _setup_player() -> void:
	cam = Camera3D.new()
	cam.name = "PlayerCam"
	cam.fov = 66.0
	cam.near = 0.08
	cam.far = 900.0
	# First-person camera renders render layer 1 ONLY: world props live on layers 3 (1 | 2) so they
	# show up in the first-person view AND on the CCTV feeds, while the third-person WorkerAvatar lives
	# on layer 2 ONLY -> the player can never see inside their own avatar, every CCTV camera sees it.
	cam.cull_mask = 1
	add_child(cam)
	cam.current = true
	cam.position = player_pos
	cam.rotation = Vector3(pitch, yaw, 0.0)


func _setup_vm() -> void:
	vm_viewport = SubViewport.new()
	vm_viewport.name = "ViewModelViewport"
	vm_viewport.size = Vector2i(1920, 1080)
	vm_viewport.transparent_bg = true
	vm_viewport.own_world_3d = true
	vm_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vm_viewport.msaa_3d = Viewport.MSAA_2X
	vm_viewport.handle_input_locally = false
	vm_viewport.gui_disable_input = true
	add_child(vm_viewport)
	vm_root = Node3D.new()
	vm_root.name = "VMWorld"
	vm_viewport.add_child(vm_root)
	var vm_we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	# Bright clean viewmodel lighting matching the daytime warehouse: neutral soft ambient,
	# toned-down neutral key light + cool fill/rim so the shovel matches the factory naturally.
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.76, 0.82, 0.90)
	env.ambient_light_energy = 0.62
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.0
	env.tonemap_white = 6.0
	env.glow_enabled = true
	env.glow_intensity = 0.12
	env.glow_bloom = 0.03
	env.glow_hdr_threshold = 1.25
	vm_we.environment = env
	vm_root.add_child(vm_we)
	vm_cam = Camera3D.new()
	vm_cam.name = "VMCam"
	vm_cam.fov = 66.0
	vm_cam.near = 0.05
	vm_cam.far = 12.0
	vm_cam.current = true
	vm_root.add_child(vm_cam)
	var key := DirectionalLight3D.new()
	key.name = "VMKeyLight"
	key.light_color = Color(1.0, 0.95, 0.88)
	key.light_energy = 1.6
	key.rotation_degrees = Vector3(-38.0, 32.0, 0.0)
	vm_root.add_child(key)
	var fill := DirectionalLight3D.new()
	fill.name = "VMFillLight"
	fill.light_color = Color(0.52, 0.66, 0.95)
	fill.light_energy = 0.65
	fill.rotation_degrees = Vector3(-14.0, -125.0, 0.0)
	vm_root.add_child(fill)
	var rim := DirectionalLight3D.new()
	rim.name = "VMRimLight"
	rim.light_color = Color(0.68, 0.80, 1.0)
	rim.light_energy = 0.5
	rim.rotation_degrees = Vector3(24.0, 165.0, 0.0)
	vm_root.add_child(rim)
	vm_tool_pivot = _node(vm_cam, "ToolPivot", Vector3(0.46, -0.38, -0.74))
	vm_cont_pivot = _node(vm_cam, "ContPivot", Vector3(-0.42, -0.42, -0.76))
	_vm_tex_mat = _woodchip_mat(0.55, false, 1.65)
	_vm_rebuild_tool()
	_vm_rebuild_container()


func _vm_clear(node: Node3D) -> void:
	for c in node.get_children():
		node.remove_child(c)
		c.queue_free()


func _vm_rebuild_tool() -> void:
	_vm_clear(vm_tool_pivot)
	vm_spinners.clear()
	vm_act.clear()
	vm_vac_chips.clear()
	vm_vac_root = null
	vm_weapon_idx_built = _manual_weapon_index()
	var g: Node3D = _build_tool_model(vm_weapon_idx_built)
	vm_tool_pivot.add_child(g)


func _build_tool_model(w_idx: int) -> Node3D:
	var g := Node3D.new()
	g.name = "ToolModel"
	# Real CC0 PBR materials (object-space triplanar): scratched bare steel, wood grain handles, painted bodies
	var dark_metal: Material = _vm_mat_steel
	var chrome: Material = _vm_mat_steel_light
	var steel: Material = _vm_mat_steel_light
	var wood: Material = _vm_mat_wood
	var grip: Material = _vm_mat_grip
	if w_idx < 0:
		# basic curved construction shovel (기본 막삽, 1kg)
		_add_cyl(g, 0.026, 0.028, 0.78, 10, Vector3(0.0, 0.0, 0.04), wood, Vector3(PI * 0.5, 0.0, 0.0))
		_add_cyl(g, 0.032, 0.028, 0.16, 10, Vector3(0.0, 0.0, -0.34), dark_metal, Vector3(PI * 0.5, 0.0, 0.0))
		_add_box(g, Vector3(0.3, 0.024, 0.36), Vector3(0.0, -0.02, -0.54), steel)
		_add_box(g, Vector3(0.3, 0.05, 0.05), Vector3(0.0, 0.0, -0.72), chrome)
		_add_cyl(g, 0.03, 0.03, 0.14, 8, Vector3(0.0, 0.03, 0.44), grip, Vector3(PI * 0.5, 0.0, 0.0))
		return g
	var w: Dictionary = WEAPONS[clampi(w_idx, 0, WEAPONS.size() - 1)]
	var body_mat: Material = _vm_mat_painted_yellow
	if w_idx == 1:
		body_mat = _vm_mat_painted_yellow
	if w_idx == 0:
		_add_cyl(g, 0.028, 0.03, 0.8, 10, Vector3(0.0, 0.0, 0.04), wood, Vector3(PI * 0.5, 0.0, 0.0))
		_add_cyl(g, 0.034, 0.03, 0.16, 10, Vector3(0.0, 0.0, -0.34), dark_metal, Vector3(PI * 0.5, 0.0, 0.0))
		_add_box(g, Vector3(0.3, 0.024, 0.36), Vector3(0.0, -0.02, -0.54), steel)
		_add_box(g, Vector3(0.024, 0.055, 0.36), Vector3(-0.145, 0.01, -0.54), steel)
		_add_box(g, Vector3(0.024, 0.055, 0.36), Vector3(0.145, 0.01, -0.54), steel)
		_add_box(g, Vector3(0.31, 0.06, 0.024), Vector3(0.0, 0.01, -0.37), dark_metal)
		_add_box(g, Vector3(0.02, 0.04, 0.03), Vector3(0.0, 0.03, -0.2), chrome)
	elif w_idx == 1:
		# 🪏 와이드 우드칩 푸셔 — wooden/steel handle + wide horizontal pusher blade (25 kg, realistic)
		_add_cyl(g, 0.03, 0.034, 0.5, 10, Vector3(0.0, 0.0, 0.10), wood, Vector3(PI * 0.5, 0.0, 0.0))
		_add_cyl(g, 0.022, 0.022, 0.26, 8, Vector3(0.0, 0.0, 0.36), dark_metal, Vector3(0.0, 0.0, PI * 0.5))
		_add_cyl(g, 0.026, 0.028, 0.14, 10, Vector3(0.0, 0.0, -0.12), dark_metal, Vector3(PI * 0.5, 0.0, 0.0))
		_add_box(g, Vector3(0.62, 0.05, 0.30), Vector3(0.0, -0.02, -0.34), chrome)
		_add_box(g, Vector3(0.64, 0.16, 0.03), Vector3(0.0, 0.0, -0.50), chrome)
		_add_box(g, Vector3(0.20, 0.12, 0.05), Vector3(0.0, 0.01, -0.18), body_mat)
		for bx in [-0.22, 0.22]:
			_add_box(g, Vector3(0.025, 0.13, 0.26), Vector3(bx, 0.0, -0.34), chrome)
	elif w_idx == 2:
		# 🌀 공기 흡입기 — 산업용 진공 흡입기(코리게이트 호스 + 플레어 강철 노즐 + 압력계)
		return _build_vacuum_tool(g)
	elif w_idx == 3:
		# ⛏ 휠보풍 무한궤도 미니 굴착기
		return _build_excavator_tool(g, false)
	elif w_idx == 4:
		# 🦾 휠보풍 무한궤도 우드그랩 집게 굴착기
		return _build_excavator_tool(g, true)
	else:
		# 🚜 대형 타이어 4짝 휠로더
		return _build_wheel_loader_tool(g)
	return g


func _vm_mats() -> Dictionary:
	if not _vm_heavy_mats.is_empty():
		return _vm_heavy_mats
	var m: Dictionary = {}
	m["volvo"] = _painted(Color(0.85, 0.61, 0.09), 0.20, 0.40, 8.0, false)
	m["volvo_dk"] = _painted(Color(0.68, 0.47, 0.06), 0.24, 0.46, 8.0, false)
	m["char"] = _painted(Color(0.085, 0.095, 0.11), 0.42, 0.46, 8.0, false)
	m["gunmetal"] = _painted(Color(0.20, 0.22, 0.25), 0.50, 0.42, 8.0, false)
	m["steel"] = _vm_mat_steel_light
	m["dark_steel"] = _vm_mat_steel
	m["chrome"] = _pbr_tex(TEX_STEEL_A, TEX_STEEL_N, TEX_STEEL_R, Vector3(10.0, 10.0, 10.0), false, Color(1.12, 1.15, 1.20), 0.90, 0.8)
	m["glass"] = _std(Color(0.025, 0.05, 0.075), 0.60, 0.06)
	m["tire"] = _vm_mat_tire
	m["black"] = _vm_mat_grip
	m["white"] = _vm_mat_painted_steel
	m["blue"] = _vm_mat_painted_blue
	m["yellow"] = _vm_mat_painted_yellow
	m["alu"] = _pbr_tex(TEX_STEEL_A, TEX_STEEL_N, TEX_STEEL_R, Vector3(9.0, 9.0, 9.0), false, Color(1.0, 1.03, 1.08), 0.72, 0.9)
	m["lamp_w"] = _emissive(Color(1.0, 0.97, 0.9), Color(1.0, 0.95, 0.85), 1.8)
	m["lamp_a"] = _emissive(Color(1.0, 0.55, 0.08), Color(1.0, 0.48, 0.05), 1.6)
	m["lamp_r"] = _emissive(Color(0.85, 0.08, 0.06), Color(1.0, 0.08, 0.05), 1.4)
	m["gauge_w"] = _std(Color(0.92, 0.93, 0.90), 0.0, 0.45)
	_vm_heavy_mats = m
	return m


func _vm_seg(parent: Node3D, p0: Vector3, p1: Vector3, r: float, mat: Material, segs: int = 10) -> MeshInstance3D:
	var d: Vector3 = p1 - p0
	var l: float = d.length()
	var mi := _add_cyl(parent, r, r, l, segs, (p0 + p1) * 0.5, mat)
	if l > 0.0001:
		mi.quaternion = Quaternion(Vector3.UP, d / l)
	return mi


func _vm_ring(parent: Node3D, pos: Vector3, dir: Vector3, inner_r: float, outer_r: float, mat: Material) -> MeshInstance3D:
	var mi := _add_torus(parent, inner_r, outer_r, pos, mat, Vector3.ZERO, 14, 8)
	if dir.length() > 0.0001:
		mi.quaternion = Quaternion(Vector3.UP, dir.normalized())
	return mi


func _vm_crawler_track(parent: Node3D, tx: float, z0: float, z1: float, t_h: float, t_w: float, m: Dictionary, guard: bool, nm: String) -> Node3D:
	# Streamlined crawler track (무한궤도): ONE merged wrapped track band ArrayMesh (solid loop with
	# spaced grouser cleats + rubber pads) plus a faceted drive sprocket, front idler, two bottom
	# rollers, frame beam and guard plate -> 9 draw calls per track (was ~60 loose shoe boxes).
	var tire_m: Material = m["tire"]
	var gun_m: Material = m["gunmetal"]
	var steel_m: Material = m["dark_steel"]
	var yel_m: Material = m["volvo"]
	var R: float = t_h * 0.5
	var zc0: float = z0 + R
	var zc1: float = z1 - R
	var root := _node(parent, nm, Vector3(tx, 0.0, 0.0))
	_add_crawler_track_band(root, z0, z1, t_h, t_w, maxf(0.010, t_h * 0.085), gun_m, tire_m, "TrackBand")
	_add_cyl(root, R * 0.72, R * 0.72, t_w * 0.84, 8, Vector3(0.0, R, zc1), gun_m, Vector3(0.0, 0.0, PI * 0.5))
	_add_cyl(root, R * 0.30, R * 0.30, t_w * 0.98, 10, Vector3(0.0, R, zc1), steel_m, Vector3(0.0, 0.0, PI * 0.5))
	_add_cyl(root, R * 0.70, R * 0.70, t_w * 0.84, 12, Vector3(0.0, R, zc0), gun_m, Vector3(0.0, 0.0, PI * 0.5))
	_add_cyl(root, R * 0.30, R * 0.30, t_w * 0.98, 10, Vector3(0.0, R, zc0), steel_m, Vector3(0.0, 0.0, PI * 0.5))
	for ri in range(2):
		var rz: float = lerpf(zc0 + R * 0.50, zc1 - R * 0.50, float(ri))
		_add_cyl(root, R * 0.36, R * 0.36, t_w * 0.86, 10, Vector3(0.0, R * 0.42, rz), steel_m, Vector3(0.0, 0.0, PI * 0.5))
	_add_box(root, Vector3(t_w * 0.60, R * 0.56, (zc1 - zc0) + R * 0.5), Vector3(0.0, R * 0.86, (zc0 + zc1) * 0.5), gun_m)
	if guard:
		_add_box(root, Vector3(t_w * 1.10, 0.016, (zc1 - zc0) * 0.88), Vector3(0.0, t_h + 0.026, (zc0 + zc1) * 0.5), yel_m)
	for c in root.get_children():
		if c is MeshInstance3D:
			(c as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return root


func _vm_grapple_jaw(jaw: Node3D, side: float, m: Dictionary) -> void:
	# Curved articulated steel wood-grab shell (side -1 = left jaw curving inward to +X, +1 = right jaw).
	var gun: Material = m["gunmetal"]
	var dk: Material = m["dark_steel"]
	var chr_m: Material = m["chrome"]
	var sgn: float = -side
	_add_cyl(jaw, 0.012, 0.012, 0.050, 10, Vector3.ZERO, dk, Vector3(0.0, 0.0, PI * 0.5))
	_add_box(jaw, Vector3(0.022, 0.072, 0.050), Vector3(sgn * 0.004, -0.036, 0.0), gun, Vector3(0.0, 0.0, sgn * 0.10))
	_add_box(jaw, Vector3(0.022, 0.062, 0.052), Vector3(sgn * 0.018, -0.090, 0.0), gun, Vector3(0.0, 0.0, sgn * 0.52))
	_add_box(jaw, Vector3(0.020, 0.050, 0.052), Vector3(sgn * 0.044, -0.120, 0.0), gun, Vector3(0.0, 0.0, sgn * 1.12))
	_add_box(jaw, Vector3(0.016, 0.030, 0.046), Vector3(sgn * 0.063, -0.126, 0.0), chr_m, Vector3(0.0, 0.0, sgn * 1.50))
	_add_cyl(jaw, 0.007, 0.007, 0.055, 8, Vector3(sgn * 0.020, -0.022, 0.034), chr_m, Vector3(0.0, 0.0, sgn * 0.9))


func _build_vacuum_tool(g: Node3D) -> Node3D:
	# 🌀 Industrial vacuum suction nozzle unit: matte dark-gray turbine canister with safety-yellow band,
	# cooling fins, aluminum carry grip, pressure gauge collar, ribbed flexible corrugated hose and a
	# brushed steel flared nozzle head that pulls woodchip particles INTO its mouth.
	var m: Dictionary = _vm_mats()
	var char_m: Material = m["char"]
	var yellow_m: Material = m["yellow"]
	var steel_m: Material = m["steel"]
	var chrome_m: Material = m["chrome"]
	var alu_m: Material = m["alu"]
	var blk_m: Material = m["black"]
	var gdw: Material = m["gauge_w"]
	# --- turbine canister body (lower right)
	var can := _node(g, "VacCanister", Vector3(0.17, -0.11, 0.03))
	_add_cyl(can, 0.105, 0.105, 0.30, 22, Vector3.ZERO, char_m, Vector3(PI * 0.5, 0.0, 0.0))
	_add_cyl(can, 0.113, 0.113, 0.05, 22, Vector3(0.0, 0.0, 0.165), blk_m, Vector3(PI * 0.5, 0.0, 0.0))
	_add_cyl(can, 0.109, 0.109, 0.04, 22, Vector3(0.0, 0.0, -0.10), yellow_m, Vector3(PI * 0.5, 0.0, 0.0))
	_add_cyl(can, 0.085, 0.108, 0.055, 22, Vector3(0.0, 0.0, -0.175), char_m, Vector3(PI * 0.5, 0.0, 0.0))
	for fi in range(10):
		var fa: float = float(fi) * TAU / 10.0
		_add_box(can, Vector3(0.018, 0.042, 0.21), Vector3(cos(fa) * 0.108, sin(fa) * 0.108, 0.03), char_m, Vector3(0.0, 0.0, fa))
	_add_box(can, Vector3(0.05, 0.028, 0.24), Vector3(0.0, 0.148, 0.0), alu_m)
	_add_cyl(can, 0.021, 0.021, 0.20, 12, Vector3(0.0, 0.185, 0.0), blk_m, Vector3(PI * 0.5, 0.0, 0.0))
	for hz in [-0.11, 0.11]:
		_add_cyl(can, 0.018, 0.018, 0.075, 10, Vector3(0.0, 0.165, hz), alu_m)
	# pressure gauge collar at the hose outlet + dial face with chrome bezel and needle
	_add_cyl(can, 0.116, 0.116, 0.075, 22, Vector3(0.0, 0.0, -0.135), steel_m, Vector3(PI * 0.5, 0.0, 0.0))
	_add_cyl(can, 0.062, 0.062, 0.035, 16, Vector3(0.0, 0.122, -0.135), steel_m)
	_add_cyl(can, 0.052, 0.052, 0.05, 16, Vector3(0.0, 0.126, -0.135), chrome_m)
	_add_cyl(can, 0.043, 0.043, 0.054, 16, Vector3(0.0, 0.128, -0.135), gdw)
	_add_box(can, Vector3(0.006, 0.007, 0.034), Vector3(0.0, 0.156, -0.128), blk_m, Vector3(0.0, 0.6, 0.0))
	# aluminum pistol grip + trigger behind the canister
	var handle := _node(g, "VacHandle", Vector3(0.31, -0.17, -0.10))
	_vm_seg(handle, Vector3(0.0, 0.05, 0.0), Vector3(0.0, 0.02, -0.22), 0.024, alu_m)
	_vm_seg(handle, Vector3(0.0, 0.02, -0.22), Vector3(0.0, -0.04, -0.30), 0.026, blk_m)
	_add_box(handle, Vector3(0.035, 0.022, 0.07), Vector3(0.0, 0.027, -0.10), yellow_m)
	_add_box(handle, Vector3(0.015, 0.018, 0.09), Vector3(0.0, 0.046, -0.10), blk_m, Vector3(0.18, 0.0, 0.0))
	# --- ribbed flexible corrugated suction hose (canister collar -> flared nozzle)
	var p0 := Vector3(0.17, -0.11, -0.175)
	var p1 := Vector3(0.13, -0.17, -0.44)
	var p2 := Vector3(-0.14, -0.015, -0.64)
	var hose_n: int = 15
	var prev: Vector3 = p0
	for i in range(hose_n):
		var t: float = float(i + 1) / float(hose_n)
		var q: Vector3 = p0.lerp(p1, t).lerp(p1.lerp(p2, t), t)
		_vm_seg(g, prev, q, 0.028, char_m, 12)
		_vm_ring(g, (prev + q) * 0.5, q - prev, 0.029, 0.044, steel_m)
		prev = q
	# --- brushed steel flared nozzle head with chrome lip, inner bore and guard bars
	var dir: Vector3 = (p2 - p1).normalized()
	var nozzle := _node(g, "VacNozzle", p2)
	nozzle.quaternion = Quaternion(Vector3.UP, dir)
	_add_cyl(nozzle, 0.032, 0.040, 0.058, 16, Vector3(0.0, 0.022, 0.0), char_m)
	_add_cyl(nozzle, 0.030, 0.080, 0.118, 22, Vector3(0.0, 0.106, 0.0), steel_m)
	_add_torus(nozzle, 0.070, 0.094, Vector3(0.0, 0.164, 0.0), chrome_m, Vector3.ZERO, 22, 8)
	_add_cyl(nozzle, 0.074, 0.074, 0.012, 20, Vector3(0.0, 0.160, 0.0), blk_m)
	for gi2 in range(4):
		_add_box(nozzle, Vector3(0.012, 0.012, 0.12), Vector3(-0.036 + float(gi2) * 0.024, 0.168, 0.0), chrome_m)
	_add_torus(nozzle, 0.072, 0.086, Vector3(0.0, 0.055, 0.0), yellow_m, Vector3.ZERO, 22, 8)
	vm_act["vac_nozzle"] = nozzle
	vm_act["vac_base_rot"] = nozzle.rotation
	# --- subtle woodchip stream pulled INTO the nozzle mouth
	var chips_root := _node(nozzle, "SuctionStream", Vector3(0.0, 0.185, 0.0))
	var chip_mesh: Mesh = _box_mesh(Vector3(0.026, 0.011, 0.017))
	vm_vac_chips.clear()
	for ci in range(14):
		var cm := MeshInstance3D.new()
		cm.name = "VacChip%d" % ci
		cm.mesh = chip_mesh
		cm.material_override = _vm_tex_mat
		cm.visible = false
		chips_root.add_child(cm)
		vm_vac_chips.append({"node": cm, "ang": randf() * TAU, "rad": 0.035 + randf() * 0.075, "off": randf(), "spd": 0.85 + randf() * 0.55, "len": 0.26 + randf() * 0.16, "spin": 3.0 + randf() * 5.0})
	vm_vac_root = chips_root
	return g


func _build_excavator_tool(g: Node3D, grapple: bool) -> Node3D:
	# ⛏ Volvo-style crawler mini excavator (grapple=false) / 🦾 Volvo-style crawler wood-grab grapple
	# excavator (grapple=true): twin tracked undercarriage, warm amber-yellow body, charcoal lower trim &
	# counterweight, tinted glass cab with ROPS pillar frame, beacon, mirrors, exhaust, articulated boom /
	# stick / chrome hydraulic cylinders and a curved digging bucket or rotating twin-claw wood grab.
	var m: Dictionary = _vm_mats()
	var yel: Material = m["volvo"]
	var ydk: Material = m["volvo_dk"]
	var ch: Material = m["char"]
	var gun: Material = m["gunmetal"]
	var dk: Material = m["dark_steel"]
	var chr_m: Material = m["chrome"]
	var gl: Material = m["glass"]
	var blk: Material = m["black"]
	var lw: Material = m["lamp_w"]
	var la: Material = m["lamp_a"]
	var root := _node(g, "ExcavatorRoot", Vector3(0.26, -0.56, -0.63))
	root.rotation.y = -2.34
	if grapple:
		root.scale = Vector3(1.12, 1.12, 1.12)
	# --- crawler tracks (NO wheels look: steel shoes around rounded loops + sprocket/idler/rollers)
	var th: float = 0.152 if grapple else 0.14
	var tl0: float = -0.245 if grapple else -0.225
	var tl1: float = 0.245 if grapple else 0.225
	var tw: float = 0.086 if grapple else 0.075
	var tx: float = 0.147 if grapple else 0.136
	_vm_crawler_track(root, -tx, tl0, tl1, th, tw, m, grapple, "TrackL")
	_vm_crawler_track(root, tx, tl0, tl1, th, tw, m, grapple, "TrackR")
	_add_box(root, Vector3(tx * 2.0 - 0.02, 0.055, 0.30), Vector3(0.0, th * 0.62, 0.0), gun)
	_add_box(root, Vector3(tx * 2.0 + tw, 0.038, 0.055), Vector3(0.0, th * 0.55, -0.15), ch)
	_add_box(root, Vector3(tx * 2.0 + tw, 0.038, 0.055), Vector3(0.0, th * 0.55, 0.15), ch)
	# front dozer blade
	var blw: float = 0.46 if grapple else 0.40
	_add_box(root, Vector3(blw, 0.09, 0.024), Vector3(0.0, 0.066, 0.332 if not grapple else 0.37), yel)
	_add_box(root, Vector3(blw + 0.012, 0.024, 0.032), Vector3(0.0, 0.026, 0.342 if not grapple else 0.382), dk)
	for sx in [-0.10, 0.10]:
		_add_box(root, Vector3(0.03, 0.032, 0.13), Vector3(sx, 0.076, 0.262 if not grapple else 0.30), ch)
	# --- slew ring + upper structure
	_add_cyl(root, 0.105, 0.105, 0.048, 20, Vector3(0.0, th + 0.024, -0.01), gun)
	var up_y: float = th + 0.048
	var hw: float = 0.34 if grapple else 0.30
	var hl: float = 0.39 if grapple else 0.34
	var hh: float = 0.168 if grapple else 0.145
	_add_box(root, Vector3(hw, hh, hl), Vector3(0.0, up_y + hh * 0.5, -0.03), yel)
	_add_cyl(root, hh * 0.62, hh * 0.62, hw * 0.96, 20, Vector3(0.0, up_y + hh * 0.42, -0.03 - hl * 0.5), yel, Vector3(0.0, 0.0, PI * 0.5))
	_add_box(root, Vector3(hw + 0.02, hh * 0.34, hl * 0.94), Vector3(0.0, up_y + hh * 0.19, -0.05), ch)
	_add_box(root, Vector3(hw + 0.014, 0.022, 0.09), Vector3(0.0, up_y + hh * 0.86, -0.03 - hl * 0.40), ydk)
	# engine cover louvers
	for li in range(4):
		_add_box(root, Vector3(hw * 0.5, 0.012, 0.02), Vector3(hw * 0.18, up_y + hh + 0.004, -0.06 - float(li) * 0.032), ch)
	# exhaust stack + air pre-cleaner
	_add_cyl(root, 0.018, 0.021, 0.14, 12, Vector3(hw * 0.30, up_y + hh + 0.07, -0.14), gun)
	_add_cyl(root, 0.023, 0.023, 0.03, 12, Vector3(hw * 0.30, up_y + hh + 0.15, -0.14), chr_m)
	_add_cyl(root, 0.016, 0.016, 0.06, 10, Vector3(hw * 0.30, up_y + hh + 0.173, -0.146), chr_m, Vector3(-0.55, 0.0, 0.0))
	_add_cyl(root, 0.020, 0.027, 0.075, 12, Vector3(-hw * 0.34, up_y + hh + 0.038, -0.15), ch)
	# --- tinted glass cab with ROPS pillar frame, roof, beacon, work lights, side mirror
	var cab_x: float = -hw * 0.24
	var cab_w: float = 0.168 if grapple else 0.148
	var cab_h: float = 0.205 if grapple else 0.185
	var cab_l: float = 0.235 if grapple else 0.208
	var cab_z: float = 0.035
	var cab_base: float = up_y + hh
	_add_box(root, Vector3(cab_w, cab_h, cab_l), Vector3(cab_x, cab_base + cab_h * 0.5, cab_z), gl)
	for px in [-1.0, 1.0]:
		for pz in [-1.0, 1.0]:
			_add_box(root, Vector3(0.014, cab_h + 0.02, 0.014), Vector3(cab_x + px * (cab_w * 0.5), cab_base + cab_h * 0.5, cab_z + pz * (cab_l * 0.5)), ch)
	_add_box(root, Vector3(cab_w + 0.022, 0.02, cab_l + 0.024), Vector3(cab_x, cab_base + cab_h + 0.008, cab_z), yel)
	_add_box(root, Vector3(cab_w + 0.024, 0.016, cab_l + 0.026), Vector3(cab_x, cab_base + 0.006, cab_z), ydk)
	_add_box(root, Vector3(0.012, cab_h, 0.014), Vector3(cab_x + cab_w * 0.5 + 0.002, cab_base + cab_h * 0.5, cab_z + 0.02), ch)
	_add_box(root, Vector3(0.012, cab_h, 0.014), Vector3(cab_x - cab_w * 0.5 - 0.002, cab_base + cab_h * 0.5, cab_z + 0.02), ch)
	_add_cyl(root, 0.016, 0.019, 0.032, 12, Vector3(cab_x + 0.02, cab_base + cab_h + 0.034, cab_z - 0.02), la)
	for wx in [-0.042, 0.048]:
		_add_box(root, Vector3(0.030, 0.018, 0.02), Vector3(cab_x + wx, cab_base + cab_h + 0.02, cab_z + cab_l * 0.5 + 0.008), blk)
		_add_quad(root, 0.022, 0.012, Vector3(cab_x + wx, cab_base + cab_h + 0.02, cab_z + cab_l * 0.5 + 0.019), lw)
	_add_cyl(root, 0.005, 0.005, 0.05, 8, Vector3(cab_x + cab_w * 0.5 + 0.028, cab_base + cab_h * 0.72, cab_z + cab_l * 0.48), ch, Vector3(0.0, 0.0, PI * 0.5))
	_add_box(root, Vector3(0.008, 0.036, 0.022), Vector3(cab_x + cab_w * 0.5 + 0.056, cab_base + cab_h * 0.72, cab_z + cab_l * 0.48), ch)
	# --- articulated boom
	var boom_p := _node(root, "BoomPivot", Vector3(hw * 0.14, up_y + hh * 0.78, 0.10))
	var boom_len: float = 0.21 if grapple else 0.235
	_add_box(boom_p, Vector3(0.052, 0.066, boom_len), Vector3(0.0, 0.0, boom_len * 0.5), yel)
	_add_box(boom_p, Vector3(0.058, 0.072, 0.05), Vector3(0.0, 0.0, 0.02), ch)
	_add_box(boom_p, Vector3(0.050, 0.060, 0.078), Vector3(0.0, -0.020, boom_len - 0.010), yel, Vector3(0.30, 0.0, 0.0))
	_add_box(boom_p, Vector3(0.056, 0.042, 0.042), Vector3(0.0, -0.044, boom_len + 0.014), ch)
	_add_cyl(boom_p, 0.017, 0.017, 0.064, 12, Vector3(0.0, 0.0, 0.0), dk, Vector3(0.0, 0.0, PI * 0.5))
	# chrome hydraulic cylinders along the boom
	_add_cyl(boom_p, 0.017, 0.017, boom_len * 0.50, 12, Vector3(0.0, -0.050, boom_len * 0.27), gun, Vector3(PI * 0.5, 0.0, 0.0))
	_add_cyl(boom_p, 0.0085, 0.0085, boom_len * 0.44, 10, Vector3(0.0, -0.050, boom_len * 0.73), chr_m, Vector3(PI * 0.5, 0.0, 0.0))
	for bx in [-0.042, 0.042]:
		_add_cyl(boom_p, 0.013, 0.013, 0.085, 10, Vector3(bx, -0.036, 0.045), gun, Vector3(PI * 0.5 + 0.25, 0.0, 0.0))
		_add_cyl(boom_p, 0.007, 0.007, 0.076, 8, Vector3(bx, -0.023, 0.118), chr_m, Vector3(PI * 0.5 + 0.25, 0.0, 0.0))
	# --- stick
	var stick_p := _node(boom_p, "StickPivot", Vector3(0.0, -0.055, boom_len + 0.022))
	var stick_len: float = 0.14 if grapple else 0.165
	_add_box(stick_p, Vector3(0.040, 0.048, stick_len), Vector3(0.0, 0.0, stick_len * 0.42), yel)
	_add_box(stick_p, Vector3(0.045, 0.052, 0.032), Vector3(0.0, 0.0, 0.02), ch)
	_add_cyl(stick_p, 0.015, 0.015, 0.054, 12, Vector3(0.0, 0.0, 0.0), dk, Vector3(0.0, 0.0, PI * 0.5))
	_add_cyl(stick_p, 0.013, 0.013, stick_len * 0.60, 12, Vector3(0.0, 0.036, stick_len * 0.12), gun, Vector3(PI * 0.5, 0.0, 0.0))
	_add_cyl(stick_p, 0.007, 0.007, stick_len * 0.44, 10, Vector3(0.0, 0.036, stick_len * 0.60), chr_m, Vector3(PI * 0.5, 0.0, 0.0))
	var tip := _node(stick_p, "EndPivot", Vector3(0.0, 0.0, stick_len * 0.84))
	if not grapple:
		# curved steel digging bucket with side plates, cutting edge & 5 teeth
		_add_box(tip, Vector3(0.145, 0.095, 0.016), Vector3(0.0, -0.038, 0.004), yel, Vector3(-0.30, 0.0, 0.0))
		_add_box(tip, Vector3(0.145, 0.016, 0.085), Vector3(0.0, -0.090, 0.040), gun, Vector3(0.10, 0.0, 0.0))
		_add_box(tip, Vector3(0.145, 0.018, 0.060), Vector3(0.0, -0.062, 0.086), gun, Vector3(0.55, 0.0, 0.0))
		for sx in [-0.070, 0.070]:
			_add_box(tip, Vector3(0.012, 0.092, 0.085), Vector3(sx, -0.062, 0.042), yel, Vector3(-0.2, 0.0, 0.0))
		_add_box(tip, Vector3(0.152, 0.014, 0.022), Vector3(0.0, -0.104, 0.105), chr_m)
		for ti2 in range(5):
			_add_box(tip, Vector3(0.018, 0.012, 0.036), Vector3(-0.056 + float(ti2) * 0.028, -0.108, 0.128), chr_m, Vector3(0.12, 0.0, 0.0))
		_add_cyl(tip, 0.014, 0.014, 0.052, 12, Vector3(0.0, 0.0, 0.0), dk, Vector3(0.0, 0.0, PI * 0.5))
		_add_cyl(tip, 0.011, 0.011, 0.07, 10, Vector3(0.0, -0.012, -0.035), gun, Vector3(0.85, 0.0, 0.0))
		_add_cyl(tip, 0.006, 0.006, 0.05, 8, Vector3(0.0, -0.038, -0.022), chr_m, Vector3(0.85, 0.0, 0.0))
		vm_act["bucket"] = tip
	else:
		# rotating hydraulic wood-grab: rotator collar + twin curved steel claws
		_add_cyl(tip, 0.026, 0.030, 0.055, 14, Vector3(0.0, -0.030, 0.0), ch)
		var rot := _node(tip, "GrappleRotator", Vector3(0.0, -0.066, 0.0))
		_add_cyl(rot, 0.032, 0.032, 0.04, 14, Vector3.ZERO, gun)
		_add_torus(rot, 0.026, 0.041, Vector3(0.0, 0.018, 0.0), chr_m, Vector3.ZERO, 14, 6)
		_add_box(rot, Vector3(0.124, 0.038, 0.072), Vector3(0.0, -0.036, 0.0), gun)
		_add_box(rot, Vector3(0.134, 0.022, 0.078), Vector3(0.0, -0.016, 0.0), ydk)
		for sx in [-0.030, 0.030]:
			_add_cyl(rot, 0.011, 0.011, 0.08, 10, Vector3(sx, -0.052, 0.046), gun, Vector3(PI * 0.5, 0.0, 0.0))
			_add_cyl(rot, 0.006, 0.006, 0.06, 8, Vector3(sx, -0.068, 0.020), chr_m, Vector3(PI * 0.5 - 0.5, 0.0, 0.0))
		vm_act["rotator"] = rot
		var jl := _node(rot, "JawL", Vector3(-0.052, -0.056, 0.0))
		var jr := _node(rot, "JawR", Vector3(0.052, -0.056, 0.0))
		_vm_grapple_jaw(jl, -1.0, m)
		_vm_grapple_jaw(jr, 1.0, m)
		vm_act["jaw_l"] = jl
		vm_act["jaw_r"] = jr
	vm_act["boom"] = boom_p
	vm_act["stick"] = stick_p
	# rest pose: boom raised forward, stick angled down, bucket curled under / grapple hanging
	boom_p.rotation = Vector3(-0.60 if not grapple else -0.46, 0.0, 0.0)
	stick_p.rotation = Vector3(0.98 if not grapple else 0.72, 0.0, 0.0)
	tip.rotation = Vector3(-0.50 if not grapple else -0.26, 0.0, 0.0)
	if grapple:
		(vm_act["jaw_l"] as Node3D).rotation.z = -0.42
		(vm_act["jaw_r"] as Node3D).rotation.z = 0.42
	vm_act["boom_rest"] = boom_p.rotation
	vm_act["stick_rest"] = stick_p.rotation
	vm_act["bucket_rest"] = tip.rotation
	return g


func _build_wheel_loader_tool(g: Node3D) -> Node3D:
	# 🚜 Heavy wheel loader — 4 giant heavy-duty rubber tires with deep tread rings, white steel rims &
	# hubs (NO tracks), articulated front/rear chassis, glass operator cab, rear engine hood with cooling
	# louver grille, beacon & headlights, twin hydraulic lift arms and a wide curved steel bucket.
	var m: Dictionary = _vm_mats()
	var yel: Material = m["volvo"]
	var ydk: Material = m["volvo_dk"]
	var ch: Material = m["char"]
	var gun: Material = m["gunmetal"]
	var dk: Material = m["dark_steel"]
	var chr_m: Material = m["chrome"]
	var gl: Material = m["glass"]
	var blk: Material = m["black"]
	var tire_m: Material = m["tire"]
	var white_m: Material = m["white"]
	var steel_m: Material = m["steel"]
	var lw: Material = m["lamp_w"]
	var la: Material = m["lamp_a"]
	var root := _node(g, "LoaderRoot", Vector3(0.25, -0.56, -0.64))
	root.rotation.y = -2.34
	root.scale = Vector3(1.08, 1.08, 1.08)
	var wr: float = 0.118
	var ww: float = 0.078
	var fz: float = 0.185
	var rz: float = -0.185
	var wx: float = 0.155
	var wheels: Array = []
	for side in [-1.0, 1.0]:
		for az in [fz, rz]:
			var wg := _node(root, ("WheelF" if az == fz else "WheelR") + ("L" if side < 0.0 else "R"), Vector3(side * wx, wr, az))
			_add_cyl(wg, wr - 0.004, wr - 0.004, ww, 22, Vector3.ZERO, tire_m, Vector3(0.0, 0.0, PI * 0.5))
			_add_torus(wg, wr * 0.54, wr, Vector3.ZERO, tire_m, Vector3(0.0, 0.0, PI * 0.5), 22, 8)
			for li in range(16):
				var ang: float = float(li) * TAU / 16.0
				_add_box(wg, Vector3(ww * 0.94, 0.016, 0.030), Vector3(0.0, cos(ang) * (wr - 0.004), sin(ang) * (wr - 0.004)), tire_m, Vector3(ang, 0.0, 0.0))
			_add_cyl(wg, wr * 0.56, wr * 0.56, ww * 1.04, 18, Vector3.ZERO, white_m, Vector3(0.0, 0.0, PI * 0.5))
			var fx: float = side * (ww * 0.54)
			_add_cyl(wg, wr * 0.24, wr * 0.28, 0.03, 14, Vector3(fx, 0.0, 0.0), gun, Vector3(0.0, 0.0, PI * 0.5))
			_add_cyl(wg, wr * 0.11, wr * 0.13, 0.04, 12, Vector3(fx + side * 0.012, 0.0, 0.0), blk, Vector3(0.0, 0.0, PI * 0.5))
			for bi in range(8):
				var ba2: float = float(bi) * TAU / 8.0
				_add_cyl(wg, 0.007, 0.007, 0.02, 6, Vector3(fx, sin(ba2) * wr * 0.38, cos(ba2) * wr * 0.38), dk, Vector3(0.0, 0.0, PI * 0.5))
			wheels.append(wg)
		# yellow fender arcs over the giant tires
		for az2 in [fz, rz]:
			for fi2 in range(5):
				var fa2: float = -0.95 + float(fi2) * 0.475
				_add_box(root, Vector3(ww * 1.22, 0.014, 0.072), Vector3(side * wx, wr + cos(fa2) * (wr * 1.10), az2 + sin(fa2) * (wr * 1.10)), yel, Vector3(fa2, 0.0, 0.0))
	# --- axles + articulation joint + front / rear frames
	_add_cyl(root, 0.026, 0.026, wx * 2.0, 12, Vector3(0.0, wr, fz), ch, Vector3(0.0, 0.0, PI * 0.5))
	_add_cyl(root, 0.026, 0.026, wx * 2.0, 12, Vector3(0.0, wr, rz), ch, Vector3(0.0, 0.0, PI * 0.5))
	_add_sphere(root, 0.036, Vector3(0.0, wr, fz), gun, 12)
	_add_sphere(root, 0.036, Vector3(0.0, wr, rz), gun, 12)
	_add_cyl(root, 0.036, 0.036, 0.105, 16, Vector3(0.0, wr + 0.045, 0.0), gun)
	_add_cyl(root, 0.018, 0.018, 0.12, 12, Vector3(0.0, wr + 0.045, 0.0), chr_m)
	_add_box(root, Vector3(0.055, 0.06, 0.14), Vector3(0.0, wr + 0.02, 0.0), ch, Vector3(0.20, 0.0, 0.0))
	# front chassis frame + rear engine frame
	_add_box(root, Vector3(0.17, 0.075, 0.22), Vector3(0.0, wr + 0.02, 0.095), ch)
	_add_box(root, Vector3(0.235, 0.115, 0.27), Vector3(0.0, wr + 0.085, -0.075), yel)
	_add_cyl(root, 0.076, 0.076, 0.222, 18, Vector3(0.0, wr + 0.092, -0.215), yel, Vector3(0.0, 0.0, PI * 0.5))
	_add_box(root, Vector3(0.244, 0.085, 0.055), Vector3(0.0, wr + 0.058, -0.248), ch)
	# rear cooling louver grille (slats on the hood rear face) + top vents
	_add_box(root, Vector3(0.15, 0.082, 0.014), Vector3(0.0, wr + 0.10, -0.252), ch)
	for gi3 in range(4):
		_add_box(root, Vector3(0.135, 0.008, 0.02), Vector3(0.0, wr + 0.072 + float(gi3) * 0.019, -0.258), steel_m)
	for gi4 in range(4):
		_add_box(root, Vector3(0.13, 0.010, 0.02), Vector3(0.0, wr + 0.148, -0.075 - float(gi4) * 0.038), ch)
	# exhaust stack + air cleaner
	_add_cyl(root, 0.013, 0.015, 0.12, 10, Vector3(0.072, wr + 0.20, -0.185), gun)
	_add_cyl(root, 0.016, 0.016, 0.025, 10, Vector3(0.072, wr + 0.265, -0.185), chr_m)
	_add_cyl(root, 0.015, 0.019, 0.06, 10, Vector3(-0.070, wr + 0.165, -0.195), ch)
	# --- cab (glass operator cab with ROPS frame, roof, beacon, mirrors, work lights)
	var cab_x: float = -0.018
	var cab_y: float = wr + 0.15
	var cab_z: float = -0.055
	_add_box(root, Vector3(0.155, 0.155, 0.165), Vector3(cab_x, cab_y + 0.075, cab_z), gl)
	for px in [-1.0, 1.0]:
		for pz in [-1.0, 1.0]:
			_add_box(root, Vector3(0.013, 0.17, 0.013), Vector3(cab_x + px * 0.078, cab_y + 0.078, cab_z + pz * 0.083), ch)
	_add_box(root, Vector3(0.175, 0.02, 0.185), Vector3(cab_x, cab_y + 0.162, cab_z), yel)
	_add_box(root, Vector3(0.178, 0.016, 0.188), Vector3(cab_x, cab_y - 0.004, cab_z), ydk)
	_add_box(root, Vector3(0.012, 0.155, 0.014), Vector3(cab_x + 0.079, cab_y + 0.075, cab_z + 0.02), ch)
	_add_cyl(root, 0.014, 0.017, 0.03, 12, Vector3(cab_x + 0.02, cab_y + 0.19, cab_z - 0.02), la)
	for wx2 in [-0.038, 0.042]:
		_add_box(root, Vector3(0.028, 0.017, 0.018), Vector3(cab_x + wx2, cab_y + 0.176, cab_z + 0.091), blk)
		_add_quad(root, 0.02, 0.011, Vector3(cab_x + wx2, cab_y + 0.176, cab_z + 0.101), lw)
	_add_cyl(root, 0.005, 0.005, 0.045, 8, Vector3(cab_x + 0.102, cab_y + 0.115, cab_z + 0.078), ch, Vector3(0.0, 0.0, PI * 0.5))
	_add_box(root, Vector3(0.008, 0.032, 0.020), Vector3(cab_x + 0.128, cab_y + 0.115, cab_z + 0.078), ch)
	# cab access steps + grab rail on the left side
	for si in range(2):
		_add_box(root, Vector3(0.05, 0.008, 0.07), Vector3(cab_x - 0.105, wr + 0.075 + float(si) * 0.055, cab_z - 0.02), ch)
	_add_cyl(root, 0.005, 0.005, 0.14, 8, Vector3(cab_x - 0.10, wr + 0.14, cab_z + 0.06), chr_m)
	# headlights on the front frame + amber markers
	for hx in [-0.085, 0.085]:
		_add_box(root, Vector3(0.038, 0.024, 0.02), Vector3(hx, wr + 0.062, 0.212), blk)
		_add_quad(root, 0.026, 0.014, Vector3(hx, wr + 0.062, 0.223), lw)
	# --- twin hydraulic lift arms + wide curved steel loader bucket
	var lift := _node(root, "LiftPivot", Vector3(0.0, wr + 0.06, 0.155))
	for sx2 in [-0.112, 0.112]:
		_add_box(lift, Vector3(0.03, 0.046, 0.30), Vector3(sx2, 0.0, 0.13), yel)
		_add_box(lift, Vector3(0.034, 0.05, 0.035), Vector3(sx2, -0.004, 0.275), ch)
		_add_box(lift, Vector3(0.04, 0.03, 0.06), Vector3(sx2, 0.032, 0.03), ch)
		_add_cyl(lift, 0.013, 0.013, 0.12, 10, Vector3(sx2 * 0.78, -0.04, 0.085), gun, Vector3(PI * 0.5, 0.0, 0.0))
		_add_cyl(lift, 0.007, 0.007, 0.085, 8, Vector3(sx2 * 0.78, -0.04, 0.185), chr_m, Vector3(PI * 0.5, 0.0, 0.0))
		_add_cyl(lift, 0.009, 0.009, 0.045, 8, Vector3(sx2 * 0.5, 0.012, 0.045), chr_m, Vector3(PI * 0.5, 0.0, 0.0))
	_add_cyl(lift, 0.022, 0.022, 0.245, 12, Vector3(0.0, 0.0, 0.262), ch, Vector3(0.0, 0.0, PI * 0.5))
	_add_cyl(lift, 0.016, 0.016, 0.24, 12, Vector3(0.0, 0.028, 0.055), gun, Vector3(0.0, 0.0, PI * 0.5))
	var buck := _node(lift, "BucketPivot", Vector3(0.0, -0.004, 0.285))
	var bw: float = 0.40
	# curved bucket shell: back wall, floor, lip, side plates, spill guard, cutting edge, wear plates, teeth
	_add_box(buck, Vector3(bw, 0.098, 0.016), Vector3(0.0, -0.040, 0.022), yel, Vector3(-0.49, 0.0, 0.0))
	_add_box(buck, Vector3(bw, 0.092, 0.016), Vector3(0.0, -0.095, 0.096), yel, Vector3(2.09, 0.0, 0.0))
	_add_box(buck, Vector3(bw, 0.082, 0.016), Vector3(0.0, -0.1075, 0.1675), ydk, Vector3(1.37, 0.0, 0.0))
	for sx3 in [-0.200, 0.200]:
		_add_box(buck, Vector3(0.014, 0.135, 0.150), Vector3(sx3, -0.052, 0.100), yel, Vector3(-0.30, 0.0, 0.0))
		_add_box(buck, Vector3(0.021, 0.062, 0.085), Vector3(sx3 + signf(sx3) * 0.006, -0.078, 0.170), chr_m)
	_add_box(buck, Vector3(bw, 0.016, 0.095), Vector3(0.0, 0.006, -0.028), yel, Vector3(0.55, 0.0, 0.0))
	_add_box(buck, Vector3(bw + 0.012, 0.028, 0.024), Vector3(0.0, -0.100, 0.214), chr_m)
	for ti3 in range(5):
		_add_box(buck, Vector3(0.032, 0.018, 0.05), Vector3(-0.16 + float(ti3) * 0.08, -0.104, 0.240), chr_m, Vector3(0.08, 0.0, 0.0))
	_add_cyl(buck, 0.018, 0.018, 0.045, 12, Vector3(0.0, 0.0, 0.0), dk, Vector3(0.0, 0.0, PI * 0.5))
	# rest pose: arms raised a little, bucket rolled back (carry position)
	lift.rotation = Vector3(-0.14, 0.0, 0.0)
	buck.rotation = Vector3(-0.58, 0.0, 0.0)
	vm_act["lift"] = lift
	vm_act["bucket"] = buck
	vm_act["lift_rest"] = lift.rotation
	vm_act["bucket_rest"] = buck.rotation
	vm_act["wheels"] = wheels
	return g


func _vm_animate_heavy(dt: float, moving: bool) -> void:
	# Per-frame articulation for the 4 realistic heavy equipment viewmodels (scoop / clamp / suction).
	vm_act_t += dt
	var p: float = sin(clampf(swing_anim, 0.0, 1.0) * PI)
	var active: bool = hold_dig or auto_on or swing_anim > 0.02
	if vm_weapon_idx_built == 2:
		var nz: Variant = vm_act.get("vac_nozzle", null)
		if nz != null:
			var n3: Node3D = nz
			var br: Vector3 = vm_act["vac_base_rot"]
			n3.rotation = Vector3(br.x + sin(vm_act_t * 2.1) * 0.03 - p * 0.10, br.y + sin(vm_act_t * 1.3) * 0.04, br.z + sin(vm_act_t * 1.7) * 0.03)
		if vm_vac_root != null:
			vm_vac_root.visible = active
			for c in vm_vac_chips:
				var cm: MeshInstance3D = c["node"]
				if not active:
					cm.visible = false
					continue
				var cyc: float = fposmod(float(c["off"]) + vm_act_t * float(c["spd"]), 1.0)
				var tt: float = 1.0 - cyc
				var ang: float = float(c["ang"]) + tt * 2.6 + vm_act_t * 1.4
				var rad: float = float(c["rad"]) * (0.22 + 0.78 * tt)
				cm.position = Vector3(cos(ang) * rad, tt * float(c["len"]), sin(ang) * rad)
				cm.rotation = Vector3(vm_act_t * float(c["spin"]) + float(c["ang"]), vm_act_t * float(c["spin"]) * 0.7, tt * 3.0)
				var sc2: float = 0.35 + 0.65 * tt
				cm.scale = Vector3(sc2, sc2, sc2)
				cm.visible = cyc < 0.94
	elif vm_weapon_idx_built == 3 or vm_weapon_idx_built == 4:
		var boom: Variant = vm_act.get("boom", null)
		var stick: Variant = vm_act.get("stick", null)
		if boom != null and stick != null:
			var bb: Node3D = boom
			var sb: Node3D = stick
			var b0: Vector3 = vm_act["boom_rest"]
			var s0: Vector3 = vm_act["stick_rest"]
			if vm_weapon_idx_built == 3:
				bb.rotation = Vector3(b0.x + p * 0.34 + sin(vm_act_t * 1.6) * 0.02, b0.y, b0.z)
				sb.rotation = Vector3(s0.x - p * 0.42, s0.y, s0.z)
				var bk: Variant = vm_act.get("bucket", null)
				if bk != null:
					var b3: Node3D = bk
					var k0: Vector3 = vm_act["bucket_rest"]
					b3.rotation = Vector3(k0.x + p * 1.15, k0.y, k0.z)
			else:
				bb.rotation = Vector3(b0.x + p * 0.16 + sin(vm_act_t * 1.5) * 0.02, b0.y, b0.z)
				sb.rotation = Vector3(s0.x - p * 0.20, s0.y, s0.z)
				var jl: Variant = vm_act.get("jaw_l", null)
				var jr: Variant = vm_act.get("jaw_r", null)
				if jl != null and jr != null:
					var l3: Node3D = jl
					var r3: Node3D = jr
					l3.rotation.z = -0.42 + p * 0.52
					r3.rotation.z = 0.42 - p * 0.52
				var rot: Variant = vm_act.get("rotator", null)
				if rot != null:
					var rn: Node3D = rot
					rn.rotation.y += dt * (4.5 if active else 0.5)
	elif vm_weapon_idx_built == 5:
		var lp: Variant = vm_act.get("lift", null)
		if lp != null:
			var l4: Node3D = lp
			var l0: Vector3 = vm_act["lift_rest"]
			l4.rotation = Vector3(l0.x + p * 0.44 + sin(vm_act_t * 1.7) * 0.02, l0.y, l0.z)
		var bp: Variant = vm_act.get("bucket", null)
		if bp != null:
			var b4: Node3D = bp
			var k4: Vector3 = vm_act["bucket_rest"]
			b4.rotation = Vector3(k4.x + p * 1.0, k4.y, k4.z)
		if moving:
			var whs: Array = vm_act.get("wheels", [])
			for wh in whs:
				var w4: Node3D = wh
				w4.rotation.x -= dt * 6.0



func _vm_rebuild_container() -> void:
	_vm_clear(vm_cont_pivot)
	vm_wheels.clear()
	vm_fill_mesh = null
	vm_cont_idx_built = container_idx
	# Only the 10L bucket (0) and wheelbarrow (1) are pushed in the player's hands.
	# The 500kg mini carrier (2) & 3.0t electric dump cart (3) are autonomous wheeled units instead.
	vm_cont_pivot.visible = container_idx < 2
	var g: Node3D = _build_container_model(container_idx)
	vm_cont_pivot.add_child(g)
	if not shuttles.is_empty():
		_rebuild_shuttle_entity()


func _build_container_model(c_idx: int) -> Node3D:
	var g := Node3D.new()
	g.name = "ContainerModel"
	var fill_mat: Material = _vm_tex_mat
	# Real CC0 PBR materials (object-space triplanar): scratched steel, painted steel tray, wood handles
	var dark_metal: Material = _vm_mat_steel
	var chrome: Material = _vm_mat_steel_light
	var tire: Material = _vm_mat_tire
	var grip: Material = _vm_mat_grip
	if c_idx == 0:
		# clean orange painted construction bucket (left hand) — zero-rust painted metal
		var bucket_mat: Material = _painted(Color(0.90, 0.36, 0.08), 0.08, 0.40, 7.0, false)
		_add_cyl(g, 0.19, 0.145, 0.32, 22, Vector3.ZERO, bucket_mat)
		_add_torus(g, 0.175, 0.205, Vector3(0.0, 0.155, 0.0), bucket_mat, Vector3.ZERO, 24, 8)
		_add_torus(g, 0.16, 0.18, Vector3(0.0, 0.06, 0.0), _painted(Color(0.76, 0.29, 0.06), 0.08, 0.42, 7.0, false), Vector3.ZERO, 22, 6)
		_add_torus(g, 0.18, 0.2, Vector3(0.0, 0.15, 0.0), chrome, Vector3(0.55, 0.0, 0.0), 20, 6)
		vm_fill_mesh = _add_cyl(g, 0.172, 0.138, 0.28, 20, Vector3(0.0, -0.14, 0.0), fill_mat)
		vm_fill_base_y = -0.14
		vm_fill_max_h = 0.26
		g.rotation = Vector3(0.28, 0.22, -0.06)
	elif c_idx == 1:
		# first-person pushed wheelbarrow (hollow painted-steel tray, front tire, wooden handles)
		var tray_mat: Material = _vm_mat_painted_blue
		var inner_mat: Material = _painted(Color(0.18, 0.34, 0.55), 0.20, 0.42, 7.0, false)
		var wood_mat: Material = _vm_mat_wood
		var tray := _node(g, "Tray")
		_add_box(tray, Vector3(0.56, 0.02, 0.68), Vector3(0.0, -0.12, 0.0), inner_mat)
		_add_box(tray, Vector3(0.62, 0.24, 0.025), Vector3(0.0, 0.0, 0.36), tray_mat, Vector3(0.22, 0.0, 0.0))
		_add_box(tray, Vector3(0.62, 0.26, 0.025), Vector3(0.0, 0.0, -0.37), tray_mat, Vector3(-0.32, 0.0, 0.0))
		_add_box(tray, Vector3(0.025, 0.24, 0.72), Vector3(-0.31, 0.0, -0.01), tray_mat, Vector3(0.0, 0.0, 0.2))
		_add_box(tray, Vector3(0.025, 0.24, 0.72), Vector3(0.31, 0.0, -0.01), tray_mat, Vector3(0.0, 0.0, -0.2))
		_add_box(tray, Vector3(0.68, 0.026, 0.032), Vector3(0.0, 0.115, 0.385), chrome)
		_add_box(tray, Vector3(0.68, 0.026, 0.032), Vector3(0.0, 0.115, -0.41), chrome)
		_add_box(tray, Vector3(0.032, 0.026, 0.8), Vector3(-0.335, 0.115, -0.01), chrome)
		_add_box(tray, Vector3(0.032, 0.026, 0.8), Vector3(0.335, 0.115, -0.01), chrome)
		var wheel_g := _node(g, "Wheel", Vector3(0.0, -0.18, -0.52))
		_add_torus(wheel_g, 0.1, 0.182, Vector3.ZERO, tire, Vector3(0.0, 0.0, PI * 0.5), 24, 10)
		_add_cyl(wheel_g, 0.09, 0.09, 0.06, 14, Vector3.ZERO, chrome, Vector3(0.0, 0.0, PI * 0.5))
		vm_wheels.append(wheel_g)
		for xo in [-0.24, 0.24]:
			_add_cyl(g, 0.02, 0.02, 0.92, 10, Vector3(xo, -0.195, 0.30), wood_mat, Vector3(PI * 0.5 - 0.1, 0.0, 0.0))
			_add_cyl(g, 0.024, 0.024, 0.16, 10, Vector3(xo, -0.15, 0.74), grip, Vector3(PI * 0.5 - 0.1, 0.0, 0.0))
			_add_box(g, Vector3(0.028, 0.22, 0.028), Vector3(xo, -0.22, 0.22), dark_metal)
		vm_fill_mesh = _add_box(g, Vector3(0.54, 0.22, 0.64), Vector3(0.0, -0.105, 0.0), fill_mat)
		vm_fill_base_y = -0.105
		vm_fill_max_h = 0.22
		g.rotation = Vector3(0.24, 0.0, 0.0)
	else:
		# autonomous mini carrier / electric dump cart (hidden from the hands; built with PBR anyway)
		var is_cart: bool = c_idx == 3
		var cart_mat: Material = _mat_painted_yellow if not is_cart else _mat_painted_blue
		var inner_mat: Material = _mat_painted_dark
		_add_box(g, Vector3(0.76, 0.03, 0.68), Vector3(0.0, -0.16, 0.0), inner_mat)
		_add_box(g, Vector3(0.8, 0.3, 0.035), Vector3(0.0, -0.01, 0.34), cart_mat)
		_add_box(g, Vector3(0.8, 0.3, 0.035), Vector3(0.0, -0.01, -0.34), cart_mat)
		_add_box(g, Vector3(0.035, 0.3, 0.7), Vector3(-0.39, -0.01, 0.0), cart_mat)
		_add_box(g, Vector3(0.035, 0.3, 0.7), Vector3(0.39, -0.01, 0.0), cart_mat)
		_add_box(g, Vector3(0.84, 0.035, 0.045), Vector3(0.0, 0.145, 0.345), dark_metal)
		_add_box(g, Vector3(0.84, 0.035, 0.045), Vector3(0.0, 0.145, -0.345), dark_metal)
		_add_box(g, Vector3(0.045, 0.035, 0.73), Vector3(-0.395, 0.145, 0.0), dark_metal)
		_add_box(g, Vector3(0.045, 0.035, 0.73), Vector3(0.395, 0.145, 0.0), dark_metal)
		_add_cyl(g, 0.018, 0.018, 0.3, 8, Vector3(-0.3, 0.08, 0.48), dark_metal, Vector3(0.55, 0.0, 0.0))
		_add_cyl(g, 0.018, 0.018, 0.3, 8, Vector3(0.3, 0.08, 0.48), dark_metal, Vector3(0.55, 0.0, 0.0))
		_add_cyl(g, 0.022, 0.022, 0.66, 10, Vector3(0.0, 0.19, 0.56), grip, Vector3(0.0, 0.0, PI * 0.5))
		for xo in [-0.32, 0.32]:
			var wg2 := _node(g, "Wheel", Vector3(xo, -0.22, -0.28))
			_add_cyl(wg2, 0.13, 0.13, 0.09, 16, Vector3.ZERO, tire, Vector3(0.0, 0.0, PI * 0.5))
			_add_cyl(wg2, 0.065, 0.065, 0.098, 12, Vector3.ZERO, chrome, Vector3(0.0, 0.0, PI * 0.5))
			vm_wheels.append(wg2)
		if is_cart:
			_add_box(g, Vector3(0.66, 0.22, 0.5), Vector3(0.0, 0.42, 0.0), dark_metal)
			_add_box(g, Vector3(0.74, 0.05, 0.58), Vector3(0.0, 0.54, 0.0), _emissive(Color(0.2, 0.8, 0.4), Color(0.1, 0.7, 0.3), 0.8))
		vm_fill_mesh = _add_box(g, Vector3(0.72, 0.28, 0.62), Vector3(0.0, -0.14, 0.0), fill_mat)
		vm_fill_base_y = -0.14
		vm_fill_max_h = 0.28
		g.rotation = Vector3(0.22, 0.0, 0.0)
	return g


# ---------------------------------------------------------------------------
#  AUTONOMOUS CARRIER SHUTTLE (container_idx >= 2: mini carrier 500kg / e-dump cart 3.0t)
#  The big carriers are NOT pushed in front of the camera: you keep digging into the carrier
#  load; when it hits 100% (or R is pressed) the wheeled unit drives from your dig spot to the
#  nearest open intake hopper, tips its woodchip load onto the belt, and drives back to you.
# ---------------------------------------------------------------------------
func _setup_shuttle() -> void:
	# Up to MAX_CARRIERS (9) autonomous carriers: 1..3 conveyor-lane carriers + purchasable extras
	# ($120 each, sell refunds 50% = $60). Active carriers are always a contiguous prefix 0..total-1;
	# carrier `si` works hopper `_carrier_lane(si)` = si % unlocked_lanes, so 3 carriers share each hopper.
	shuttles.clear()
	for si in range(MAX_CARRIERS):
		var node := Node3D.new()
		node.name = "CarrierShuttle" if si == 0 else ("CarrierShuttle%d" % (si + 1))
		node.visible = false
		add_child(node)
		var sh: Dictionary = {
			"si": si, "node": node, "body": null, "bed": null, "load_mesh": null, "beacon": null, "wheels": [],
			"state": "parked", "load": 0.0, "dump_t": 0.0, "idx_built": -99, "feeding": false,
			"spawned": false, "home": Vector3.ZERO, "home_ready": false, "drop_target": Vector3.ZERO, "active": false,
			"yaw": 0.0, "ground_y": 0.0, "pitch": 0.0, "roll": 0.0, "tilt_ready": false,
			"vac_claim": 0, "vac_in_band": false, "vac_go": false, "vac_dest": Vector3.ZERO, "lane": 0, "ticket": -1, "launch_seq": 0,
			"vac_lane": -1, "vac_crossing": false, "vac_role": "", "vac_dest_kind": "",
		}
		shuttles.append(sh)
		_rebuild_shuttle_entity_for(si)


func _carrier_scale() -> float:
	# visual model scale of the active autonomous carrier per container tier
	if container_idx == 3:
		return 1.42
	if container_idx == 4:
		return 1.34
	if container_idx >= 5:
		return 1.78
	return 1.0


func _carrier_count() -> int:
	# Autonomous carriers = unlocked conveyor lanes + extra purchased carriers, capped at 9 total.
	# None exist until the 500kg tracked mini carrier is owned (container tier 2).
	if container_idx < 2:
		return 0
	return mini(MAX_CARRIERS, _unlocked_lanes() + extra_carriers)


func _carrier_lane(si: int) -> int:
	# Hopper / conveyor lane served by carrier `si`. Vacuum flow assigns the best available hopper
	# dynamically at launch (`vac_lane`); hand-tool mode / unassigned carriers rotate evenly.
	if _vac_mode() and si >= 0 and si < shuttles.size():
		var vl: int = int(shuttles[si].get("vac_lane", -1))
		if vl >= 0:
			return vl
	var n: int = maxi(1, _unlocked_lanes())
	return posmod(si, n)


func _carrier_bay_busy(si: int) -> bool:
	# True while another active carrier assigned to the SAME hopper bay has priority on it (dumping,
	# an EARLIER launch still en route, or a returning carrier still in the bay area) -> the caller
	# must wait before entering that bay (prevents carrier-carrier overlap when up to 3 carriers share
	# one hopper; launch order breaks ties so two back-to-back launches never block each other).
	var lane: int = _carrier_lane(si)
	var n: int = mini(_carrier_count(), shuttles.size())
	var my_seq: int = int(shuttles[si].get("launch_seq", 0)) if si >= 0 and si < shuttles.size() else 0
	for j in range(n):
		if j == si:
			continue
		var shj: Dictionary = shuttles[j]
		if not bool(shj.get("active", false)):
			continue
		if _carrier_lane(j) != lane:
			continue
		var stj: String = str(shj["state"])
		if stj == "dumping":
			return true
		if stj == "to_hopper":
			var j_seq: int = int(shj.get("launch_seq", 0))
			if j_seq < my_seq or (j_seq == my_seq and j < si):
				return true
			continue
		if stj == "returning":
			var snj: Node3D = shj["node"]
			if snj != null and snj.visible:
				var dp: Vector3 = _hopper_drop_point(j)
				if absf(snj.position.x - dp.x) < 2.4 and snj.position.z < 4.4:
					return true
	return false


func _first_parked_carrier() -> int:
	# The parked carrier that currently owns the player's carried load:
	#  - with the fixed cyclone air vacuum equipped: the carrier parked directly under the cyclone spout;
	#  - otherwise: the parked carrier NEAREST to the player (natural "walk up to the carrier beside you").
	var n: int = mini(_carrier_count(), shuttles.size())
	if _manual_weapon_index() == 2:
		var at_c: int = _carrier_at_cyclone()
		if at_c >= 0:
			return at_c
		for si in range(n):
			if str(shuttles[si]["state"]) == "parked":
				return si
		return -1
	var best: int = -1
	var best_d: float = 1.0e18
	for si in range(n):
		if str(shuttles[si]["state"]) != "parked":
			continue
		var sp: Vector3 = (shuttles[si]["node"] as Node3D).position
		var dd: float = Vector2(sp.x - player_pos.x, sp.z - player_pos.z).length_squared()
		if dd < best_d:
			best_d = dd
			best = si
	return best


func _carrier_at_cyclone() -> int:
	# Index of the parked carrier parked dead centre under the fixed cyclone spout, or -1.
	# The tolerance is tight (0.36 m) so a carrier only loads / launches once it has fully arrived
	# at CYCLONE_POS — a launched carrier always starts its exit run from the spout itself, leaving
	# the junction mouth clear for the next carrier heading to the staging queue.
	var n: int = mini(_carrier_count(), shuttles.size())
	for si in range(n):
		var sh: Dictionary = shuttles[si]
		if str(sh["state"]) != "parked":
			continue
		var sn_v: Node3D = sh["node"]
		if sn_v == null or not is_instance_valid(sn_v) or not sn_v.visible:
			continue
		if Vector2(sn_v.position.x - CYCLONE_POS.x, sn_v.position.z - CYCLONE_POS.z).length() < 0.36:
			return si
	return -1


func _carrier_hauling() -> bool:
	var n: int = mini(_carrier_count(), shuttles.size())
	for si in range(n):
		if str(shuttles[si]["state"]) != "parked":
			return true
	return false


func _shuttle_home_side(si: int, _fwd: Vector3, _right: Vector3) -> Vector3:
	# Fixed flat-concrete waiting slot for carrier `si` (kept for compatibility).
	return _carrier_slot(si)


func _carrier_park_slot(si: int) -> Vector3:
	# Dedicated flat-concrete waiting slot per carrier (9 slots, >= 6 m apart on the z = -9 row).
	if si < CARRIER_SLOTS.size():
		return CARRIER_SLOTS[si]
	return CARRIER_SLOTS[CARRIER_SLOTS.size() - 1] + Vector3(10.0 * float(si - CARRIER_SLOTS.size() + 1), 0.0, 0.0)


func _carrier_slot(si: int) -> Vector3:
	# Nominal destination slot of carrier `si`. While the fixed cyclone air vacuum is equipped the head
	# of the continuous flow (`_vac_turn`) works under the cyclone spout; the flow scheduler
	# (`_vac_plan`) assigns every other carrier its staging slot behind the spout waypoint each frame.
	if si == _vac_turn and _manual_weapon_index() == 2 and _carrier_count() >= 1:
		return CYCLONE_POS
	return _carrier_park_slot(si)


func _carrier_footprint_len() -> float:
	# Bumper-to-bumper length of the active autonomous carrier tier (world metres). Path-planning
	# constant only — the REAL mesh hull for anti-overlap spacing is in `_vac_min_sep()`.
	if container_idx == 3:
		return 3.5
	if container_idx == 4:
		return 2.8
	if container_idx >= 5:
		return 5.1
	return 2.0


func _carrier_half_width() -> float:
	# Half the track / bed width of the active carrier tier (world metres).
	if container_idx == 3:
		return 1.21
	if container_idx == 4:
		return 1.03
	if container_idx >= 5:
		return 1.73
	return 0.67


func _vac_queue_gap() -> float:
	# Centre-to-centre spacing of the cyclone staging queue: always greater than the anti-overlap
	# guard distance so queued carriers can advance slot by slot without dead-locking, clamped so two
	# queue slots stay on the flat concrete apron (x = 20, z <= ~15.5) for the common tiers.
	return clampf(maxf(_carrier_footprint_len() + 1.2, _vac_min_sep() + 0.5), 3.3, 5.95)


func _vac_queue_pos(k: int) -> Vector3:
	# k-th staging slot (k >= 1) is on the EAST staging lane (z = VAC_QUEUE_Z = 9.0, x = 20 + gap*k),
	# over open flat apron clear of the pile (pile skirt at z=16.1 even directly south of x=20 and
	# further away to the east). k = 1..8 holds the whole 9-carrier fleet while the head loads.
	# Slot 0 is the cyclone spout itself (CYCLONE_POS).
	if k <= 0:
		return CYCLONE_POS
	return Vector3(CYCLONE_POS.x + _vac_queue_gap() * float(k), 0.0, VAC_QUEUE_Z)


func _vac_hold_z() -> float:
	# Off-street standby Z on a carrier's own column: at least one anti-overlap gap behind the hopper
	# drop point (z = -2.55) and clear of the shared street lane (z = 5.6)
	return clampf(5.6 - (_vac_min_sep() + 0.7), -2.55 + _vac_min_sep() + 0.4, 3.3)


func _vac_hold_point(si: int) -> Vector3:
	# Off-street hold point on carrier `si`'s own hopper drop column (behind the dump spot, north of
	# the shared apron street): at most one carrier per bay sits here (the bay gate keeps the others
	# at their own parking-slot columns).
	return Vector3(_hopper_drop_point(si).x, 0.0, _vac_hold_z())


func _vac_min_sep() -> float:
	# Minimum centre distance between two carriers (anti-overlap guard).
	# NOTE (batch 27m): the real carrier mesh hulls measure 500kg 1.90 x 2.30, 1.5t 3.56 x 4.54,
	# 3.0t 3.08 x 3.89, 6.0t 5.16 x 6.76 m, so this circular guard is TIGHTER than the mesh length.
	# Raising it to the mesh length (2.60 / 4.85 / 4.20 / 7.00) was tried and DEADLOCKED the existing
	# single-lane corridor planner (500kg corridor lane and merge lane are only 2.67 m apart: 9-carrier
	# burst fell from 36+ to 11 dumps / 240 s). The value is therefore kept at the verified 006fed3
	# setting; the drive-through loop redesign is a separate follow-up (see README).
	return _carrier_footprint_len() + 0.35


func _vac_carrier_in_street(p: Vector3) -> bool:
	# Shared apron street band (z = 5.6, from the west slots to the east queue columns).
	return p.z > 2.9 and p.z < 8.1 and p.x > -58.0 and p.x < 84.0


func _vac_flow_active() -> bool:
	# Cyclone continuous flow is active while there are chips in the tank / being loaded into the
	# carrier under the spout. Once the player stops vacuuming and the tank has emptied, the flow
	# winds down and the carriers calmly drive back to their own parking slots (a carrier already
	# leaving the spout still finishes its run to its own hopper regardless of flow state).
	if not _vac_mode():
		return false
	if cyclone_buf > 0.01 or carried > 0.01:
		return true
	# a carrier on its way to a hopper / tipping keeps the flow active even if the tank was just
	# emptied into it (no mid-flight wind-down flicker that would strand the fleet on the corridor)
	for si in range(mini(_carrier_count(), shuttles.size())):
		var sh: Dictionary = shuttles[si]
		if not bool(sh.get("active", false)):
			continue
		var st: String = str(sh["state"])
		if st == "to_hopper" or st == "dumping" or st == "returning":
			return true
	return false


func _vac_pick_head() -> int:
	# FREE-FOR-ALL spout dispatch (no round-robin turn order):
	#   1. a carrier already standing under the spout keeps loading;
	#   2. the spout pocket is reserved while a just-launched carrier is still sitting on the spout
	#      (to_hopper, waiting for its bay / exit clearance) -> no new head until it has pulled away;
	#   3. a carrier already cleared to run to the SPOUT (vac_go + dest CYCLONE_POS) stays the head;
	#   4. otherwise whichever ready carrier (parked, staging-queue or returning after a dump) is
	#      CLOSEST to the cyclone spout immediately claims it — zero waiting for a turn number.
	var n: int = mini(_carrier_count(), shuttles.size())
	if n <= 0:
		return -1
	var at_c: int = _carrier_at_cyclone()
	if at_c >= 0:
		return at_c
	for si_o in range(n):
		var sho: Dictionary = shuttles[si_o]
		if not bool(sho.get("active", false)):
			continue
		if str(sho["state"]) != "to_hopper":
			continue
		var sno: Node3D = sho["node"]
		if sno != null and sno.visible and Vector2(sno.position.x - CYCLONE_POS.x, sno.position.z - CYCLONE_POS.z).length() < 2.4:
			# keep this carrier as the line head (the planner skips its step-3 moves) so the other
			# ready carriers still get their queue slots / claims while the pocket clears
			return si_o
	for si_in in range(n):
		var shi: Dictionary = shuttles[si_in]
		var sti: String = str(shi["state"])
		if sti != "parked" and sti != "returning":
			continue
		if not bool(shi.get("vac_go", false)):
			continue
		var vdi: Vector3 = shi.get("vac_dest", Vector3.ZERO)
		if Vector2(vdi.x - CYCLONE_POS.x, vdi.z - CYCLONE_POS.z).length() < 0.2:
			return si_in
	var best: int = -1
	var best_d: float = 1.0e18
	for si in range(n):
		var sh: Dictionary = shuttles[si]
		var st: String = str(sh["state"])
		if st != "parked" and st != "returning":
			continue
		if not bool(sh.get("active", false)):
			continue
		var sn: Node3D = sh["node"]
		if sn == null or not sn.visible:
			continue
		var p: Vector3 = sn.position
		var dd: float = Vector2(p.x - CYCLONE_POS.x, p.z - CYCLONE_POS.z).length()
		# returning carriers are slightly slower to give up their run, so a staged carrier at the
		# same distance wins; distance itself is the only order.
		if st == "returning":
			dd += 0.3
		if dd < best_d:
			best_d = dd
			best = si
	return best


func _vac_street_busy_other(si: int) -> bool:
	# True when any other active carrier is passing through the shared apron street / junction.
	var n: int = mini(_carrier_count(), shuttles.size())
	for j in range(n):
		if j == si:
			continue
		var shj: Dictionary = shuttles[j]
		if not bool(shj.get("active", false)):
			continue
		var snj: Node3D = shj["node"]
		if snj == null or not snj.visible:
			continue
		var pj: Vector3 = snj.position
		if _vac_carrier_in_street(pj):
			return true
		if absf(pj.x - CYCLONE_POS.x) < 3.2 and pj.z > CYCLONE_POS.z - 2.2 and pj.z < VAC_SPOUT_WAYPOINT_Z + 0.9:
			return true
	return false


func _vac_winddown_blocked(si: int, p: Vector3) -> bool:
	# Wind-down (cyclone flow inactive): a carrier joining the shared street from a hold point on
	# its own column or from the staging queue waits until no other carrier is passing through it,
	# so two carriers never lock head-on at a street merge.
	if _vac_carrier_in_street(p):
		return false
	if absf(p.x - CYCLONE_POS.x) < 3.2 and p.z > CYCLONE_POS.z - 2.2 and p.z <= VAC_SPOUT_WAYPOINT_Z + 0.9:
		return false
	if p.z < 2.95:
		return _vac_street_busy_other(si)
	if p.z > 8.2 and absf(p.x - CYCLONE_POS.x) < 3.0:
		return _vac_street_busy_other(si)
	return false


func _vac_pocket_clear_for(si: int) -> bool:
	# The spout pocket (under the cyclone tank, its south waypoint and the junction mouth) is single
	# lane. The head carrier may only drive in while every other carrier that is leaving the spout / 
	# crossing the junction has cleared the corridor.
	var clear_x: float = maxf(2.6, 2.0 * _carrier_half_width() + 0.6)
	var n: int = mini(_carrier_count(), shuttles.size())
	for j in range(n):
		if j == si:
			continue
		var shj: Dictionary = shuttles[j]
		var snj: Node3D = shj["node"]
		if snj == null or not snj.visible or not bool(shj.get("active", false)):
			continue
		var p: Vector3 = snj.position
		if p.z > CYCLONE_POS.z - 2.4 and p.z < VAC_SPOUT_WAYPOINT_Z + 1.0 and absf(p.x - CYCLONE_POS.x) < clear_x + 1.2:
			return false
		if p.z > CYCLONE_POS.z - 2.4 and p.z < VAC_SPOUT_WAYPOINT_Z + 0.9 and absf(p.x - CYCLONE_POS.x) < clear_x:
			return false
	return true


func _vac_carrier_spot_blocked(si: int, nx: float, nz: float) -> bool:
	# Anti-overlap guard: true when placing carrier `si` at (nx, nz) would come closer than
	# `_vac_min_sep()` to any other active carrier.
	var min_sep: float = _vac_min_sep()
	var n: int = mini(_carrier_count(), shuttles.size())
	for j in range(n):
		if j == si:
			continue
		var shj: Dictionary = shuttles[j]
		if not bool(shj.get("active", false)):
			continue
		var snj: Node3D = shj["node"]
		if snj == null or not snj.visible:
			continue
		var pj: Vector3 = snj.position
		if Vector2(pj.x - nx, pj.z - nz).length() < min_sep:
			return true
	return false


func _vac_line_order(head: int) -> Array:
	# Ordered flow line: head (spout) first, then every other ready carrier (parked or returning) in
	# stable FIFO TICKET order. A ticket is handed out once when a carrier becomes ready (launch or
	# after its dump) and kept until it leaves the queue -> queue slots never flip between frames
	# (no oscillation), while the head itself is picked free-for-all by _vac_pick_head.
	var out: Array = []
	var n: int = mini(_carrier_count(), shuttles.size())
	if head < 0 or head >= n:
		return out
	out.append(head)
	var cand: Array = []
	for si in range(n):
		if si == head:
			continue
		var sh: Dictionary = shuttles[si]
		var st: String = str(sh["state"])
		if st != "parked" and st != "returning":
			continue
		var sn: Node3D = sh["node"]
		if sn == null or not sn.visible or not bool(sh.get("active", false)):
			continue
		cand.append([int(sh.get("ticket", 0)), si])
	cand.sort_custom(func(a, b): return int(a[0]) < int(b[0]))
	for it in cand:
		out.append(int(it[1]))
	return out


func _vac_z_main() -> float:
	# Main apron corridor centreline Z: south of the hose reel (max z 3.00) and the cyclone's
	# south-west leg footing (z 4.36), north of the woodchip pile skirt (z 7.7 at x = -6). Adapts to
	# the carrier tier so bigger tracked haulers keep their full half-width clear.
	var c: float = _carrier_half_width() + 0.24
	var z_lo: float = 4.36 + c + 0.10
	var z_hi: float = 7.74 - c - 0.15
	return clampf(5.95, minf(z_lo, z_hi), maxf(z_lo, z_hi))


func _vac_dq() -> float:
	# Lateral gap between a lane's drop entry column and its one-way exit column, and between the
	# main corridor and the staging line (min_sep + margin so a waiting carrier never crowds the road).
	return _vac_min_sep() + 0.55


func _vac_exit_dx() -> float:
	# Lateral gap between a lane's drop entry column and its one-way exit column (>= min_sep).
	return _vac_dq()


func _vac_line_gap() -> float:
	# Bumper-to-bumper spacing along the staging line: just above the anti-overlap guard distance so
	# the whole queue can shuffle forward together without the guard ever blocking a follower.
	return _vac_min_sep() + 0.28


func _vac_drop_z() -> float:
	return VAC_DROP_Z


func _vac_drop_point(lane: int) -> Vector3:
	var lx: float = float(CONVEYOR_LANES[clampi(lane, 0, CONVEYOR_LANES.size() - 1)]["x"])
	return Vector3(lx - 3.2, 0.0, VAC_DROP_Z)


func _vac_line_point_s(s: float, s1: float, s2: float, dq: float, z_q: float, q1x: float) -> Vector2:
	# Point on the spout staging polyline at arc length s from the spout (s = 0):
	#   spout (20, 1.8) -> junction (20, z_main) [s1] -> Q1 (20 + dq, z_q) [s2] -> ray east along z_q.
	if s <= 0.0:
		return Vector2(CYCLONE_POS.x, CYCLONE_POS.z)
	if s <= s1:
		return Vector2(CYCLONE_POS.x, CYCLONE_POS.z + s)
	if s <= s2:
		var t: float = (s - s1) / maxf(0.001, s2 - s1)
		return Vector2(CYCLONE_POS.x + dq * t, (CYCLONE_POS.z + s1) + dq * t)
	return Vector2(q1x + (s - s2), z_q)


func _vac_line_project(px: float, pz: float, s1: float, s2: float, dq: float, z_q: float, q1x: float) -> Array:
	# Nearest point on the staging polyline -> [arc length s, distance].
	var best_s: float = 0.0
	var best_d: float = 1.0e9
	var az0: float = CYCLONE_POS.z
	var az1: float = CYCLONE_POS.z + s1
	var tA: float = clampf((pz - az0) / maxf(0.001, az1 - az0), 0.0, 1.0)
	var dA: float = Vector2(px - CYCLONE_POS.x, pz - (az0 + (az1 - az0) * tA)).length()
	if dA < best_d:
		best_d = dA
		best_s = s1 * tA
	var p1: Vector2 = Vector2(CYCLONE_POS.x, az1)
	var p2: Vector2 = Vector2(q1x, z_q)
	var ab: Vector2 = p2 - p1
	var tB: float = clampf(Vector2(px - p1.x, pz - p1.y).dot(ab) / maxf(0.0001, ab.length_squared()), 0.0, 1.0)
	var dB: float = Vector2(px - (p1.x + ab.x * tB), pz - (p1.y + ab.y * tB)).length()
	if dB < best_d:
		best_d = dB
		best_s = s1 + (s2 - s1) * tB
	var tC: float = maxf(q1x, px)
	var dC: float = Vector2(px - tC, pz - z_q).length()
	if dC < best_d:
		best_d = dC
		best_s = s2 + (tC - q1x)
	return [best_s, best_d]


func _vac_cross_ok(si: int, role_arr: Array, p_arr: Array, active_arr: Array, intent_arr: Array, z_main: float, q1x: float) -> bool:
	# True when the front of the staging line may pull out of Q1 and drive under the cyclone spout:
	# the spout pocket / junction is empty of every other carrier and nobody is about to pass on the
	# main corridor right at the junction.
	var sep: float = _vac_min_sep()
	var pocket_hw: float = sep + 0.15
	for j in range(active_arr.size()):
		if j == si or not bool(active_arr[j]):
			continue
		var rj: String = str(role_arr[j])
		if rj == "line" or rj == "off":
			continue
		if rj == "spout" or rj == "crossing":
			return false
		var pj: Vector3 = p_arr[j]
		if absf(pj.x - CYCLONE_POS.x) < pocket_hw and pj.z > 0.25 and pj.z < z_main + 1.6:
			return false
		if pj.z > z_main - 1.8 and pj.z < z_main + 1.8:
			var itj: int = int(intent_arr[j])
			if rj == "west":
				if pj.x > CYCLONE_POS.x - pocket_hw and pj.x < q1x + 1.2:
					return false
			elif rj == "east":
				# eastbound traffic that has not yet passed the junction blocks the crossing; once it is
				# east of Q1 it is pulling away to its line slot and never conflicts with the crossing
				if pj.x < q1x + 1.5:
					return false
			elif rj == "joiner":
				if itj == 1:
					if pj.x < q1x + 1.5:
						return false
				elif itj == -1:
					if pj.x > CYCLONE_POS.x - pocket_hw and pj.x < q1x + 1.2:
						return false
	return true


func _vac_choose_lane(si: int) -> int:
	# Dynamic hopper dispatch: for a full carrier leaving the spout pick the BEST unlocked hopper:
	# prefer an unoccupied drop bay, then the one with the fewest carriers already heading there,
	# then the closest to the cyclone spout (hopper #3 -> #2 -> #1 fills naturally, minimal driving).
	var nl: int = maxi(1, _unlocked_lanes())
	if nl <= 1:
		return 0
	var z_main: float = _vac_z_main()
	var exd: float = _vac_exit_dx()
	var hw: float = _carrier_half_width()
	var best_l: int = 0
	var best_key: float = 1.0e18
	for l in range(nl):
		var dp: Vector3 = _vac_drop_point(l)
		var xe: float = dp.x - exd
		var heading: int = 0
		var occupied: bool = false
		for j in range(mini(_carrier_count(), shuttles.size())):
			if j == si:
				continue
			var shj: Dictionary = shuttles[j]
			if not bool(shj.get("active", false)):
				continue
			var stj: String = str(shj["state"])
			if stj != "to_hopper" and stj != "dumping" and stj != "returning":
				continue
			var snj: Node3D = shj["node"]
			if snj == null or not snj.visible:
				continue
			var pj: Vector3 = snj.position
			var in_loop: bool = pj.z < z_main - 0.9 and pj.x > xe - 2.2 - hw and pj.x < dp.x + 2.2 + hw
			if in_loop:
				occupied = true
			if int(shj.get("vac_lane", -1)) != l:
				continue
			if stj == "to_hopper" or stj == "dumping":
				heading += 1
			elif in_loop:
				heading += 1
		var dist: float = Vector2(dp.x - CYCLONE_POS.x, dp.z - CYCLONE_POS.z).length()
		var key: float = (1000.0 if occupied else 0.0) + 100.0 * float(heading) + dist * 0.02
		if key < best_key:
			best_key = key
			best_l = l
	return best_l


func _vac_plan(flow: bool = true) -> void:
	# Cyclone carrier traffic planner (flow = the tank / a carrier still holds chips).
	#   - Comb road graph at z = Z_MAIN: spout bay column x = 20 (1.8..Z_MAIN), main corridor along
	#     Z_MAIN, and per-lane ONE-WAY drop loops (entry column at drop x -> dump -> exit column
	#     dq west -> back down to the corridor) so a hopper bay is never a dead-end.
	#   - The corridor is single-lane two-way: `_vac_cor_dir` owns it (-1 westbound to hoppers,
	#     +1 eastbound returning to the queue); same-direction carriers CONVOY together (the
	#     min-sep guard keeps spacing) and the owner flips when the corridor is clear.
	#   - The queue is a slot-less staging line: every waiting carrier holds `line_gap` behind the
	#     one ahead along the spout polyline; the whole line shuffles forward together and the front
	#     pulls straight under the spout the moment the loaded carrier clears the pocket.
	var n: int = mini(_carrier_count(), shuttles.size())
	if n <= 0:
		return
	for si in range(n):
		shuttles[si]["vac_go"] = false
		shuttles[si]["vac_dest"] = Vector3.ZERO
		shuttles[si]["vac_role"] = ""
		shuttles[si]["vac_dest_kind"] = ""
	var z_main: float = _vac_z_main()
	if not flow:
		_vac_plan_winddown(n, z_main)
		return
	var dq: float = _vac_dq()
	var z_q: float = z_main + dq
	var q1x: float = CYCLONE_POS.x + dq
	var s1: float = z_main - CYCLONE_POS.z
	var s2: float = s1 + dq * 1.41421356
	var gap_line: float = _vac_line_gap()
	var band_lo: float = z_main - 1.55
	var band_hi: float = z_main + 1.55
	var stop_z: float = z_main - _vac_min_sep() - 1.0
	var x_min_cor: float = _vac_drop_point(0).x - dq - 3.5
	var x_max_cor: float = q1x + gap_line * 10.0 + 4.0
	var p_arr: Array = []
	var role_arr: Array = []
	var s_arr: Array = []
	var intent_arr: Array = []
	var active_arr: Array = []
	var band_arr: Array = []
	for si in range(n):
		intent_arr.append(0)
		var sh: Dictionary = shuttles[si]
		var sn: Node3D = sh["node"]
		var act: bool = bool(sh.get("active", false)) and sn != null and sn.visible
		active_arr.append(act)
		var p: Vector3 = sn.position if sn != null else Vector3.ZERO
		p_arr.append(p)
		var inb: bool = act and p.z >= band_lo and p.z <= band_hi and p.x >= x_min_cor and p.x <= x_max_cor
		band_arr.append(inb)
		var st: String = str(sh["state"])
		var role: String = "off"
		var s_v: float = -1.0
		if act:
			if st == "to_hopper":
				role = "west"
			elif st == "dumping":
				role = "dump"
			elif st == "returning":
				role = "east"
			else:
				if Vector2(p.x - CYCLONE_POS.x, p.z - CYCLONE_POS.z).length() < 0.45:
					role = "spout"
					sh["vac_crossing"] = false
				elif bool(sh.get("vac_crossing", false)) and float(_vac_line_project(p.x, p.z, s1, s2, dq, z_q, q1x)[1]) < 1.6 and float(_vac_line_project(p.x, p.z, s1, s2, dq, z_q, q1x)[0]) < s2 + 0.8:
					role = "crossing"
				else:
					sh["vac_crossing"] = false
					var pr: Array = _vac_line_project(p.x, p.z, s1, s2, dq, z_q, q1x)
					if float(pr[1]) < 0.33 and float(pr[0]) > 0.25 and p.z > z_main + 0.35:
						role = "line"
						s_v = float(pr[0])
					else:
						role = "joiner"
		s_arr.append(s_v)
		role_arr.append(role)
		sh["vac_role"] = role
	# --- staging line participants (spout + crossing + line), ordered by arc length from the spout
	var parts: Array = []
	for si in range(n):
		var r0: String = str(role_arr[si])
		if r0 == "spout":
			parts.append([0.0, si])
		elif r0 == "crossing":
			var pc: Vector3 = p_arr[si]
			var prc: Array = _vac_line_project(pc.x, pc.z, s1, s2, dq, z_q, q1x)
			parts.append([maxf(0.0, float(prc[0])), si])
		elif r0 == "line":
			parts.append([float(s_arr[si]), si])
	parts.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	var max_line_s: float = 0.0
	for pt in parts:
		var rp: String = str(role_arr[int(pt[1])])
		if rp == "line" or rp == "crossing":
			max_line_s = maxf(max_line_s, float(pt[0]))
	var s_tail: float = maxf(s2, max_line_s + gap_line)
	var tail_pt: Vector2 = _vac_line_point_s(s_tail, s1, s2, dq, z_q, q1x)
	var front_si: int = -1
	if not parts.is_empty() and str(role_arr[int(parts[0][1])]) == "line":
		front_si = int(parts[0][1])
	# --- corridor occupancy & waiting demand
	var w_occ: int = 0
	var e_occ_w: int = 0
	var w_want: bool = false
	var e_want: bool = false
	var drop_col_arr: Array = []
	for si in range(n):
		drop_col_arr.append(false)
	for si in range(n):
		if not bool(active_arr[si]):
			continue
		var r1: String = str(role_arr[si])
		var p1v: Vector3 = p_arr[si]
		if r1 == "west":
			var sh1: Dictionary = shuttles[si]
			var lane1: int = int(sh1.get("vac_lane", -1))
			var dt1: Vector3 = sh1.get("drop_target", Vector3.ZERO)
			var std1: bool = lane1 >= 0 and lane1 < CONVEYOR_LANES.size() and Vector2(dt1.x - _vac_drop_point(lane1).x, dt1.z - _vac_drop_point(lane1).z).length() < 0.5
			var in_col: bool = std1 and p1v.z < z_main - 0.65 and absf(p1v.x - CYCLONE_POS.x) > 1.3
			drop_col_arr[si] = in_col
			if std1:
				if bool(band_arr[si]):
					w_occ += 1
				if not in_col:
					w_want = true
		elif r1 == "east":
			if bool(band_arr[si]) and p1v.x < q1x + 0.6:
				e_occ_w += 1
			e_want = true
		elif r1 == "joiner":
			var it1: int = 0
			if tail_pt.x >= p1v.x + 0.5:
				it1 = 1
			elif tail_pt.x <= p1v.x - 0.5:
				it1 = -1
			intent_arr[si] = it1
			if bool(band_arr[si]):
				if it1 == -1:
					w_occ += 1
				elif it1 == 1 and p1v.x < q1x + 0.6:
					e_occ_w += 1
			if it1 == -1:
				w_want = true
			elif it1 == 1:
				e_want = true
		elif r1 == "crossing":
			w_occ += 1
			w_want = true
		elif r1 == "spout":
			if carried > 0.01:
				w_want = true
	var q1pt: Vector2 = Vector2(q1x, z_q)
	var front_at_q1: bool = false
	if front_si >= 0:
		var pf: Vector3 = p_arr[front_si]
		front_at_q1 = Vector2(pf.x - q1pt.x, pf.z - q1pt.y).length() < 0.55
	var cross_ok: bool = false
	if front_si >= 0 and front_at_q1:
		cross_ok = _vac_cross_ok(front_si, role_arr, p_arr, active_arr, intent_arr, z_main, q1x)
		if cross_ok:
			w_want = true
	var dir_now: int = 0
	if w_occ > 0:
		dir_now = -1
	elif e_occ_w > 0:
		dir_now = 1
	if dir_now != 0:
		_vac_cor_dir = dir_now
	else:
		var keep: bool = (_vac_cor_dir == -1 and w_want) or (_vac_cor_dir == 1 and e_want)
		if not keep:
			var pick: int = 0
			if w_want and e_want:
				pick = _vac_cor_turn if _vac_cor_turn != 0 else -1
			elif w_want:
				pick = -1
			elif e_want:
				pick = 1
			if pick != 0 and pick != _vac_cor_dir:
				_vac_cor_turn = -pick
			_vac_cor_dir = pick
	# --- per-carrier orders
	for si in range(n):
		if not bool(active_arr[si]):
			continue
		var sh2: Dictionary = shuttles[si]
		var r2: String = str(role_arr[si])
		var p2v: Vector3 = p_arr[si]
		if r2 == "west":
			var lane2: int = int(sh2.get("vac_lane", -1))
			var dt2: Vector3 = sh2.get("drop_target", Vector3.ZERO)
			var std2: bool = lane2 >= 0 and lane2 < CONVEYOR_LANES.size() and Vector2(dt2.x - _vac_drop_point(lane2).x, dt2.z - _vac_drop_point(lane2).z).length() < 0.5
			sh2["vac_dest"] = dt2
			sh2["vac_dest_kind"] = "drop"
			if std2:
				if bool(drop_col_arr[si]):
					sh2["vac_go"] = true
				else:
					sh2["vac_go"] = (_vac_cor_dir != 1)
			else:
				sh2["vac_go"] = true
		elif r2 == "east":
			sh2["vac_dest"] = Vector3(tail_pt.x, 0.0, tail_pt.y)
			sh2["vac_dest_kind"] = "queue"
			if p2v.z > z_main + 1.55:
				sh2["vac_go"] = true
			elif p2v.z >= stop_z:
				sh2["vac_go"] = (_vac_cor_dir == 1) or (p2v.x >= q1x - 0.3)
			else:
				sh2["vac_go"] = true
		elif r2 == "joiner":
			sh2["vac_dest"] = Vector3(tail_pt.x, 0.0, tail_pt.y)
			sh2["vac_dest_kind"] = "queue"
			var it2: int = int(intent_arr[si])
			if it2 == 0:
				# aligned with the tail column: only cross the corridor when nobody is passing near it
				var near_block: bool = false
				for jj in range(n):
					if jj == si or not bool(active_arr[jj]):
						continue
					var rjj: String = str(role_arr[jj])
					if rjj == "line" or rjj == "joiner" or rjj == "off" or rjj == "dump":
						continue
					var pjj: Vector3 = p_arr[jj]
					if pjj.z > band_lo and pjj.z < band_hi and absf(pjj.x - p2v.x) < _vac_min_sep() + 1.6:
						near_block = true
						break
				if p2v.z < band_lo:
					sh2["vac_go"] = not (p2v.z >= stop_z and near_block)
				else:
					sh2["vac_go"] = true
			else:
				var allow_j: bool = (_vac_cor_dir == it2) or (_vac_cor_dir == 0) or (it2 == 1 and p2v.x >= q1x - 0.3)
				if bool(band_arr[si]):
					sh2["vac_go"] = allow_j
				elif p2v.z < z_main - 0.65:
					sh2["vac_go"] = not (p2v.z >= stop_z and not allow_j)
				else:
					sh2["vac_go"] = true
		elif r2 == "spout":
			sh2["vac_dest"] = Vector3(CYCLONE_POS.x, 0.0, CYCLONE_POS.z)
			sh2["vac_dest_kind"] = "spout"
			sh2["vac_go"] = true
		elif r2 == "crossing":
			sh2["vac_dest"] = Vector3(CYCLONE_POS.x, 0.0, CYCLONE_POS.z)
			sh2["vac_dest_kind"] = "spout"
			sh2["vac_go"] = true
		elif r2 == "line":
			var my_idx: int = -1
			for pi in range(parts.size()):
				if int(parts[pi][1]) == si:
					my_idx = pi
					break
			var my_s: float = float(s_arr[si])
			if my_idx <= 0:
				var hp1: Vector2 = _vac_line_point_s(s2, s1, s2, dq, z_q, q1x)
				var d_q1: float = Vector2(p2v.x - hp1.x, p2v.z - hp1.y).length()
				if d_q1 > 0.32:
					sh2["vac_dest"] = Vector3(hp1.x, 0.0, hp1.y)
					sh2["vac_dest_kind"] = "queue"
					sh2["vac_go"] = true
				elif cross_ok:
					sh2["vac_dest"] = Vector3(CYCLONE_POS.x, 0.0, CYCLONE_POS.z)
					sh2["vac_dest_kind"] = "spout"
					sh2["vac_go"] = true
					sh2["vac_crossing"] = true
				else:
					sh2["vac_dest"] = Vector3(hp1.x, 0.0, hp1.y)
					sh2["vac_dest_kind"] = "queue"
					sh2["vac_go"] = false
			else:
				var s_ahead: float = float(parts[my_idx - 1][0])
				var s_t: float = maxf(s2, s_ahead - gap_line)
				var hp2: Vector2 = _vac_line_point_s(s_t, s1, s2, dq, z_q, q1x)
				sh2["vac_dest"] = Vector3(hp2.x, 0.0, hp2.y)
				sh2["vac_dest_kind"] = "queue"
				sh2["vac_go"] = my_s > s_t + 0.08


func _vac_plan_winddown(n: int, z_main: float) -> void:
	# Cyclone flow has stopped: every carrier calmly returns to its own parking slot. One mover at a
	# time (round robin) uses the corridor so there is never a head-on standoff; to_hopper carriers
	# still finish their drop run.
	for si in range(n):
		var sh: Dictionary = shuttles[si]
		var sn: Node3D = sh["node"]
		if not bool(sh.get("active", false)) or sn == null or not sn.visible:
			continue
		sh["vac_crossing"] = false
		var st: String = str(sh["state"])
		if st == "dumping":
			sh["vac_role"] = "dump"
			continue
		if st == "to_hopper":
			sh["vac_role"] = "west"
			sh["vac_dest"] = sh.get("drop_target", Vector3.ZERO)
			sh["vac_dest_kind"] = "drop"
			sh["vac_go"] = true
			continue
		sh["vac_role"] = "wind"
		sh["vac_dest_kind"] = "slot"
		var slot: Vector3 = _carrier_park_slot(si)
		sh["vac_dest"] = Vector3(slot.x, 0.0, slot.z)
		sh["vac_go"] = false
	# one mover at a time so wind-down never has a head-on corridor standoff; the current mover keeps
	# its turn while it is actually making progress, otherwise the turn passes on (round robin) so a
	# mover boxed in by a stationary neighbor never stalls the whole wind-down
	var chosen: int = -1
	var cur_ok: bool = false
	if _vac_wd_si >= 0 and _vac_wd_si < n and str(shuttles[_vac_wd_si].get("vac_role", "")) == "wind":
		var shc: Dictionary = shuttles[_vac_wd_si]
		var snc: Node3D = shc["node"]
		var slotc: Vector3 = _carrier_park_slot(_vac_wd_si)
		var pc: Vector3 = snc.position
		var home_c: bool = str(shc["state"]) == "parked" and Vector2(pc.x - slotc.x, pc.z - slotc.z).length() < 0.45
		if not home_c and Vector2(pc.x - _vac_wd_last_pos.x, pc.z - _vac_wd_last_pos.z).length() > 0.04:
			cur_ok = true
	if cur_ok:
		chosen = _vac_wd_si
	else:
		for off in range(n):
			var si2: int = ((_vac_wd_si + 1 + off) % n) if _vac_wd_si >= 0 else off
			var sh2: Dictionary = shuttles[si2]
			if str(sh2.get("vac_role", "")) != "wind":
				continue
			var sn2: Node3D = sh2["node"]
			var slot2: Vector3 = _carrier_park_slot(si2)
			var p2: Vector3 = sn2.position
			var home_ok: bool = str(sh2["state"]) == "parked" and Vector2(p2.x - slot2.x, p2.z - slot2.z).length() < 0.45
			if not home_ok:
				chosen = si2
				break
	_vac_wd_si = chosen
	if chosen >= 0:
		shuttles[chosen]["vac_go"] = true
		_vac_wd_last_pos = (shuttles[chosen]["node"] as Node3D).position
	else:
		_vac_wd_last_pos = Vector3.ZERO


func _vac_outbound_clears_for(px: float, pj: Vector3) -> bool:
	# An outbound carrier (-1 claim) no longer blocks an inbound run merging at column x = px once it
	# is on the shared street and already WEST of that column — the two then drive apart.
	var margin: float = maxf(2.2, 2.0 * _carrier_half_width() + 1.0)
	if not _vac_carrier_in_street(pj):
		return false
	return pj.x < px - margin


func _vac_wait_hold(si: int, p: Vector3) -> Vector3:
	# Off-street standby point (north of the shared apron street, no street crossing needed): a carrier
	# leaving its hopper bay pulls into the pocket on its own bay column; a carrier at its parking slot
	# pulls up on its OWN slot column (unique per carrier) instead of idling inside the slot.
	var px: float = _carrier_park_slot(si).x
	var dx: float = _hopper_drop_point(si).x
	var col_x: float = dx if absf(p.x - dx) < absf(p.x - px) else px
	return Vector3(col_x, 0.0, _vac_hold_z())


func _vac_queue_slot_free(si: int, dest: Vector3, gap: float) -> bool:
	# True when no other active carrier is already parked near the destination slot.
	var n: int = mini(_carrier_count(), shuttles.size())
	for j in range(n):
		if j == si:
			continue
		var shj: Dictionary = shuttles[j]
		if not bool(shj.get("active", false)):
			continue
		var snj: Node3D = shj["node"]
		if snj == null or not snj.visible:
			continue
		var pj: Vector3 = snj.position
		if Vector2(pj.x - dest.x, pj.z - dest.z).length() < gap * 0.82:
			return false
	return true


func _rebuild_shuttle_entity() -> void:
	for si in range(shuttles.size()):
		_rebuild_shuttle_entity_for(si)


func _add_carrier_crawler_track(parent: Node3D, tx: float, z0: float, z1: float, t_h: float, t_w: float, mats: Dictionary, guard: bool, nm: String) -> Node3D:
	# Streamlined crawler track (무한궤도) in metre units: ONE merged wrapped track band ArrayMesh (solid
	# loop + spaced grouser cleats + rubber pads) replaces the 69 loose shoe/cleat boxes, plus a
	# faceted octagonal drive sprocket, front idler, hubs, two bottom rollers, track frame beam and
	# safety-yellow top guard plate -> 9 draw calls per track (18 per carrier, was 138).
	# Bottom of the track sits exactly at local y = 0 (carrier origin = terrain contact point).
	var shoe_m: Material = mats["shoe"]
	var rubber_m: Material = mats["rubber"]
	var sprocket_m: Material = mats["sprocket"]
	var hub_m: Material = mats["hub"]
	var guard_m: Material = mats["guard"]
	var R: float = t_h * 0.5
	var zc0: float = z0 + R
	var zc1: float = z1 - R
	var root := _node(parent, nm, Vector3(tx, 0.0, 0.0))
	_add_crawler_track_band(root, z0, z1, t_h, t_w, maxf(0.018, t_h * 0.085), shoe_m, rubber_m, "TrackBand")
	_add_cyl(root, R * 0.72, R * 0.72, t_w * 0.80, 8, Vector3(0.0, R, zc1), sprocket_m, Vector3(0.0, 0.0, PI * 0.5))
	_add_cyl(root, R * 0.30, R * 0.30, t_w * 0.96, 10, Vector3(0.0, R, zc1), hub_m, Vector3(0.0, 0.0, PI * 0.5))
	_add_cyl(root, R * 0.70, R * 0.70, t_w * 0.80, 12, Vector3(0.0, R, zc0), sprocket_m, Vector3(0.0, 0.0, PI * 0.5))
	_add_cyl(root, R * 0.30, R * 0.30, t_w * 0.96, 10, Vector3(0.0, R, zc0), hub_m, Vector3(0.0, 0.0, PI * 0.5))
	for ri in range(2):
		var rz: float = lerpf(zc0 + R * 0.55, zc1 - R * 0.55, float(ri))
		_add_cyl(root, R * 0.34, R * 0.34, t_w * 0.84, 10, Vector3(0.0, R * 0.45, rz), sprocket_m, Vector3(0.0, 0.0, PI * 0.5))
	_add_box(root, Vector3(t_w * 0.56, R * 0.62, (zc1 - zc0) + R * 0.6), Vector3(0.0, R * 0.95, (zc0 + zc1) * 0.5), sprocket_m)
	if guard:
		_add_box(root, Vector3(t_w * 1.08, 0.035, (zc1 - zc0) + R * 0.9), Vector3(0.0, t_h + 0.035, (zc0 + zc1) * 0.5), guard_m)
	for c in root.get_children():
		if c is MeshInstance3D:
			(c as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return root


func _rebuild_shuttle_entity_for(si: int) -> void:
	if si < 0 or si >= shuttles.size():
		return
	var sh: Dictionary = shuttles[si]
	var sn: Node3D = sh["node"]
	if sn == null:
		return
	for c in sn.get_children():
		sn.remove_child(c)
		c.queue_free()
	var wh: Array = []
	sh["wheels"] = wh
	sh["bed"] = null
	sh["load_mesh"] = null
	sh["beacon"] = null
	sh["body"] = null
	sh["idx_built"] = container_idx
	sh["spawned"] = false
	sh["home_ready"] = false
	sh["tilt_ready"] = false
	if container_idx < 2:
		sn.visible = false
		return
	var kind: int = container_idx
	var is_cart: bool = kind == 4
	var is_tracked_hauler: bool = kind == 2 or kind == 3
	var body: Node3D = _node(sn, "Body")
	sh["body"] = body
	var sc: float = _carrier_scale()
	body.scale = Vector3(sc, sc, sc)
	# Real CC0 PBR materials: painted yellow/steel frame, scratched bare steel, crawler tracks
	var frame_m: Material = _mat_painted_yellow if kind <= 3 else (_mat_painted_blue if is_cart else _mat_painted_dark)
	var tray_m: Material = _mat_painted_yellow if kind <= 3 else (_painted(Color(0.20, 0.42, 0.68), 0.20, 0.40, 2.6, false) if is_cart else _painted(Color(0.84, 0.40, 0.08), 0.18, 0.42, 2.6, false))
	var inner_m: Material = _mat_painted_dark
	var steel_m: Material = _mat_steel_bare
	var beacon_m: StandardMaterial3D = _emissive(Color(1.0, 0.62, 0.08), Color(1.0, 0.5, 0.05), 2.0)
	# --- twin crawler tracks (무한궤도) on every carrier tier (500kg mini / 1.5t large / 3.0t cart / 6.0t dumper)
	var tracks_m: Dictionary = {
		"shoe": _mat_painted_dark, "rubber": _vm_mat_tire, "sprocket": _mat_gunmetal,
		"hub": _mat_steel_light, "guard": _mat_painted_yellow if kind <= 3 else _mat_painted_dark,
	}
	var t_h: float = 0.42 if kind == 2 else (0.50 if kind == 3 else (0.46 if is_cart else 0.56))
	var t_w: float = 0.26 if kind == 2 else (0.34 if kind == 3 else (0.30 if is_cart else 0.38))
	var tx: float = 0.54 if kind == 2 else (0.68 if kind == 3 else (0.62 if is_cart else 0.78))
	var tz0: float = -0.80 if kind == 2 else (-1.22 if kind == 3 else (-1.04 if is_cart else -1.42))
	var tz1: float = 0.80 if kind == 2 else (1.22 if kind == 3 else (1.04 if is_cart else 1.42))
	_add_carrier_crawler_track(body, -tx, tz0, tz1, t_h, t_w, tracks_m, true, "TrackL")
	_add_carrier_crawler_track(body, tx, tz0, tz1, t_h, t_w, tracks_m, true, "TrackR")
	# steel hull beam + frame housing sitting on the crawler frames
	_add_box(body, Vector3(tx * 2.0 - 0.10, 0.12, 1.34 if kind == 2 else (2.02 if kind == 3 else (1.78 if is_cart else 2.36))), Vector3(0.0, t_h + 0.05, 0.0), steel_m)
	_add_box(body, Vector3(0.72, 0.16, 0.86), Vector3(0.0, t_h + 0.14, -0.06 if kind == 2 else 0.0), frame_m)
	var beacon: MeshInstance3D = null
	if is_tracked_hauler:
		# tracked carrier (500kg mini / 1.5t large): towing drawbar up front, amber beacon on the rear deck
		_add_box(body, Vector3(0.10, 0.08, 0.34), Vector3(0.0, t_h + 0.02, 0.92 if kind == 2 else 1.36), steel_m)
		_add_cyl(body, 0.04, 0.04, 0.09, 8, Vector3(0.0, t_h + 0.26, -0.50), steel_m)
		beacon = _add_cyl(body, 0.05, 0.06, 0.11, 10, Vector3(0.0, t_h + 0.36, -0.50), beacon_m)
	elif not is_cart:
		# 6.0t medium track dumper: steel operator guard frame, beacon and twin front work lights
		for gx2 in [-0.5, 0.5]:
			_add_cyl(body, 0.035, 0.035, 0.9, 8, Vector3(gx2, t_h + 0.62, 0.92), steel_m)
		_add_box(body, Vector3(1.3, 0.07, 0.09), Vector3(0.0, t_h + 1.08, 0.92), frame_m)
		beacon = _add_cyl(body, 0.06, 0.075, 0.14, 10, Vector3(0.0, t_h + 1.2, 0.86), beacon_m)
		for xo4 in [-0.42, 0.42]:
			_add_box(body, Vector3(0.2, 0.13, 0.05), Vector3(xo4, t_h + 0.34, 1.28), _emissive(Color(1.0, 0.96, 0.86), Color(1.0, 0.94, 0.8), 1.6))
	else:
		# 3.0t crawler electric dump cart with battery pack, console & headlights
		_add_box(body, Vector3(0.66, 0.36, 0.44), Vector3(0.0, t_h + 0.22, -0.82), _mat_painted_blue)
		_add_box(body, Vector3(0.56, 0.10, 0.06), Vector3(0.0, t_h + 0.44, -1.02), _mat_painted_steel)
		for xo3 in [-0.24, 0.24]:
			_add_cyl(body, 0.02, 0.02, 0.36, 8, Vector3(xo3, t_h + 0.52, -0.94), steel_m)
		_add_cyl(body, 0.028, 0.028, 0.56, 10, Vector3(0.0, t_h + 0.70, -0.94), _vm_mat_grip, Vector3(0.0, 0.0, PI * 0.5))
		beacon = _add_cyl(body, 0.055, 0.07, 0.13, 10, Vector3(0.0, t_h + 0.56, -0.60), beacon_m)
		for xo4 in [-0.34, 0.34]:
			_add_box(body, Vector3(0.18, 0.12, 0.05), Vector3(xo4, t_h + 0.18, 1.02), _emissive(Color(1.0, 0.96, 0.86), Color(1.0, 0.94, 0.8), 1.6))
	sh["beacon"] = beacon
	# Tipping bed: pivot at the rear (-Z), dumps toward local +Z (the direction the unit faces)
	var bed_y: float = t_h + 0.18
	var bed: Node3D = _node(body, "BedPivot", Vector3(0.0, bed_y, -0.52 if kind == 2 else (-0.82 if kind == 3 else (-0.62 if is_cart else -0.96))))
	sh["bed"] = bed
	var bw: float = 0.88 if kind == 2 else (1.16 if kind == 3 else (1.0 if is_cart else 1.36))
	var bl: float = 1.06 if kind == 2 else (1.50 if kind == 3 else (1.22 if is_cart else 1.76))
	var bh: float = 0.38 if kind == 2 else (0.46 if kind == 3 else (0.44 if is_cart else 0.52))
	var bz0: float = 0.02
	_add_box(bed, Vector3(bw, 0.045, bl), Vector3(0.0, bz0, 0.5 * bl), inner_m)
	_add_box(bed, Vector3(bw, bh, 0.045), Vector3(0.0, bz0 + bh * 0.5, 0.022), tray_m)
	_add_box(bed, Vector3(bw, bh, 0.045), Vector3(0.0, bz0 + bh * 0.5, bl - 0.022), tray_m)
	_add_box(bed, Vector3(0.045, bh, bl), Vector3(-bw * 0.5 + 0.022, bz0 + bh * 0.5, 0.5 * bl), tray_m)
	_add_box(bed, Vector3(0.045, bh, bl), Vector3(bw * 0.5 - 0.022, bz0 + bh * 0.5, 0.5 * bl), tray_m)
	# steel angle-iron rim around the top lip
	_add_box(bed, Vector3(bw + 0.05, 0.05, 0.06), Vector3(0.0, bz0 + bh, 0.03), steel_m)
	_add_box(bed, Vector3(bw + 0.05, 0.05, 0.06), Vector3(0.0, bz0 + bh, bl - 0.03), steel_m)
	_add_box(bed, Vector3(0.06, 0.05, bl), Vector3(-bw * 0.5 + 0.03, bz0 + bh, 0.5 * bl), steel_m)
	_add_box(bed, Vector3(0.06, 0.05, bl), Vector3(bw * 0.5 - 0.03, bz0 + bh, 0.5 * bl), steel_m)
	# woodchip load mound inside the tipping bed (real CC0 woodchip PBR, scaled by load fraction)
	var chip_m: Material = _woodchip_mat(1.9, false, 1.6)
	var lm: MeshInstance3D = _add_box(bed, Vector3(bw - 0.14, 0.34, bl - 0.16), Vector3(0.0, bz0 + 0.16, 0.5 * bl), chip_m)
	lm.visible = false
	sh["load_mesh"] = lm
	# soft contact shadow blob under the unit
	_add_blob_child(body, Vector2(1.9, 2.3) if kind == 2 else (Vector2(2.5, 3.2) if kind == 3 else (Vector2(2.3, 2.9) if is_cart else Vector2(2.9, 3.8))), Vector3(0.0, 0.012 / sc, 0.05), 0.5)
	sn.visible = si < _carrier_count()
	_apply_shadow_policy(sn)


func _machine_hopper_center(mi: int) -> Vector3:
	if mi >= 0 and mi < conv_machines.size():
		return conv_machines[mi]["hopper_pos"]
	return Vector3(BELT_INTAKE.x, 0.0, HOPPER_CENTER_Z)


func _active_hopper_machines() -> Array:
	var out: Array = []
	var cnt: int = mini(_unlocked_lanes(), conv_machines.size())
	for mi in range(maxi(1, cnt)):
		out.append(mi)
	return out


func _hopper_drop_point(si: int) -> Vector3:
	# Standing spot where carrier `si` tips its load into its assigned hopper `_carrier_lane(si)` (just
	# west of the hopper funnel, 3.2 m from the hopper centre -> the tipping bed stays clear of the wall).
	var hp: Vector3 = _machine_hopper_center(_carrier_lane(si))
	return Vector3(hp.x - 3.2, 0.0, VAC_DROP_Z)


func _feed_belt(mi: int, amt: float) -> void:
	# Strict per-hopper belt feed: chips entering hopper `mi` only join lane `mi`'s own belt stream
	# (poured_total + lanes[mi].pending -> lanes[mi].packets -> Truck `mi`). No cross-lane spillover.
	if amt <= 0.0 or mi < 0 or mi >= lanes.size():
		return
	var ln: Dictionary = lanes[mi]
	poured_total += amt
	ln["pending"] = float(ln["pending"]) + amt
	ln["kick"] = 1.2
	_mark_meta_dirty()


func _launch_shuttle(si: int) -> void:
	if si < 0 or si >= shuttles.size():
		return
	if container_idx < 2 or si >= _carrier_count() or carried <= 0.0:
		return
	var sh: Dictionary = shuttles[si]
	if str(sh["state"]) != "parked":
		return
	sh["load"] = carried
	carried = 0.0
	sh["state"] = "to_hopper"
	sh["dump_t"] = 0.0
	sh["feeding"] = false
	# dynamic hopper dispatch: pick the best available unlocked hopper at launch time
	sh["vac_crossing"] = false
	var pick_lane: int = _vac_choose_lane(si) if _vac_mode() else _carrier_lane(si)
	sh["lane"] = pick_lane
	sh["vac_lane"] = pick_lane if _vac_mode() else -1
	sh["drop_target"] = _vac_drop_point(pick_lane) if _vac_mode() else _hopper_drop_point(si)
	sh["ticket"] = -1
	_launch_seq_n += 1
	sh["launch_seq"] = _launch_seq_n
	# vacuum fleet rotation: once the carrier under the cyclone spout leaves with its load, the NEXT
	# ready carrier takes the spout spot; the launched carrier goes back to its own parking slot after
	# dumping (in active cyclone flow it skips the parking slot and re-joins the spout queue directly)
	if _vac_mode():
		var n_v: int = maxi(1, _carrier_count())
		_vac_turn = (si + 1) % n_v
		sh["home"] = _carrier_park_slot(si)
		sh["vac_claim"] = 0
		sh["vac_in_band"] = false
		sh["vac_go"] = false
	var lane_l: int = int(sh.get("lane", _carrier_lane(si)))
	_show_toast(_t("🚚 캐리어 %d가 %s을 싣고 %d호기 투입구로 출발!" % [si + 1, _fmt_mass(float(sh["load"])), lane_l + 1], "🚚 Carrier #%d hauling %s to Hopper #%d!" % [si + 1, _fmt_mass(float(sh["load"])), lane_l + 1]), "")
	_mark_meta_dirty()
	_refresh_hud()


func _dig_burst_at_hopper(mi: int) -> void:
	var hp: Vector3 = _machine_hopper_center(mi)
	var gy: float = _get_height_at(hp.x, hp.z)
	_fire_gpu_dig_burst(hp.x, gy + 1.25, hp.z, false)
	_spawn_burst(hp.x, gy + 1.35, hp.z, 5, false)


func _shuttle_ground_y(x: float, z: float) -> float:
	# Autonomous tracked carriers stay on FLAT CONCRETE: the floor is y = 0 and only a low skirt
	# (<= 0.5 m) may lift the tracks slightly — they never climb the steep woodchip pile.
	var gy: float = _get_height_at(x, z)
	gy = maxf(gy, _get_height_at(x + 0.45, z))
	gy = maxf(gy, _get_height_at(x - 0.45, z))
	gy = maxf(gy, _get_height_at(x, z + 0.45))
	gy = maxf(gy, _get_height_at(x, z - 0.45))
	return clampf(gy, 0.0, 0.5)


func _align_node_to_terrain(node: Node3D, px: float, pz: float, yaw_c: float, hl: float, hw: float, dt: float, snap: bool = false) -> Vector3:
	# 4-point terrain sampling (front, back, left, right of the crawler footprint) EVERY frame: the
	# machine bottom sits flush on the terrain surface (average height, zero air gap / zero clipping)
	# and its pitch (front-back slope) + roll (left-right slope) follow the local slope normal so the
	# crawler tracks naturally hug the woodchip mountain while it climbs, turns or works.
	# Returns Vector3(pitch_rad, roll_rad, avg_surface_y).
	var fwd := Vector3(sin(yaw_c), 0.0, cos(yaw_c))
	var right := Vector3(cos(yaw_c), 0.0, -sin(yaw_c))
	var hf: float = _get_height_at(px + fwd.x * hl, pz + fwd.z * hl)
	var hb: float = _get_height_at(px - fwd.x * hl, pz - fwd.z * hl)
	var hr: float = _get_height_at(px + right.x * hw, pz + right.z * hw)
	var hlf: float = _get_height_at(px - right.x * hw, pz - right.z * hw)
	var avg_y: float = (hf + hb + hr + hlf) * 0.25
	var slope_f: float = (hf - hb) / (2.0 * hl)
	var slope_r: float = (hr - hlf) / (2.0 * hw)
	var pitch_a: float = -atan(slope_f)
	var roll_a: float = atan(slope_r)
	# exact surface normal from the 4-point gradient, then an orthonormal frame whose local +Z follows
	# the heading yaw and whose local +Y is the terrain normal -> the tracks hug the woodchip surface.
	var grad: Vector3 = fwd * slope_f + right * slope_r
	var up_n: Vector3 = Vector3(-grad.x, 1.0, -grad.z).normalized()
	var x_axis: Vector3 = up_n.cross(fwd).normalized()
	var z_axis: Vector3 = x_axis.cross(up_n).normalized()
	var target: Basis = Basis(x_axis, up_n, z_axis).orthonormalized()
	var pos := Vector3(px, node.position.y, pz)
	if snap:
		node.transform.basis = target
		pos.y = avg_y
	else:
		var cur: Basis = node.transform.basis.orthonormalized()
		node.transform.basis = cur.slerp(target, 1.0 - exp(-7.0 * dt))
		pos.y += (avg_y - pos.y) * (1.0 - exp(-12.0 * dt))
	node.position = pos
	return Vector3(pitch_a, roll_a, avg_y)


func _align_carrier_slope(sh: Dictionary, dt: float, snap: bool = false) -> void:
	# Autonomous carriers stay LEVEL on flat concrete (y = 0 / gentle skirt <= 0.5 m): no roller-coaster
	# pitch/roll climbing up the 44 m woodchip face — only the heading yaw is kept in the basis.
	var sn: Node3D = sh["node"]
	var gy: float = _shuttle_ground_y(sn.position.x, sn.position.z)
	sh["pitch"] = 0.0
	sh["roll"] = 0.0
	sh["ground_y"] = gy
	var target: Basis = Basis(Vector3.UP, float(sh.get("yaw", 0.0)))
	var pos: Vector3 = sn.position
	if snap:
		sn.transform.basis = target
		pos.y = gy
	else:
		var cur: Basis = sn.transform.basis.orthonormalized()
		sn.transform.basis = cur.slerp(target, 1.0 - exp(-7.0 * dt))
		pos.y += (gy - pos.y) * (1.0 - exp(-12.0 * dt))
	sn.position = pos


func _mover_toward(node: Node3D, target: Vector3, speed: float, dt: float, stop_r: float, wheels: Array = []) -> bool:
	# Horizontal steering only: terrain height + slope alignment are applied by _align_carrier_slope().
	var p: Vector3 = node.position
	var dx: float = target.x - p.x
	var dz: float = target.z - p.z
	var d: float = sqrt(dx * dx + dz * dz)
	if d <= stop_r:
		return true
	var step: float = minf(speed * dt, d)
	var arrived: bool = (d - step) <= stop_r
	p.x = target.x if arrived else p.x + (dx / maxf(d, 0.0001)) * step
	p.z = target.z if arrived else p.z + (dz / maxf(d, 0.0001)) * step
	node.position = p
	for wg in wheels:
		var wn: Node3D = wg
		var wr: Vector3 = wn.rotation
		wr.x += step / 0.30
		wn.rotation = wr
	return arrived


func _steer_carrier_toward(sh: Dictionary, tx: float, tz: float, dt: float) -> void:
	var sn: Node3D = sh["node"]
	var dx: float = tx - sn.position.x
	var dz: float = tz - sn.position.z
	if dx * dx + dz * dz > 0.01:
		# slow, gentle rail-like steering (was 7.0 — snapped around and looked erratic)
		sh["yaw"] = lerp_angle(float(sh.get("yaw", 0.0)), atan2(dx, dz), 1.0 - exp(-2.2 * dt))


func _drive_carrier(sh: Dictionary, tx: float, tz: float, speed: float, dt: float, stop_r: float) -> bool:
	# Natural tracked-carrier driving (NO sideways crab-sliding): the carrier FIRST turns smoothly on
	# its tracks toward the target heading (bounded turn rate), and only then drives FORWARD along its
	# own local +Z heading. While the heading error is large it pivots in place instead of sliding.
	# APRON ROUTING: carriers follow the fixed flat-concrete L-lanes (`_carrier_waypoint`) — a main
	# street at z = 5.6 across the whole apron, straight drop columns west of each hopper, the slot
	# columns, and the south cyclone waypoint (20, 5.9) — so they never cut through a hopper body, the
	# low belt intakes, the hose reel, the cyclone tank or the woodchip pile.
	var sn: Node3D = sh["node"]
	var px: float = sn.position.x
	var pz: float = sn.position.z
	var dx: float = tx - px
	var dz: float = tz - pz
	var d: float = sqrt(dx * dx + dz * dz)
	if d <= stop_r:
		return true
	var wp_c: Vector2 = _carrier_waypoint(px, pz, tx, tz, int(sh.get("si", -1)))
	var steer_x: float = wp_c.x
	var steer_z: float = wp_c.y
	var want: float = atan2(steer_x - px, steer_z - pz)
	var yaw_c: float = float(sh.get("yaw", 0.0))
	var err: float = wrapf(want - yaw_c, -PI, PI)
	var max_turn: float = 5.2 * dt
	var turned: float = clampf(err, -max_turn, max_turn)
	yaw_c = wrapf(yaw_c + turned, -PI, PI)
	sh["yaw"] = yaw_c
	err = wrapf(want - yaw_c, -PI, PI)
	var align: float = cos(err)
	if align < 0.78:
		# tracked carrier: pivot crisply in place on its tracks until it faces the lane (error > ~39 deg),
		# then drive straight forward — it never sweeps a wide arc into a hopper while turning
		return false
	var step: float = minf(speed * dt * align, d)
	var fwd := Vector3(sin(yaw_c), 0.0, cos(yaw_c))
	var arrived: bool = (d - step) <= stop_r
	if _vac_mode():
		# anti-overlap guard in vacuum mode: never step into another carrier's footprint
		var nx_g: float = tx if arrived else sn.position.x + fwd.x * step
		var nz_g: float = tz if arrived else sn.position.z + fwd.z * step
		if _vac_carrier_spot_blocked(int(sh.get("si", -1)), nx_g, nz_g):
			return false
	if arrived:
		sn.position = Vector3(tx, sn.position.y, tz)
	else:
		sn.position = Vector3(sn.position.x + fwd.x * step, sn.position.y, sn.position.z + fwd.z * step)
	for wg in sh["wheels"]:
		var wn: Node3D = wg
		var wr: Vector3 = wn.rotation
		wr.x += step / 0.30
		wn.rotation = wr
	return arrived


func _vac_generic_waypoint(px: float, pz: float, gx: float, gz: float, z_main: float) -> Vector2:
	# Arbitrary goal (test / scripted drop targets): L-route via the main corridor.
	if pz < z_main - 0.9 and absf(px - gx) > 0.9:
		return Vector2(px, z_main)
	if absf(pz - z_main) < 1.3 and absf(px - gx) > 0.9:
		return Vector2(gx, z_main)
	return Vector2(gx, gz)


func _carrier_waypoint(px: float, pz: float, gx: float, gz: float, si: int = -1) -> Vector2:
	# Vacuum-flow comb routing (shortest clean obstacle-free path):
	#   - to_hopper : spout column -> main corridor (z = Z_MAIN) west -> lane drop corner -> north up
	#                 the lane's entry column to the drop bay
	#   - returning : dump bay -> dq west to the lane's exit column -> south -> corridor east ->
	#                 turn south into the assigned tail point of the staging line
	#   - joiner    : parking slot column -> corridor -> assigned tail point of the staging line
	#   - line      : along the staging polyline; the front crosses the junction (20, Z_MAIN) to the spout
	#   - wind      : wind-down -> corridor -> own parking slot column
	if _vac_mode() and si >= 0 and si < shuttles.size():
		var sh: Dictionary = shuttles[si]
		var z_main: float = _vac_z_main()
		var role: String = str(sh.get("vac_role", ""))
		var st: String = str(sh.get("state", ""))
		if role == "wind":
			if pz < z_main - 0.65:
				if absf(px - gx) < 0.6:
					return Vector2(gx, gz)
				return Vector2(px, z_main)
			if absf(px - gx) > 0.55:
				return Vector2(gx, z_main)
			return Vector2(gx, gz)
		if role == "west":
			var lane: int = int(sh.get("vac_lane", -1))
			if lane >= 0 and lane < CONVEYOR_LANES.size():
				var dp: Vector3 = _vac_drop_point(lane)
				var dt: Vector3 = sh.get("drop_target", dp)
				if Vector2(dt.x - dp.x, dt.z - dp.z).length() < 0.5:
					var xd: float = dp.x
					var zd: float = dp.z
					if pz < z_main - 0.65:
						if absf(px - CYCLONE_POS.x) <= 1.3:
							return Vector2(CYCLONE_POS.x, z_main)
						return Vector2(xd, zd)
					if absf(px - xd) < 0.62:
						return Vector2(xd, zd)
					return Vector2(xd, z_main)
			return _vac_generic_waypoint(px, pz, gx, gz, z_main)
		if role == "east" or role == "joiner":
			if role == "east":
				var lane2: int = int(sh.get("vac_lane", -1))
				if lane2 >= 0 and lane2 < CONVEYOR_LANES.size():
					var xd2: float = _vac_drop_point(lane2).x
					var xe2: float = xd2 - _vac_exit_dx()
					if pz < z_main - 0.65:
						if absf(px - xe2) >= 0.55 and pz < -1.0:
							return Vector2(xe2, _vac_drop_z())
						return Vector2(xe2, z_main)
				if pz < z_main - 0.65:
					return Vector2(px, z_main)
			else:
				if pz < z_main - 0.65:
					return Vector2(px, z_main)
			if pz > z_main + 1.1:
				return Vector2(gx, gz)
			if absf(gx - px) > 0.5:
				return Vector2(gx, z_main)
			return Vector2(gx, gz)
		if Vector2(gx - CYCLONE_POS.x, gz - CYCLONE_POS.z).length() < 1.3:
			if pz > z_main + 0.5 and absf(px - CYCLONE_POS.x) > 0.5:
				return Vector2(CYCLONE_POS.x, z_main)
			return Vector2(gx, gz)
		return Vector2(gx, gz)
	# Fixed flat-apron road graph for the tracked carriers:
	#   - main street: z = 5.6 spanning the whole apron (x -58..84; clear of hoppers, belts, reel, tank, pile)
	#   - carrier slots (9 slots on z = -9, x -54..48) and hopper drop points (lx-3.2, -2.55) sit on their
	#     own straight columns -> off-street carriers first return to the street in their current column
	#   - the cyclone spout pocket (reel west, hopper 3 north-west) is entered / left ONLY along
	#     x = 20 (south waypoint 20, 5.9 <-> spout 20, 1.8)
	#   - the staging queue lane runs EAST along z = VAC_QUEUE_Z (9.0): queued carriers slide straight
	#     along the lane, the head cuts from its slot straight to the spout waypoint (20, 5.9)
	var st_z: float = 5.6
	var cyc_wp := Vector2(CYCLONE_POS.x, 5.9)
	var goal_is_cyc: bool = Vector2(gx - CYCLONE_POS.x, gz - CYCLONE_POS.z).length() < 1.2
	var col_x: float = gx
	if goal_is_cyc:
		col_x = CYCLONE_POS.x
		if pz > 8.2 and px >= CYCLONE_POS.x - 0.5:
			# queue head: head straight for the spout waypoint, then down the pocket column
			if Vector2(px - cyc_wp.x, pz - cyc_wp.y).length() > 0.9:
				return cyc_wp
	elif pz > VAC_QUEUE_Z - 0.8 and gz > VAC_QUEUE_Z - 0.8 and px > CYCLONE_POS.x - 0.5 and gx > CYCLONE_POS.x - 0.5:
		# inside the staging queue lane: drive straight along the lane to the assigned slot
		return Vector2(gx, gz)
	else:
		var d_cyc: float = Vector2(px - CYCLONE_POS.x, pz - CYCLONE_POS.z).length()
		if pz < 5.3 and d_cyc < 5.2:
			# inside the cyclone pocket: exit south through the waypoint first
			if Vector2(px - cyc_wp.x, pz - cyc_wp.y).length() > 0.8:
				return cyc_wp
	# off-street (slot column / drop column): return to the main street in this column
	if absf(pz - st_z) > 0.9 and absf(px - col_x) > 0.9:
		return Vector2(px, st_z)
	# on the street: travel along it to the goal column
	if absf(px - col_x) > 0.8:
		return Vector2(col_x, st_z)
	# aligned with the goal column: straight in to the goal
	return Vector2(gx, gz)


func _update_shuttle(dt: float) -> void:
	if shuttles.is_empty():
		return
	_vac_transfer_amt = 0.0
	var cap: float = maxf(1.0, _carry_cap())
	var fwd: Vector3 = Vector3(-sin(yaw), 0.0, -cos(yaw))
	var right: Vector3 = Vector3(cos(yaw), 0.0, -sin(yaw))
	var active_n: int = _carrier_count()
	for si_a in range(shuttles.size()):
		shuttles[si_a]["active"] = si_a < active_n
	var vac_on: bool = _vac_mode()
	var vac_flow: bool = vac_on and _vac_flow_active()
	if vac_on:
		_vac_plan(vac_flow)
	else:
		for si_r in range(shuttles.size()):
			var sh_r: Dictionary = shuttles[si_r]
			sh_r["vac_go"] = false
			sh_r["vac_claim"] = 0
			sh_r["vac_in_band"] = false
			sh_r["vac_role"] = ""
	for si in range(shuttles.size()):
		var sh: Dictionary = shuttles[si]
		var sn: Node3D = sh["node"]
		if sn == null:
			continue
		var is_active: bool = si < active_n
		sh["active"] = is_active
		if not is_active:
			if float(sh["load"]) > 0.0:
				# lane locked or carrier swapped away mid-trip: return the chips to the player's carry
				# (only what fits; any overflow stays in the carrier so no kg is ever created or lost)
				var room_i: float = maxf(0.0, _carry_cap() - carried)
				var give_i: float = minf(room_i, float(sh["load"]))
				carried += give_i
				sh["load"] = float(sh["load"]) - give_i
			if float(sh["load"]) <= 0.0001:
				sh["load"] = 0.0
				sh["state"] = "parked"
				sh["dump_t"] = 0.0
				sh["feeding"] = false
				sn.visible = false
			continue
		if int(sh["idx_built"]) != container_idx:
			_rebuild_shuttle_entity_for(si)
			sn = sh["node"]
		sn.visible = true
		var beacon: MeshInstance3D = sh["beacon"]
		if beacon != null:
			beacon.visible = int(floor(model_t * 6.0)) % 2 == 0
		var state: String = str(sh["state"])
		var snap_now: bool = false
		if state == "parked":
			# Flat-concrete slot: non-vacuum mode -> own parking slot; cyclone flow -> spout / staging
			# queue destination assigned this frame by `_vac_plan` (zero idle waiting in the slots).
			var side_p: Vector3 = _carrier_park_slot(si)
			var drive_to: Vector3 = Vector3(side_p.x, _shuttle_ground_y(side_p.x, side_p.z), side_p.z)
			var can_drive: bool = true
			if vac_on:
				can_drive = bool(sh.get("vac_go", false))
				var vd: Vector3 = sh.get("vac_dest", side_p)
				drive_to = Vector3(vd.x, _shuttle_ground_y(vd.x, vd.z), vd.z)
			else:
				var s0: Vector3 = _carrier_slot(si)
				drive_to = Vector3(s0.x, _shuttle_ground_y(s0.x, s0.z), s0.z)
			if not bool(sh["spawned"]) or not bool(sh["home_ready"]):
				sh["spawned"] = true
				sh["home_ready"] = true
				var spawn_v: Vector3 = Vector3(side_p.x, _shuttle_ground_y(side_p.x, side_p.z), side_p.z)
				sh["home"] = spawn_v
				sh["yaw"] = atan2(PILE_CENTER.x - spawn_v.x, PILE_CENTER.y - spawn_v.z)
				sn.position = spawn_v
				snap_now = true
			else:
				sh["home"] = drive_to
				var node_flat := Vector2(sn.position.x, sn.position.z)
				if node_flat.distance_to(Vector2(drive_to.x, drive_to.z)) > 0.30:
					if can_drive:
						var appr_spd: float = 4.6 * CARRIER_SPEED_MULT if vac_on else 3.2 * CARRIER_SPEED_MULT
						_drive_carrier(sh, drive_to.x, drive_to.z, appr_spd, dt, 0.28)
				else:
					# resting carrier: face the woodchip pile calmly (pivot in place only).
					# Vacuum flow: the carrier under the spout already faces the exit (south) so it pulls
					# out the instant it is full; staging-line carriers face the next point ahead.
					var face_yaw: float = atan2(PILE_CENTER.x - sn.position.x, PILE_CENTER.y - sn.position.z)
					if vac_on:
						var vr: String = str(sh.get("vac_role", ""))
						if vr == "spout":
							face_yaw = 0.0
						elif vr == "line" or vr == "joiner":
							var ddx: float = drive_to.x - sn.position.x
							var ddz: float = drive_to.z - sn.position.z
							if ddx * ddx + ddz * ddz > 0.09:
								face_yaw = atan2(ddx, ddz)
					sh["yaw"] = lerp_angle(float(sh["yaw"]), face_yaw, 1.0 - exp(-2.4 * dt))
		elif state == "to_hopper":
			# natural tracked drive: turn smoothly toward the hopper FIRST, then pull forward along heading
			# (vacuum flow: driven by the planner's vac_go; hand-tool mode: wait while another carrier is
			# still using the same hopper bay so two carriers never overlap on a shared bay column)
			var can_go_t: bool = bool(sh.get("vac_go", true)) if vac_flow else (not _carrier_bay_busy(si))
			if can_go_t:
				var dtgt: Vector3 = sh["drop_target"]
				var arrived_t: bool = _drive_carrier(sh, dtgt.x, dtgt.z, 4.5 * CARRIER_SPEED_MULT, dt, 0.35)
				if arrived_t:
					sh["state"] = "dumping"
					sh["dump_t"] = 0.0
					sh["feeding"] = false
		elif state == "dumping":
			var mi: int = clampi(int(sh.get("lane", _carrier_lane(si))), 0, maxi(0, lanes.size() - 1))
			var hp2: Vector3 = _machine_hopper_center(mi)
			var dxh: float = hp2.x - sn.position.x
			var dzh: float = hp2.z - sn.position.z
			if dxh * dxh + dzh * dzh > 0.01:
				# slow gentle turn toward the hopper instead of snapping around
				sh["yaw"] = lerp_angle(float(sh["yaw"]), atan2(dxh, dzh), 1.0 - exp(-2.2 * dt))
			sh["dump_t"] = minf(1.0, float(sh["dump_t"]) + dt * 0.65)
			var bed: Node3D = sh["bed"]
			if bed != null:
				var tip: float = clampf((float(sh["dump_t"]) - 0.16) / 0.38, 0.0, 1.0)
				bed.rotation.x = sin(tip * PI * 0.5) * 1.0
			if not bool(sh["feeding"]) and float(sh["dump_t"]) >= 0.46 and float(sh["load"]) > 0.0:
				if _lane_can_accept(mi):
					# 1:1 mass: the exact kg loaded onto the carrier goes onto the belt (no rounding)
					var amt: float = float(sh["load"])
					sh["load"] = 0.0
					sh["feeding"] = true
					_feed_belt(mi, amt)
					_play_dig_sfx()
					_spawn_grain_pop(amt, _t("🚚 캐리어 상차!", "🚚 Carrier load!"), Color(0.99, 0.88, 0.28))
					_dig_burst_at_hopper(mi)
					_show_toast(_t("🚚 캐리어 %d → %d호기 컨베이어에 %s 투입!" % [si + 1, mi + 1, _fmt_mass(amt)], "🚚 Carrier #%d → Conveyor #%d: dumped %s!" % [si + 1, mi + 1, _fmt_mass(amt)]), "")
					_refresh_hud()
			if float(sh["dump_t"]) >= 1.0 and float(sh["load"]) <= 0.0:
				if bed != null:
					bed.rotation.x = 0.0
				sh["state"] = "returning"
				sh["feeding"] = false
		elif state == "returning":
			# turn toward the waiting spot first, then drive FORWARD back to it (4.6 m/s)
			# cyclone flow: the destination is the spout / staging-queue slot assigned this frame — the
			# carrier skips its parking slot entirely and drives straight back into the rotation.
			var home_r: Vector3 = sh["home"]
			var can_ret: bool = true
			if vac_on:
				can_ret = bool(sh.get("vac_go", false))
				var vdr: Vector3 = sh.get("vac_dest", home_r)
				home_r = Vector3(vdr.x, _shuttle_ground_y(vdr.x, vdr.z), vdr.z)
			if can_ret:
				var arrived_r: bool = _drive_carrier(sh, home_r.x, home_r.z, 4.6 * CARRIER_SPEED_MULT, dt, 0.35)
				if arrived_r:
					sh["state"] = "parked"
					if vac_on:
						sh["vac_role"] = "line" if _vac_flow_active() else "wind"
		# sluggish, natural pitch/roll hugging of the woodchip slope (4-point terrain sampling)
		# throttled slope hugging: re-sample the 4-point terrain at ~25 Hz (or immediately on spawn / snap) so
		# the three parked carriers don't churn 12 heightfield lookups every single frame
		var snap_use: bool = snap_now or not bool(sh.get("tilt_ready", false))
		sh["align_t"] = float(sh.get("align_t", 0.0)) + dt
		if snap_use or float(sh["align_t"]) >= 0.04:
			var adt: float = float(sh["align_t"])
			sh["align_t"] = 0.0
			sh["tilt_ready"] = true
			_align_carrier_slope(sh, adt, snap_use)
		# woodchip load mound on the tipping bed follows the active load
		var lm: MeshInstance3D = sh["load_mesh"]
		if lm != null:
			var lf: float = 0.0
			var st2: String = str(sh["state"])
			if st2 == "parked":
				lf = clampf(carried / cap, 0.0, 1.0) if si == _first_parked_carrier() else 0.0
			elif st2 == "to_hopper" or st2 == "dumping":
				lf = clampf(float(sh["load"]) / cap, 0.0, 1.0)
			lm.visible = lf > 0.02
			if lm.visible:
				var sy: float = maxf(0.06, lf)
				lm.scale = Vector3(1.0, sy, 1.0)
				var lp: Vector3 = lm.position
				lp.y = 0.05 + 0.17 * sy
				lm.position = lp
	# --- fixed cyclone tank buffer (1,000 kg) -> carrier parked under the spout: AUTOMATIC discharge.
	#     The instant a carrier stands under the spout (state parked, within 0.9 m) every kg currently
	#     held in the cyclone buffer flows into its tipping bed (1:1 kg, limited by its free space).
	if _vac_mode() and cyclone_buf > 0.0:
		var psi_b: int = _carrier_at_cyclone()
		if psi_b >= 0:
			var room_b: float = maxf(0.0, cap - carried)
			var mv_b: float = minf(cyclone_buf, room_b)
			if mv_b > 0.0:
				cyclone_buf = maxf(0.0, cyclone_buf - mv_b)
				carried = minf(cap, carried + mv_b)
				_vac_transfer_amt = mv_b
				_mark_meta_dirty()
	# auto-launch: when the player's carry is full, the first parked carrier takes it to its own hopper
	if carried >= cap - 0.01 and carried > 0.0:
		var psi: int = _first_parked_carrier()
		if psi >= 0:
			_launch_shuttle(psi)
	# partial-load smart dispatch: a carrier that took a partial load at the spout and the tank stays
	# empty for a short beat (player stopped vacuuming / hose capped / out of reach) leaves anyway so
	# a half-loaded carrier never holds its kg under the spout forever.
	if vac_on:
		var psi_p: int = _carrier_at_cyclone()
		if psi_p >= 0 and carried > 0.01 and cyclone_buf <= 0.01 and carried < cap - 0.01:
			_vac_load_wait += dt
			if _vac_load_wait >= 1.2:
				_vac_load_wait = 0.0
				_launch_shuttle(psi_p)
		else:
			_vac_load_wait = 0.0
	else:
		_vac_load_wait = 0.0


func _autonomous_dig_blocked() -> bool:
	# With an autonomous carrier fleet (container_idx >= 2) the hand tools load the nearest parked
	# carrier: while EVERY active carrier is away hauling/dumping/returning there is nothing at the dig
	# site to hold a load, so digging is blocked (no pile change, no hidden carried mass).
	# With the fixed cyclone air vacuum equipped the tank's own 1,000 kg buffer decouples suction from
	# the carrier fleet: suction keeps working even with every carrier away and pauses ONLY when the
	# cyclone buffer itself is full (1,000 kg).
	if container_idx < 2:
		return false
	if _manual_weapon_index() == 2:
		return cyclone_buf >= CYCLONE_BUF_MAX - 0.01
	var psi: int = _first_parked_carrier()
	if psi < 0:
		return true
	return false


func _notify_wait_carrier() -> void:
	if _wait_carrier_cd > 0.0:
		return
	_wait_carrier_cd = 1.6
	_show_toast(_t("🚚 캐리어 복귀 대기 중...", "🚚 Waiting for carrier..."), "")


func _nearest_parked_carrier_dist() -> float:
	# Horizontal distance from the player to the closest idle (parked) autonomous carrier.
	var n: int = mini(_carrier_count(), shuttles.size())
	var best: float = 1.0e18
	for si in range(n):
		if str(shuttles[si]["state"]) != "parked":
			continue
		var p: Vector3 = (shuttles[si]["node"] as Node3D).position
		var dd: float = Vector2(p.x - player_pos.x, p.z - player_pos.z).length()
		if dd < best:
			best = dd
	return best


func _hand_tool_dig_blocked() -> bool:
	# NO "bluetooth" loading: with an autonomous carrier fleet (container_idx >= 2) the hand tools
	# (기본 막삽 / 각삽 / 와이드 푸셔 — NOT the cyclone 공기 흡입기) only accept a load when the
	# player stands within HAND_LOAD_MAX_DIST (8.0 m horizontal) of a parked idle carrier.
	# The 100 m air-vacuum hose keeps working from anywhere on the mountain (handled separately).
	if container_idx < 2:
		return false
	if _manual_weapon_index() == 2:
		return false
	return _nearest_parked_carrier_dist() > HAND_LOAD_MAX_DIST


func _notify_carrier_too_far() -> void:
	if _far_carrier_cd > 0.0:
		return
	_far_carrier_cd = 1.6
	_show_toast(_t("🚚 캐리어 가까이(8m 이내)에서 담거나 공기 흡입기를 쓰세요!", "🚚 Stay within 8m of the carrier, or use the Air Vacuum!"), "")


# ---------------------------------------------------------------------------
#  AUTONOMOUS HEAVY EQUIPMENT (weapon_idx >= 3): world-scale 3D machines
#  미니 굴착기(800 kg) / 집게 굴착기(1,200 kg) work on the mountain slope next to the hopper line, the
#  wheel loader(2,000 kg) drives between the pile foot and its hopper. Every load goes straight into
#  its own lane's conveyor via _feed_belt() (strict per-hopper loading).
# ---------------------------------------------------------------------------
func _ease_io(t: float) -> float:
	var k: float = clampf(t, 0.0, 1.0)
	return k * k * (3.0 - 2.0 * k)


func _machine_lane(idx: int) -> int:
	# Which unlocked hopper / belt this machine serves. Extra machines stack onto hopper 1 until more
	# conveyor lanes are unlocked.
	var n: int = _unlocked_lanes()
	if idx <= 3:
		return 0
	if idx == 4:
		return 1 if n >= 2 else 0
	return 2 if n >= 3 else (1 if n >= 2 else 0)


func _build_machine_model(kind: String, sc: float, parent: Node3D) -> Dictionary:
	# Reuses the detailed Volvo-style crawler excavator / wood-grab grapple excavator / 4-tire wheel
	# loader models built for the viewmodel (ba80bda) as real world-scale 3D machines. Those builders
	# write their articulation pivots into vm_act, so snapshot & restore it around the build.
	var saved_act: Dictionary = vm_act.duplicate()
	var tmp := Node3D.new()
	add_child(tmp)
	if kind == "loader":
		_build_wheel_loader_tool(tmp)
	else:
		_build_excavator_tool(tmp, kind == "grapple")
	vm_act = saved_act
	var root: Node3D = null
	for c in tmp.get_children():
		root = c
		tmp.remove_child(c)
		break
	tmp.queue_free()
	if root == null:
		root = Node3D.new()
	root.name = "Model"
	root.position = Vector3.ZERO
	root.rotation = Vector3.ZERO
	root.scale = Vector3(sc, sc, sc)
	parent.add_child(root)
	var out: Dictionary = {"model": root, "upper": null, "boom": null, "stick": null, "tip": null, "jaw_l": null, "jaw_r": null, "rotator": null, "lift": null, "buck": null, "load_mesh": null, "wheels": [], "rest": {}}
	var chip_m: Material = _woodchip_mat(1.9, false, 1.6)
	if kind == "loader":
		out["lift"] = root.get_node_or_null("LiftPivot")
		out["buck"] = root.get_node_or_null("LiftPivot/BucketPivot")
		for wn in ["WheelFL", "WheelFR", "WheelRL", "WheelRR"]:
			var wnode: Node3D = root.get_node_or_null(wn)
			if wnode != null:
				(out["wheels"] as Array).append(wnode)
		var bk: Node3D = out["buck"]
		if bk != null:
			var lm: MeshInstance3D = _add_box(bk, Vector3(0.34, 0.16, 0.24), Vector3(0.0, -0.055, 0.10), chip_m)
			lm.visible = false
			out["load_mesh"] = lm
	else:
		# Separate the upper structure (cab, engine housing, boom, counterweight) from the crawler
		# tracks so the cab can slew smoothly around the slew ring (upper.rotation.y) like a real excavator.
		var upper := Node3D.new()
		upper.name = "UpperPivot"
		root.add_child(upper)
		var kids: Array = root.get_children()
		for c2 in kids:
			if c2 == upper:
				continue
			if c2 is Node3D and (String(c2.name) == "TrackL" or String(c2.name) == "TrackR"):
				continue
			root.remove_child(c2)
			upper.add_child(c2)
		out["upper"] = upper
		out["boom"] = upper.get_node_or_null("BoomPivot")
		out["stick"] = upper.get_node_or_null("BoomPivot/StickPivot")
		out["tip"] = upper.get_node_or_null("BoomPivot/StickPivot/EndPivot")
		out["rotator"] = upper.get_node_or_null("BoomPivot/StickPivot/EndPivot/GrappleRotator")
		out["jaw_l"] = upper.get_node_or_null("BoomPivot/StickPivot/EndPivot/GrappleRotator/JawL")
		out["jaw_r"] = upper.get_node_or_null("BoomPivot/StickPivot/EndPivot/GrappleRotator/JawR")
		var bm: Node3D = out["boom"]
		var sm: Node3D = out["stick"]
		var tipn: Node3D = out["tip"]
		if bm != null and sm != null and tipn != null:
			out["rest"] = {"boom": bm.rotation, "stick": sm.rotation, "tip": tipn.rotation}
		if tipn != null:
			if kind == "grapple":
				var lm2: MeshInstance3D = _add_box(tipn, Vector3(0.16, 0.14, 0.14), Vector3(0.0, -0.13, 0.0), chip_m)
				lm2.visible = false
				out["load_mesh"] = lm2
			else:
				var lm3: MeshInstance3D = _add_box(tipn, Vector3(0.13, 0.10, 0.13), Vector3(0.0, -0.07, 0.06), chip_m)
				lm3.visible = false
				out["load_mesh"] = lm3
	return out


func _setup_machines() -> void:
	for n in machines:
		var old: Variant = n.get("node", null)
		if old != null and is_instance_valid(old):
			(old as Node).queue_free()
	machines.clear()
	var defs: Array = [
		# 21625 layout: machines work the pile's NORTH slope directly behind the hopper line / spawn
		# (centre -6, 52) — excavators stand on the lower north slope facing the pile centre, the wheel
		# loader scoops the north foot of the pile and tips straight NORTH into its hopper.
		{"idx": 3, "kind": "excavator", "nm": "MiniExcavatorMachine", "base": Vector3(-24.0, 0.0, 21.0), "scale": 6.6, "reach": 3.3, "rad": 1.9, "depth": 0.55, "tap": 800.0, "hl": 1.45, "hw": 1.15},
		{"idx": 4, "kind": "grapple", "nm": "GrappleExcavatorMachine", "base": Vector3(10.0, 0.0, 21.0), "scale": 7.2, "reach": 3.9, "rad": 2.15, "depth": 0.62, "tap": 1200.0, "hl": 1.75, "hw": 1.35},
		{"idx": 5, "kind": "loader", "nm": "WheelLoaderMachine", "base": Vector3(2.0, 0.0, 18.5), "scale": 7.6, "reach": 6.0, "rad": 2.4, "depth": 0.72, "tap": 2000.0, "hl": 2.35, "hw": 1.35},
	]
	for d in defs:
		var node := Node3D.new()
		node.name = str(d["nm"])
		node.visible = false
		add_child(node)
		var mm: Dictionary = _build_machine_model(str(d["kind"]), float(d["scale"]), node)
		mm["idx"] = int(d["idx"])
		mm["kind"] = str(d["kind"])
		mm["node"] = node
		mm["base"] = d["base"]
		mm["scale"] = float(d["scale"])
		mm["reach"] = float(d["reach"])
		mm["rad"] = float(d["rad"])
		mm["depth"] = float(d["depth"])
		mm["tap"] = float(d["tap"])
		mm["hl"] = float(d["hl"])
		mm["hw"] = float(d["hw"])
		mm["active"] = false
		mm["state"] = "to_pile" if str(d["kind"]) == "loader" else "reach"
		mm["t"] = 0.0
		mm["load"] = 0.0
		mm["lane"] = 0
		mm["yaw"] = 0.0
		mm["swing_yaw"] = 0.0
		mm["pos"] = Vector3(d["base"])
		mm["placed"] = false
		mm["scooped"] = false
		mm["dumped"] = false
		mm["loads_done"] = 0
		machines.append(mm)
	_sync_machines()


func _sync_machines() -> void:
	# Mini excavator shows from weapon_idx 3, grapple excavator from 4, wheel loader from 5. They all
	# work automatically while the player keeps walking, digging and upgrading freely.
	for mm in machines:
		var idx: int = int(mm["idx"])
		var on: bool = weapon_idx >= idx
		(mm["node"] as Node3D).visible = on
		mm["active"] = on
		mm["lane"] = _machine_lane(idx)


func _machine_credit_removed(amt: float) -> void:
	# Heavy machines take chips straight out of the pile and put them on the belt: they never touch the
	# player's hand-carried load (carried_sand).
	if amt <= 0.0:
		return
	grains_removed = minf(TOTAL_GRAINS, grains_removed + amt)
	_mark_meta_dirty()
	if grains_removed >= TOTAL_GRAINS and not nail_exposed:
		nail_exposed = true
		_check_nail_exposed()
		_show_toast("📎 10억 톤 우드칩을 모두 빼고 마지막 클립을 찾았어요!!", "rare")


func _set_grapple_jaws(mm: Dictionary, open_amt: float) -> void:
	# 0.0 = clamped shut on the wood grab load, 1.0 = fully open twin claws.
	var jl: Node3D = mm["jaw_l"]
	var jr: Node3D = mm["jaw_r"]
	if jl == null or jr == null:
		return
	var k: float = clampf(open_amt, 0.0, 1.0)
	jl.rotation.z = lerpf(0.10, -0.62, k)
	jr.rotation.z = lerpf(-0.10, 0.62, k)


func _update_machines(dt: float) -> void:
	if machines.is_empty():
		return
	var can_work: bool = (not won) and _remaining() > 0.0
	for mm in machines:
		if not bool(mm["active"]):
			continue
		var lane: int = mini(_machine_lane(int(mm["idx"])), _unlocked_lanes() - 1)
		mm["lane"] = lane
		if str(mm["kind"]) == "loader":
			_update_wheel_loader(mm, lane, dt, can_work)
		else:
			_update_excavator(mm, lane, dt, can_work)


func _update_excavator(mm: Dictionary, lane: int, dt: float, can_work: bool) -> void:
	# Smooth autonomous excavator cycle: lower boom/stick onto the woodchip slope -> bite the exact load
	# (bucket scoop 800 kg / wood-grab clamp 1,200 kg) -> lift -> slew the upper cab toward the hopper
	# line -> open/dump straight onto its own lane's belt -> slew back -> repeat.
	var node: Node3D = mm["node"]
	var base: Vector3 = mm["base"]
	var grapple: bool = str(mm["kind"]) == "grapple"
	var sc: float = float(mm["scale"])
	if not bool(mm.get("placed", false)):
		var to_pile := Vector3(PILE_CENTER.x - base.x, 0.0, PILE_CENTER.y - base.z)
		mm["yaw"] = atan2(to_pile.x, to_pile.z)
		var hp0: Vector3 = _machine_hopper_center(lane)
		var to_hop := Vector3(hp0.x - base.x, 0.0, hp0.z - base.z)
		mm["swing_yaw"] = wrapf(atan2(to_hop.x, to_hop.z) - float(mm["yaw"]), -PI, PI)
		mm["placed"] = true
	# hug the woodchip slope: flush 4-point terrain alignment for pitch + roll, throttled to ~8 Hz
	# (excavators stand on a fixed base; the terrain under them only changes when the player digs)
	mm["align_t"] = float(mm.get("align_t", 0.0)) + dt
	if not bool(mm.get("aligned_once", false)) or float(mm["align_t"]) >= 0.12:
		mm["aligned_once"] = true
		mm["align_t"] = 0.0
		_align_node_to_terrain(node, base.x, base.z, float(mm["yaw"]), float(mm["hl"]), float(mm["hw"]), maxf(dt, 0.12))
	var upper: Node3D = mm["upper"]
	var boom: Node3D = mm["boom"]
	var stick: Node3D = mm["stick"]
	var tip: Node3D = mm["tip"]
	var rot: Node3D = mm["rotator"]
	if upper == null or boom == null or stick == null or tip == null:
		return
	var rest: Dictionary = mm["rest"]
	var b0: float = (rest["boom"] as Vector3).x
	var s0: float = (rest["stick"] as Vector3).x
	var k0: float = (rest["tip"] as Vector3).x
	var fwd := Vector3(sin(float(mm["yaw"])), 0.0, cos(float(mm["yaw"])))
	var sp := Vector3(base.x + fwd.x * float(mm["reach"]), 0.0, base.z + fwd.z * float(mm["reach"]))
	var st: String = str(mm["state"])
	var t: float = float(mm["t"])
	if st == "reach":
		mm["t"] = t + dt / 0.95
		var e: float = _ease_io(float(mm["t"]))
		if grapple:
			boom.rotation.x = lerpf(b0 - 0.06, b0 + 0.26, e)
			stick.rotation.x = lerpf(s0 + 0.04, s0 - 0.34, e)
			_set_grapple_jaws(mm, lerpf(0.15, 1.0, e))
		else:
			boom.rotation.x = lerpf(b0 - 0.08, b0 + 0.32, e)
			stick.rotation.x = lerpf(s0 + 0.06, s0 - 0.40, e)
			tip.rotation.x = lerpf(k0 + 0.10, k0 + 0.55, e)
		if float(mm["t"]) >= 1.0:
			mm["state"] = "scoop"
			mm["t"] = 0.0
	elif st == "scoop":
		# closed bucket / clamped claws bite the load out of the pile at the exact tap weight
		mm["t"] = t + dt / 0.45
		var e2: float = _ease_io(float(mm["t"]))
		if grapple:
			_set_grapple_jaws(mm, lerpf(1.0, 0.0, e2))
			if rot != null:
				rot.rotation.y += dt * 1.6
		else:
			tip.rotation.x = lerpf(k0 + 0.55, k0 + 1.05, e2)
		if float(mm["t"]) >= 0.5 and not bool(mm.get("scooped", false)):
			mm["scooped"] = true
			var hh: float = _get_height_at(sp.x, sp.z)
			if can_work and hh > 0.25:
				_deform_at(sp.x, sp.z, float(mm["rad"]), float(mm["depth"]))
				_fire_gpu_dig_burst(sp.x, hh + 0.35, sp.z, false)
				_spawn_burst(sp.x, hh + 0.45, sp.z, 12, false)
				mm["load"] = float(mm["tap"])
				_machine_credit_removed(float(mm["tap"]))
				_play_sfx("dig2", -8.0)
			else:
				mm["load"] = 0.0
		if float(mm["t"]) >= 1.0:
			mm["state"] = "lift"
			mm["t"] = 0.0
			mm["scooped"] = false
			var lm: MeshInstance3D = mm["load_mesh"]
			if lm != null:
				lm.visible = float(mm["load"]) > 0.0
	elif st == "lift":
		mm["t"] = t + dt / 0.80
		var e3: float = _ease_io(float(mm["t"]))
		if grapple:
			boom.rotation.x = lerpf(b0 + 0.26, b0 - 0.16, e3)
			stick.rotation.x = lerpf(s0 - 0.34, s0 + 0.10, e3)
		else:
			boom.rotation.x = lerpf(b0 + 0.32, b0 - 0.12, e3)
			stick.rotation.x = lerpf(s0 - 0.40, s0 + 0.10, e3)
			tip.rotation.x = lerpf(k0 + 1.05, k0 + 0.72, e3)
		if float(mm["t"]) >= 1.0:
			mm["state"] = "swing"
			mm["t"] = 0.0
	elif st == "swing":
		mm["t"] = t + dt / 1.15
		var e4: float = _ease_io(float(mm["t"]))
		upper.rotation.y = float(mm["swing_yaw"]) * e4
		if float(mm["t"]) >= 1.0:
			mm["state"] = "dump"
			mm["t"] = 0.0
			mm["dumped"] = false
	elif st == "dump":
		mm["t"] = t + dt / 1.25
		var e5: float = _ease_io(float(mm["t"]))
		if not bool(mm.get("dumped", false)) and float(mm["t"]) >= 0.3:
			mm["dumped"] = true
			var amt: float = float(mm["load"])
			mm["load"] = 0.0
			var lm2: MeshInstance3D = mm["load_mesh"]
			if lm2 != null:
				lm2.visible = false
			if amt > 0.0:
				_feed_belt(lane, amt)
				_dig_burst_at_hopper(lane)
				_spawn_grain_pop(amt, _t("🚜 자동 상차!", "🚜 Auto load!"), Color(0.99, 0.88, 0.28))
				_play_sfx("coin_big", -9.0)
				mm["loads_done"] = int(mm["loads_done"]) + 1
				_refresh_hud()
		if grapple:
			_set_grapple_jaws(mm, e5)
		else:
			tip.rotation.x = lerpf(k0 + 0.72, k0 - 0.35, e5)
		if float(mm["t"]) >= 1.0:
			mm["state"] = "return"
			mm["t"] = 0.0
	elif st == "return":
		mm["t"] = t + dt / 1.15
		var e6: float = _ease_io(float(mm["t"]))
		upper.rotation.y = float(mm["swing_yaw"]) * (1.0 - e6)
		if grapple:
			_set_grapple_jaws(mm, lerpf(1.0, 0.0, e6))
		else:
			tip.rotation.x = lerpf(k0 - 0.35, k0 + 0.10, e6)
		if float(mm["t"]) >= 1.0:
			upper.rotation.y = 0.0
			mm["state"] = "reach"
			mm["t"] = 0.0


func _machine_drive(mm: Dictionary, target: Vector3, speed: float, dt: float, face_yaw: float = 999.0) -> bool:
	# Calm ground drive for the wheel loader on the concrete bay with smooth steering & wheel spin.
	var pos: Vector3 = mm["pos"]
	var node: Node3D = mm["node"]
	var dx: float = target.x - pos.x
	var dz: float = target.z - pos.z
	var d: float = sqrt(dx * dx + dz * dz)
	if d <= 0.25:
		mm["pos"] = Vector3(target.x, 0.0, target.z)
		if face_yaw < 900.0:
			mm["yaw"] = lerp_angle(float(mm["yaw"]), face_yaw, 1.0 - exp(-4.0 * dt))
		_align_node_to_terrain(node, pos.x, pos.z, float(mm["yaw"]), float(mm["hl"]), float(mm["hw"]), dt)
		return true
	var step: float = minf(speed * dt, d)
	pos.x += dx / d * step
	pos.z += dz / d * step
	mm["pos"] = pos
	mm["yaw"] = lerp_angle(float(mm["yaw"]), atan2(dx, dz), 1.0 - exp(-3.0 * dt))
	var rot: float = step / maxf(0.3, 0.118 * float(mm["scale"]))
	for w in mm["wheels"]:
		var wn: Node3D = w
		wn.rotation.x += rot
	_align_node_to_terrain(node, pos.x, pos.z, float(mm["yaw"]), float(mm["hl"]), float(mm["hw"]), dt)
	return false


func _update_wheel_loader(mm: Dictionary, lane: int, dt: float, can_work: bool) -> void:
	# Wheel loader (2,000 kg): drive to the pile foot -> scoop 2,000 kg -> raise the lift arms -> drive
	# smoothly to the hopper of its own lane -> tip the bucket straight into the hopper (_feed_belt)
	# -> lower the arms, back off and repeat.
	var lift: Node3D = mm["lift"]
	var buck: Node3D = mm["buck"]
	if lift == null or buck == null:
		return
	var scoop_pos: Vector3 = mm["base"]
	var hp: Vector3 = _machine_hopper_center(lane)
	# Dump spot on the flat apron 4.3 m SOUTH of the hopper (the open pile side), then face NORTH
	# (yaw = PI) so the bucket tips straight into the hopper funnel — never crossing another hopper.
	var dump_pos := Vector3(hp.x, 0.0, hp.z + 4.3)
	var scoop_pt := Vector3(scoop_pos.x - 6.0, 0.0, scoop_pos.z - 1.0)
	var face_pile: float = atan2(PILE_CENTER.x - scoop_pos.x, PILE_CENTER.y - scoop_pos.z)
	var st: String = str(mm["state"])
	var t: float = float(mm["t"])
	if st == "to_pile":
		if _machine_drive(mm, scoop_pos, 5.4, dt, face_pile):
			mm["state"] = "scoop"
			mm["t"] = 0.0
	elif st == "scoop":
		mm["t"] = t + dt / 1.30
		var e: float = _ease_io(float(mm["t"]))
		if float(mm["t"]) < 0.55:
			var k1: float = _ease_io(float(mm["t"]) / 0.55)
			lift.rotation.x = lerpf(-0.14, 0.30, k1)
			buck.rotation.x = lerpf(-0.58, 0.28, k1)
		else:
			var k2: float = _ease_io((float(mm["t"]) - 0.55) / 0.45)
			lift.rotation.x = lerpf(0.30, -0.10, k2)
			buck.rotation.x = lerpf(0.28, -0.30, k2)
		if float(mm["t"]) >= 0.55 and not bool(mm.get("scooped", false)):
			mm["scooped"] = true
			var hh: float = _get_height_at(scoop_pt.x, scoop_pt.z)
			if can_work:
				_deform_at(scoop_pt.x, scoop_pt.z, float(mm["rad"]), float(mm["depth"]))
				_fire_gpu_dig_burst(scoop_pt.x, maxf(0.4, hh) + 0.3, scoop_pt.z, false)
				_spawn_burst(scoop_pt.x, maxf(0.5, hh) + 0.4, scoop_pt.z, 12, false)
				mm["load"] = float(mm["tap"])
				_machine_credit_removed(float(mm["tap"]))
				_play_sfx("dig2", -8.0)
				var lm: MeshInstance3D = mm["load_mesh"]
				if lm != null:
					lm.visible = true
			else:
				mm["load"] = 0.0
		if float(mm["t"]) >= 1.0:
			mm["state"] = "raise"
			mm["t"] = 0.0
			mm["scooped"] = false
	elif st == "raise":
		mm["t"] = t + dt / 0.65
		var k3: float = _ease_io(float(mm["t"]))
		lift.rotation.x = lerpf(-0.10, -0.66, k3)
		buck.rotation.x = lerpf(-0.30, -0.42, k3)
		if float(mm["t"]) >= 1.0:
			mm["state"] = "to_hopper"
			mm["t"] = 0.0
	elif st == "to_hopper":
		if _machine_drive(mm, dump_pos, 5.6, dt, PI):
			mm["state"] = "tip"
			mm["t"] = 0.0
			mm["dumped"] = false
	elif st == "tip":
		mm["t"] = t + dt / 1.15
		var k4: float = _ease_io(float(mm["t"]))
		lift.rotation.x = -0.66
		buck.rotation.x = lerpf(-0.42, 0.82, k4)
		if not bool(mm.get("dumped", false)) and float(mm["t"]) >= 0.35:
			mm["dumped"] = true
			var amt: float = float(mm["load"])
			mm["load"] = 0.0
			var lm2: MeshInstance3D = mm["load_mesh"]
			if lm2 != null:
				lm2.visible = false
			if amt > 0.0:
				_feed_belt(lane, amt)
				_dig_burst_at_hopper(lane)
				_spawn_grain_pop(amt, _t("🚜 자동 상차!", "🚜 Auto load!"), Color(0.99, 0.88, 0.28))
				_play_sfx("coin_big", -9.0)
				mm["loads_done"] = int(mm["loads_done"]) + 1
				_refresh_hud()
		if float(mm["t"]) >= 1.0:
			mm["state"] = "lower"
			mm["t"] = 0.0
	elif st == "lower":
		mm["t"] = t + dt / 0.65
		var k5: float = _ease_io(float(mm["t"]))
		lift.rotation.x = lerpf(-0.66, -0.14, k5)
		buck.rotation.x = lerpf(0.82, -0.58, k5)
		if float(mm["t"]) >= 1.0:
			mm["state"] = "to_pile"
			mm["t"] = 0.0


# ---------------------------------------------------------------------------
#  PROCEDURAL AUDIO (AudioStreamWAV synth — no external assets needed)
# ---------------------------------------------------------------------------
func _make_wav(samples: PackedFloat32Array, rate: int = 22050) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in range(samples.size()):
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 31000.0))
	wav.data = bytes
	return wav


func _synth_notes(freqs: Array, spacing: float, dur: float, gain: float, wave_type: String) -> AudioStreamWAV:
	var rate: int = 22050
	var total: float = spacing * float(freqs.size() - 1) + dur
	var n: int = int(total * rate)
	var buf := PackedFloat32Array()
	buf.resize(n)
	for i in range(n):
		buf[i] = 0.0
	for fi in range(freqs.size()):
		var f: float = freqs[fi]
		var start: int = int(float(fi) * spacing * rate)
		var cnt: int = int(dur * rate)
		for i in range(cnt):
			var idx: int = start + i
			if idx >= n:
				break
			var tt: float = float(i) / float(rate)
			var ph: float = TAU * f * tt
			var v: float = 0.0
			if wave_type == "triangle":
				v = 2.0 / PI * asin(sin(ph))
			else:
				v = sin(ph)
			var env: float = exp(-tt / (dur * 0.35))
			buf[idx] += v * env * gain
	return _make_wav(buf, rate)


func _setup_audio() -> void:
	var rate: int = 22050
	var rng := LCG.new(99173)
	# three filtered-noise dig variants
	for variant in range(3):
		var dur: float = 0.12 if variant != 0 else 0.085
		var n: int = int(dur * rate)
		var buf := PackedFloat32Array()
		buf.resize(n)
		var lp: float = 0.0
		var a: float = 0.35 + variant * 0.25
		for i in range(n):
			var noise: float = rng.next() * 2.0 - 1.0
			lp += (noise - lp) * a
			var band: float = noise - lp
			var env: float = exp(-float(i) / float(n) * 5.0)
			buf[i] = band * env * (0.16 + variant * 0.05)
		_audio_streams["dig%d" % variant] = _make_wav(buf, rate)
	_audio_streams["coin"] = _synth_notes([659.0, 880.0], 0.045, 0.15, 0.16, "sine")
	_audio_streams["coin_big"] = _synth_notes([784.0, 1046.0, 1318.0], 0.045, 0.16, 0.16, "sine")
	_audio_streams["win"] = _synth_notes([523.0, 659.0, 784.0, 1046.0], 0.1, 0.36, 0.2, "triangle")
	_audio_streams["beep_hi"] = _synth_notes([1080.0], 0.0, 0.065, 0.1, "sine")
	_audio_streams["beep_lo"] = _synth_notes([740.0], 0.0, 0.065, 0.1, "sine")
	# boom: saw sweep + low-passed noise
	var bn: int = int(0.38 * rate)
	var bbuf := PackedFloat32Array()
	bbuf.resize(bn)
	var ph: float = 0.0
	var nl: float = 0.0
	for i in range(bn):
		var tt: float = float(i) / float(rate)
		var f: float = 105.0 * pow(22.0 / 105.0, tt / 0.34)
		ph += TAU * f / float(rate)
		var saw: float = fmod(ph / PI, 2.0) - 1.0
		var env: float = exp(-tt / 0.1)
		var noise2: float = rng.next() * 2.0 - 1.0
		nl += (noise2 - nl) * 0.08
		bbuf[i] = saw * env * 0.32 + nl * env * 0.5
	_audio_streams["boom"] = _make_wav(bbuf, rate)
	# truck horn: two low saws through a one-pole low-pass
	var hn: int = int(0.65 * rate)
	var hbuf := PackedFloat32Array()
	hbuf.resize(hn)
	var lp1: float = 0.0
	var lp2: float = 0.0
	for i in range(hn):
		var tt2: float = float(i) / float(rate)
		var s1: float = fmod(155.0 * tt2, 1.0) * 2.0 - 1.0
		var s2: float = fmod(196.0 * tt2, 1.0) * 2.0 - 1.0
		lp1 += ((s1 + s2) * 0.5 - lp1) * 0.18
		lp2 += (lp1 - lp2) * 0.5
		var env2: float = 1.0
		if tt2 < 0.06:
			env2 = tt2 / 0.06
		elif tt2 > 0.42:
			env2 = maxf(0.0, 1.0 - (tt2 - 0.42) / 0.23)
		hbuf[i] = lp2 * env2 * 0.32
	_audio_streams["horn"] = _make_wav(hbuf, rate)

	for _i in range(10):
		var p := AudioStreamPlayer.new()
		add_child(p)
		_audio_pool.append(p)


func _play_sfx(key: String, vol_db: float = 0.0) -> void:
	if not sound_on:
		return
	if not _audio_streams.has(key):
		return
	if _audio_pool.is_empty():
		return
	var p: AudioStreamPlayer = _audio_pool[_audio_next]
	_audio_next = (_audio_next + 1) % _audio_pool.size()
	p.stream = _audio_streams[key]
	p.volume_db = vol_db
	p.play()

# ---------------------------------------------------------------------------
#  UI (CanvasLayer HUD + industrial skill tree / dex / reset / win modals)
# ---------------------------------------------------------------------------
func _sb(bg: Color, border: Color, bw: int, radius: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	return sb


func _style_btn(b: Button, bg: Color, fg: Color, border: Color, font_size: int) -> void:
	var n := _sb(bg, border, 2, 14)
	n.content_margin_left = 16.0
	n.content_margin_right = 16.0
	n.content_margin_top = 8.0
	n.content_margin_bottom = 8.0
	var hv: StyleBoxFlat = n.duplicate() as StyleBoxFlat
	hv.bg_color = bg.lightened(0.14)
	var pr: StyleBoxFlat = n.duplicate() as StyleBoxFlat
	pr.bg_color = bg.darkened(0.22)
	var ds: StyleBoxFlat = n.duplicate() as StyleBoxFlat
	ds.bg_color = Color(0.16, 0.19, 0.24)
	ds.border_color = Color(0.28, 0.32, 0.38)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", hv)
	b.add_theme_stylebox_override("pressed", pr)
	b.add_theme_stylebox_override("disabled", ds)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", fg)
	b.add_theme_color_override("font_pressed_color", fg)
	b.add_theme_color_override("font_disabled_color", Color(0.62, 0.67, 0.74))


func _mk_label(parent: Control, text: String, font_size: int, color: Color, outline: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	if outline:
		l.add_theme_constant_override("outline_size", 5)
		l.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.8))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _mk_button(parent: Control, text: String, font_size: int) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	parent.add_child(b)
	return b


func _ui_font() -> SystemFont:
	# Shared Korean-capable system font (also used by the CCTV feed header/caption overlays, which are
	# built before _build_ui runs).
	if _font != null:
		return _font
	_font = SystemFont.new()
	_font.font_names = PackedStringArray(["Malgun Gothic", "Apple SD Gothic Neo", "Noto Sans KR", "NanumGothic", "Noto Sans CJK KR", "Arial Unicode MS", "DejaVu Sans"])
	_font.allow_system_fallback = true
	return _font


func _build_ui() -> void:
	_font = _ui_font()
	var ui_theme := Theme.new()
	ui_theme.default_font = _font
	ui_theme.default_font_size = 18

	# --- Viewmodel layer (behind HUD, in front of the 3D world)
	var vm_layer := CanvasLayer.new()
	vm_layer.layer = 0
	add_child(vm_layer)
	_vm_rect = TextureRect.new()
	_vm_rect.name = "ViewModelLayer"
	_vm_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_vm_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_vm_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vm_layer.add_child(_vm_rect)
	_vm_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_vm_rect.texture = vm_viewport.get_texture()

	# --- HUD layer
	_hud_layer = CanvasLayer.new()
	_hud_layer.layer = 2
	add_child(_hud_layer)
	_ui_root = Control.new()
	_ui_root.name = "UIRoot"
	_ui_root.theme = ui_theme
	_ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_layer.add_child(_ui_root)
	_ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# --- Top-left stat card
	var card := PanelContainer.new()
	var card_sb := _sb(Color(0.06, 0.09, 0.15, 0.78), Color(1.0, 1.0, 1.0, 0.16), 1, 16)
	card_sb.content_margin_left = 16.0
	card_sb.content_margin_right = 16.0
	card_sb.content_margin_top = 10.0
	card_sb.content_margin_bottom = 12.0
	card.add_theme_stylebox_override("panel", card_sb)
	card.position = Vector2(20.0, 16.0)
	card.custom_minimum_size = Vector2(500.0, 0.0)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_root.add_child(card)
	var card_v := VBoxContainer.new()
	card_v.add_theme_constant_override("separation", 6)
	card.add_child(card_v)
	var remain_row := HBoxContainer.new()
	remain_row.add_theme_constant_override("separation", 12)
	card_v.add_child(remain_row)
	_lbl_remain = _mk_label(remain_row, "1,000,000,000kg", 34, Color(1.0, 1.0, 1.0))
	_lbl_pct = _mk_label(remain_row, "0%", 22, Color(0.98, 0.75, 0.14))
	_lbl_pct.size_flags_vertical = Control.SIZE_SHRINK_END
	_bar = ProgressBar.new()
	_bar.custom_minimum_size = Vector2(0.0, 14.0)
	_bar.show_percentage = false
	_bar.min_value = 0.0
	_bar.max_value = 100.0
	_bar.value = 0.0
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bar_bg := _sb(Color(1.0, 1.0, 1.0, 0.14), Color(0.0, 0.0, 0.0, 0.0), 0, 7)
	var bar_fg := _sb(Color(0.98, 0.68, 0.12), Color(0.0, 0.0, 0.0, 0.0), 0, 7)
	_bar.add_theme_stylebox_override("background", bar_bg)
	_bar.add_theme_stylebox_override("fill", bar_fg)
	card_v.add_child(_bar)
	var sub_row := HBoxContainer.new()
	sub_row.add_theme_constant_override("separation", 18)
	card_v.add_child(sub_row)
	_lbl_money = _mk_label(sub_row, "💰 $0", 19, Color(0.99, 0.9, 0.63))
	_lbl_dps = _mk_label(sub_row, "🪏 1kg", 19, Color(0.8, 0.86, 0.94))
	_lbl_clipstat = _mk_label(sub_row, "📎 나무 클립", 19, Color(0.49, 0.83, 0.99))

	# buff / lane pills
	_buff_box = HBoxContainer.new()
	_buff_box.position = Vector2(22.0, 136.0)
	_buff_box.add_theme_constant_override("separation", 6)
	_buff_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_root.add_child(_buff_box)

	# --- Top-right buttons
	var top_right := HBoxContainer.new()
	top_right.add_theme_constant_override("separation", 8)
	top_right.alignment = BoxContainer.ALIGNMENT_END
	_ui_root.add_child(top_right)
	top_right.anchor_left = 1.0
	top_right.anchor_right = 1.0
	top_right.offset_left = -760.0
	top_right.offset_right = -20.0
	top_right.offset_top = 16.0
	top_right.offset_bottom = 62.0
	_btn_lang = _mk_button(top_right, "EN", 17)
	_style_btn(_btn_lang, Color(0.08, 0.11, 0.18, 0.85), Color.WHITE, Color(1.0, 1.0, 1.0, 0.25), 17)
	_btn_lang.pressed.connect(_on_toggle_lang)
	_btn_sound = _mk_button(top_right, "🔊", 17)
	_style_btn(_btn_sound, Color(0.08, 0.11, 0.18, 0.85), Color.WHITE, Color(1.0, 1.0, 1.0, 0.25), 17)
	_btn_sound.pressed.connect(_on_toggle_sound)
	_btn_dex = _mk_button(top_right, "📚 도감 0/6", 17)
	_style_btn(_btn_dex, Color(0.02, 0.42, 0.65), Color.WHITE, Color(0.73, 0.9, 0.99, 0.5), 17)
	_btn_dex.pressed.connect(_open_dex)
	_btn_skill = _mk_button(top_right, "🛠️ 스킬트리", 17)
	_style_btn(_btn_skill, Color(0.85, 0.45, 0.04), Color.WHITE, Color(1.0, 0.86, 0.6, 0.5), 17)
	_btn_skill.pressed.connect(_open_skill_tree)
	_btn_reset = _mk_button(top_right, "↻", 18)
	_style_btn(_btn_reset, Color(0.08, 0.11, 0.18, 0.85), Color.WHITE, Color(1.0, 1.0, 1.0, 0.25), 18)
	_btn_reset.pressed.connect(_open_reset_confirm)

	# --- Crosshair
	_crosshair = CrosshairControl.new()
	_crosshair.custom_minimum_size = Vector2(26.0, 26.0)
	_crosshair.size = Vector2(26.0, 26.0)
	_crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_root.add_child(_crosshair)
	_crosshair.anchor_left = 0.5
	_crosshair.anchor_right = 0.5
	_crosshair.anchor_top = 0.5
	_crosshair.anchor_bottom = 0.5
	_crosshair.offset_left = -13.0
	_crosshair.offset_right = 13.0
	_crosshair.offset_top = -13.0
	_crosshair.offset_bottom = 13.0

	# --- Toast
	var toast_panel := PanelContainer.new()
	toast_panel.name = "ToastPanel"
	var toast_sb := _sb(Color(0.06, 0.09, 0.15, 0.92), Color(1.0, 1.0, 1.0, 0.25), 2, 20)
	toast_sb.content_margin_left = 20.0
	toast_sb.content_margin_right = 20.0
	toast_sb.content_margin_top = 8.0
	toast_sb.content_margin_bottom = 8.0
	toast_panel.add_theme_stylebox_override("panel", toast_sb)
	toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_panel.anchor_left = 0.5
	toast_panel.anchor_right = 0.5
	toast_panel.offset_left = -470.0
	toast_panel.offset_right = 470.0
	toast_panel.offset_top = 138.0
	toast_panel.offset_bottom = 186.0
	_ui_root.add_child(toast_panel)
	_lbl_toast = _mk_label(toast_panel, "", 20, Color.WHITE)
	_lbl_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_toast.clip_text = true
	toast_panel.modulate.a = 0.0
	_lbl_toast.set_meta("panel", toast_panel)

	# --- Bottom center action buttons (clip CTA / dispatch / pour)
	_btn_nail = _mk_button(_ui_root, "📎 클립 줍기!!", 26)
	_style_btn(_btn_nail, Color(0.09, 0.6, 0.24), Color.WHITE, Color(0.73, 0.97, 0.82), 26)
	_btn_nail.anchor_left = 0.5
	_btn_nail.anchor_right = 0.5
	_btn_nail.anchor_top = 1.0
	_btn_nail.anchor_bottom = 1.0
	_btn_nail.offset_left = -180.0
	_btn_nail.offset_right = 180.0
	_btn_nail.offset_top = -262.0
	_btn_nail.offset_bottom = -202.0
	_btn_nail.visible = false
	_btn_nail.pressed.connect(_pick_up_nail)

	_btn_ship = _mk_button(_ui_root, "🚚 출하하기!", 24)
	_style_btn(_btn_ship, Color(0.09, 0.6, 0.24), Color.WHITE, Color(0.73, 0.97, 0.82), 24)
	_btn_ship.anchor_left = 0.5
	_btn_ship.anchor_right = 0.5
	_btn_ship.anchor_top = 1.0
	_btn_ship.anchor_bottom = 1.0
	_btn_ship.offset_left = -260.0
	_btn_ship.offset_right = 260.0
	_btn_ship.offset_top = -196.0
	_btn_ship.offset_bottom = -136.0
	_btn_ship.visible = false
	_btn_ship.pressed.connect(_dispatch_truck)

	_btn_pour = _mk_button(_ui_root, "🪣 투입구에 쏟기!", 24)
	_style_btn(_btn_pour, Color(0.92, 0.55, 0.04), Color.WHITE, Color(0.99, 0.9, 0.6), 24)
	_btn_pour.anchor_left = 0.5
	_btn_pour.anchor_right = 0.5
	_btn_pour.anchor_top = 1.0
	_btn_pour.anchor_bottom = 1.0
	_btn_pour.offset_left = -230.0
	_btn_pour.offset_right = 230.0
	_btn_pour.offset_top = -196.0
	_btn_pour.offset_bottom = -136.0
	_btn_pour.visible = false
	_btn_pour.pressed.connect(_pour_carried)

	# --- Right-side skill action row (auto / charge / cannon)
	_hud_controls_box = HBoxContainer.new()
	_hud_controls_box.add_theme_constant_override("separation", 8)
	_hud_controls_box.alignment = BoxContainer.ALIGNMENT_END
	_ui_root.add_child(_hud_controls_box)
	_hud_controls_box.anchor_left = 1.0
	_hud_controls_box.anchor_right = 1.0
	_hud_controls_box.anchor_top = 1.0
	_hud_controls_box.anchor_bottom = 1.0
	_hud_controls_box.offset_left = -640.0
	_hud_controls_box.offset_right = -24.0
	_hud_controls_box.offset_top = -112.0
	_hud_controls_box.offset_bottom = -62.0
	_btn_auto = _mk_button(_hud_controls_box, "AUTO", 18)
	_style_btn(_btn_auto, Color(0.08, 0.11, 0.18, 0.88), Color.WHITE, Color(1.0, 1.0, 1.0, 0.3), 18)
	_btn_auto.visible = false
	_btn_auto.pressed.connect(_on_auto_pressed)
	_btn_charge = _mk_button(_hud_controls_box, "⚡ 돌진", 18)
	_style_btn(_btn_charge, Color(0.42, 0.18, 0.72), Color.WHITE, Color(0.85, 0.75, 1.0, 0.5), 18)
	_btn_charge.visible = false
	_btn_charge.pressed.connect(_on_charge_pressed)
	_btn_cannon = _mk_button(_hud_controls_box, "🤖 투입", 18)
	_style_btn(_btn_cannon, Color(0.78, 0.12, 0.12), Color.WHITE, Color(1.0, 0.75, 0.75, 0.5), 18)
	_btn_cannon.visible = false
	_btn_cannon.pressed.connect(_on_cannon_pressed)

	# --- Bottom key hint
	_lbl_hint = _mk_label(_ui_root, "", 16, Color(0.89, 0.91, 0.94), true)
	_lbl_hint.anchor_left = 0.0
	_lbl_hint.anchor_right = 1.0
	_lbl_hint.anchor_top = 1.0
	_lbl_hint.anchor_bottom = 1.0
	_lbl_hint.offset_left = 0.0
	_lbl_hint.offset_right = 0.0
	_lbl_hint.offset_top = -44.0
	_lbl_hint.offset_bottom = -14.0
	_lbl_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_hint.text = "WASD 이동 · 클릭 시점고정(ESC 해제) · 좌클릭 파기 · Tab/E/B 스킬트리 · 1 투입 · 2 돌진 · 3 자동 · R 쏟기/캐리어 조기투입 · F 줍기 · G 출하 · L 언어"

	_build_skill_modal()
	_build_dex_modal()
	_build_reset_modal()
	_build_win_modal()


func _build_skill_modal() -> void:
	_modal_skill = Control.new()
	_modal_skill.name = "SkillModal"
	_modal_skill.mouse_filter = Control.MOUSE_FILTER_STOP
	_ui_root.add_child(_modal_skill)
	_modal_skill.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_skill.visible = false
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.03, 0.09, 0.82)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_modal_skill.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var cc := CenterContainer.new()
	_modal_skill.add_child(cc)
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(1460.0, 880.0)
	panel.add_theme_stylebox_override("panel", _sb(Color(0.07, 0.09, 0.13), Color(0.55, 0.62, 0.72, 0.55), 2, 20))
	cc.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	panel.add_child(v)

	# header
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 14)
	v.add_child(head)
	var title := _mk_label(head, "🛠️ 우드칩 공장 스킬 트리", 28, Color(0.96, 0.97, 0.99))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_skill_money = _mk_label(head, "$0", 26, Color(0.99, 0.8, 0.2))
	var close_b := _mk_button(head, "  ✕  ", 22)
	_style_btn(close_b, Color(0.24, 0.28, 0.34), Color.WHITE, Color(1.0, 1.0, 1.0, 0.25), 22)
	close_b.pressed.connect(_close_modals)

	# yellow / black industrial safety stripe banner
	var stripe := HazardStripe.new()
	stripe.custom_minimum_size = Vector2(0.0, 16.0)
	stripe.clip_contents = true
	v.add_child(stripe)

	_skill_stats = _mk_label(v, "", 17, Color(0.78, 0.84, 0.92))
	_skill_stats.autowrap_mode = TextServer.AUTOWRAP_OFF

	_skill_grid = HBoxContainer.new()
	_skill_grid.add_theme_constant_override("separation", 10)
	_skill_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(_skill_grid)


func _skill_column(parent: HBoxContainer, title: String) -> VBoxContainer:
	var sc := ScrollContainer.new()
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.custom_minimum_size = Vector2(0.0, 660.0)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parent.add_child(sc)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 6)
	sc.add_child(col)
	var head_panel := PanelContainer.new()
	var hsb := _sb(Color(0.13, 0.17, 0.24), Color(0.3, 0.4, 0.52, 0.6), 1, 10)
	hsb.content_margin_left = 8.0
	hsb.content_margin_right = 8.0
	hsb.content_margin_top = 6.0
	hsb.content_margin_bottom = 6.0
	head_panel.add_theme_stylebox_override("panel", hsb)
	col.add_child(head_panel)
	var hl := _mk_label(head_panel, title, 19, Color(0.49, 0.83, 0.99))
	hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return col


func _skill_arrow(parent: VBoxContainer) -> void:
	var l := _mk_label(parent, "▼", 12, Color(0.98, 0.75, 0.14, 0.55))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func _skill_card(parent: VBoxContainer, emoji: String, nm: String, lv_text: String, sub: String, btn_text: String, state: String, cb: Callable) -> void:
	var bg := Color(0.06, 0.08, 0.12)
	var border := Color(1.0, 1.0, 1.0, 0.12)
	if state == "can":
		bg = Color(0.28, 0.17, 0.03)
		border = Color(0.98, 0.75, 0.14)
	elif state == "owned":
		bg = Color(0.06, 0.2, 0.11)
		border = Color(0.13, 0.77, 0.37, 0.65)
	var pc := PanelContainer.new()
	var sb := _sb(bg, border, 2, 11)
	sb.content_margin_left = 8.0
	sb.content_margin_right = 8.0
	sb.content_margin_top = 6.0
	sb.content_margin_bottom = 7.0
	pc.add_theme_stylebox_override("panel", sb)
	if state == "locked":
		pc.modulate.a = 0.6
	parent.add_child(pc)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 2)
	pc.add_child(vb)
	var e_lbl := _mk_label(vb, emoji, 26, Color.WHITE)
	e_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var n_lbl := _mk_label(vb, nm, 17, Color(0.97, 0.98, 0.99))
	n_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if lv_text != "":
		var lv := _mk_label(vb, lv_text, 15, Color(0.49, 0.83, 0.99))
		lv.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if sub != "":
		var s_lbl := _mk_label(vb, sub, 14, Color(0.62, 0.68, 0.76))
		s_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		s_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var b := Button.new()
	b.text = btn_text
	b.focus_mode = Control.FOCUS_NONE
	b.disabled = state != "can"
	if state == "owned":
		_style_btn(b, Color(0.08, 0.42, 0.2), Color(0.78, 0.97, 0.85), Color(0.2, 0.65, 0.35, 0.6), 17)
	elif state == "can":
		_style_btn(b, Color(0.95, 0.6, 0.06), Color(0.08, 0.1, 0.14), Color(1.0, 0.86, 0.5), 17)
	else:
		_style_btn(b, Color(0.2, 0.24, 0.3), Color(0.62, 0.68, 0.76), Color(0.3, 0.34, 0.4), 17)
	if state == "can":
		b.pressed.connect(cb)
	vb.add_child(b)


func _upg_cost(u: Dictionary) -> int:
	var lv: int = int(upg.get(u["id"], 0))
	return int(floor(float(u["base"]) * pow(float(u["mult"]), float(lv))))


func _upg_sub(u: Dictionary) -> String:
	var lv: int = int(upg.get(u["id"], 0))
	var id: String = u["id"]
	if lang_en:
		return str(u.get("sub_en", u["desc"]))
	if id == "holdPick":
		return "속도 +%d%%" % (lv * 10)
	return str(u["sub"])


func _rebuild_skill_tree() -> void:
	if _skill_grid == null:
		return
	for c in _skill_grid.get_children():
		_skill_grid.remove_child(c)
		c.queue_free()
	_skill_money.text = _fmt_money(float(money))
	var pct: float = (grains_removed / TOTAL_GRAINS) * 100.0
	_skill_stats.text = "%s %s    ·    %s %s    ·    %s %s%s    ·    %s %s" % [
		_t("남음", "Left"), _fmt_mass(_remaining()),
		_t("진행", "Done"), ("%.5f%%" % pct) if grains_removed < TOTAL_GRAINS * 0.01 else ("%.2f%%" % pct),
		_t("삽질", "Digs"), _fmt_int(dig_count), "" if lang_en else "회",
		_t("누적 동전", "Earned"), _fmt_money(float(total_coins)),
	]

	# ===== FINAL CLEAN 3-SECTION SKILL TREE (no 특수·유틸 tab, no loader drones / animal / special items) =====
	# --- Column 1: ⛏️ 도구  (tools + 연속 작업 속도 + 금속탐지기)
	var c1 := _skill_column(_skill_grid, _t("⛏️ 도구", "⛏️ Tools"))
	for wi in range(WEAPONS.size()):
		var w: Dictionary = WEAPONS[wi]
		if wi > 0:
			_skill_arrow(c1)
		var owned: bool = wi <= weapon_idx
		var next: bool = wi == weapon_idx + 1
		var state: String = "owned" if owned else ("can" if (next and money >= int(w["cost"])) else "locked")
		var btn_text: String = (_t("보유", "Owned") if owned else _fmt_money(float(w["cost"])))
		var w_sub_txt: String = _fmt_mass(float(w["tap"])) + _t("/회", "/dig")
		if wi >= 3:
			w_sub_txt = _t("🤖 자동 · ", "🤖 Auto · ") + _fmt_mass(float(w["tap"])) + _t("/회", "/load")
		_skill_card(c1, str(w["emo"]), _t(str(w["name"]), str(w["en"])), "", w_sub_txt, btn_text, state, _buy_weapon.bind(wi))
	for uid_t in ["holdPick", "detector"]:
		var ut: Dictionary = _upg_by_id(uid_t)
		if ut.is_empty():
			continue
		_skill_arrow(c1)
		var lvt: int = int(upg.get(uid_t, 0))
		var maxedt: bool = lvt >= int(ut["max"])
		var costt: int = _upg_cost(ut)
		var stt: String = "owned" if maxedt else ("can" if money >= costt else "locked")
		var lv_txtt: String = ("Lv.%d/%d" % [lvt, int(ut["max"])]) if int(ut["max"]) > 1 else ""
		var btt: String = (("MAX" if int(ut["max"]) > 1 else _t("보유", "Owned")) if maxedt else _fmt_money(float(costt)))
		_skill_card(c1, str(ut["emo"]), _t(str(ut["name"]), str(ut["en"])), lv_txtt, _upg_sub(ut), btt, stt, _buy_upg.bind(uid_t))

	# --- Column 2: 🚜 운반기 · 캐리어  (containers + extra carrier: price = equipped tier cost, sell 50%)
	var c2 := _skill_column(_skill_grid, _t("🚜 운반기 · 캐리어", "🚜 Carrier"))
	for ci in range(CONTAINERS.size()):
		if ci > 0:
			_skill_arrow(c2)
		var cdef: Dictionary = CONTAINERS[ci]
		var owned4: bool = ci <= container_idx
		var next4: bool = ci == container_idx + 1
		var st5: String = "owned" if owned4 else ("can" if (next4 and money >= int(cdef["cost"])) else "locked")
		var bt4: String = (_t("장착 중", "Equipped") if ci == container_idx else _t("보유", "Owned")) if owned4 else _fmt_money(float(cdef["cost"]))
		_skill_card(c2, str(cdef["emo"]), _t(str(cdef["name"]), str(cdef["en"])), "", _t(str(cdef["sub"]), str(cdef["sub_en"])), bt4, st5, _buy_container.bind(ci))
	_skill_arrow(c2)
	_skill_carrier_shop(c2)

	# --- Column 3: 🏗️ 설비 · 자동화  (conveyors + 직결 배관 + trucks + 자동 출하)
	var c3 := _skill_column(_skill_grid, _t("🏗️ 설비 · 자동화", "🏗️ Plant & Automation"))
	var cur_l: int = _unlocked_lanes()
	for li in range(CONVEYOR_LANES.size()):
		if li > 0:
			_skill_arrow(c3)
		var cl: Dictionary = CONVEYOR_LANES[li]
		var owned2: bool = li + 1 <= cur_l
		var next2: bool = li == cur_l
		var st3: String = "owned" if owned2 else ("can" if (next2 and money >= int(cl["cost"])) else "locked")
		var bt2: String = _t("가동 중", "Running") if owned2 else _fmt_money(float(cl["cost"]))
		_skill_card(c3, str(cl["emo"]), _t(str(cl["name"]), str(cl["en"])), "", _t(str(cl["sub"]), str(cl["sub_en"])), bt2, st3, _buy_conveyor.bind(li))
	for pi in range(CONVEYOR_LANES.size()):
		_skill_arrow(c3)
		var lane_ok: bool = pi + 1 <= cur_l
		var pipe_owned: bool = bool(pipe_unlocked[pi])
		var pst: String = "owned" if pipe_owned else ("can" if (lane_ok and money >= PIPE_COST) else "locked")
		var pbtn: String = _t("가동 중", "Running") if pipe_owned else (_fmt_money(float(PIPE_COST)) if lane_ok else _t("잠금", "Locked"))
		var psub: String = _t("싸이클론 → %d호기 벨트 직결 · %dkg/s" % [pi + 1, int(PIPE_FLOW_KG_S)], "Cyclone → Belt #%d · %dkg/s" % [pi + 1, int(PIPE_FLOW_KG_S)]) if lane_ok else _t("%d호기 컨베이어 먼저 해금" % (pi + 1), "Unlock Conveyor #%d first" % (pi + 1))
		_skill_card(c3, "🔗", _t("%d호기 직결 배관" % (pi + 1), "Direct Pipe #%d" % (pi + 1)), "", psub, pbtn, pst, _buy_pipe.bind(pi))
	for ti in range(TRUCKS.size()):
		_skill_arrow(c3)
		var t: Dictionary = TRUCKS[ti]
		var owned3: bool = ti <= truck_idx
		var next3: bool = ti == truck_idx + 1
		var st4: String = "owned" if owned3 else ("can" if (next3 and money >= int(t["cost"])) else "locked")
		var bt3: String = (_t("운행 중", "Active") if ti == truck_idx else _t("보유", "Owned")) if owned3 else _fmt_money(float(t["cost"]))
		_skill_card(c3, str(t["emo"]), _t(str(t["name"]), str(t["en"])), "", _t(str(t["sub"]), str(t["sub_en"])), bt3, st4, _buy_truck.bind(ti))
	_skill_arrow(c3)
	var ast: String = "owned" if auto_ship else ("can" if money >= AUTO_SHIP_COST else "locked")
	var abtn: String = _t("가동 중", "Running") if auto_ship else _fmt_money(float(AUTO_SHIP_COST))
	_skill_card(c3, "🚛", _t("자동 출하", "Auto-Ship"), "", _t("만차 트럭 자동 출하 ($1,000)", "Auto-dispatch full trucks ($1,000)"), abtn, ast, _buy_auto_ship)


func _upg_by_id(uid: String) -> Dictionary:
	for u in all_upgs:
		if str(u["id"]) == uid:
			return u
	return {}


func _skill_carrier_shop(parent: VBoxContainer) -> void:
	# Extra carrier buy/sell card: price follows the equipped carrier tier (cost $120/$450/$1,200/$2,600),
	# max 9 total, sell refunds 50% of that tier's extra-carrier price.
	var tot: int = _carrier_count()
	var has_base: bool = container_idx >= 2
	var buy_cost: int = _extra_carrier_cost()
	var sell_refund: int = _extra_carrier_sell()
	var can_buy: bool = has_base and tot < MAX_CARRIERS and money >= buy_cost
	var can_sell: bool = extra_carriers > 0
	var pc := PanelContainer.new()
	var sb := _sb(Color(0.06, 0.08, 0.12), Color(1.0, 1.0, 1.0, 0.12), 2, 11)
	if can_buy or can_sell:
		sb.bg_color = Color(0.28, 0.17, 0.03)
		sb.border_color = Color(0.98, 0.75, 0.14)
	sb.content_margin_left = 8.0
	sb.content_margin_right = 8.0
	sb.content_margin_top = 6.0
	sb.content_margin_bottom = 7.0
	pc.add_theme_stylebox_override("panel", sb)
	parent.add_child(pc)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 2)
	pc.add_child(vb)
	var e_lbl := _mk_label(vb, "🚜", 26, Color.WHITE)
	e_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var n_lbl := _mk_label(vb, _t("캐리어 추가 구매 · 판매", "Extra Carrier Buy · Sell"), 17, Color(0.97, 0.98, 0.99))
	n_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var lv_txt: String = _t("보유 %d / %d대 · 추가 %d대" % [tot, MAX_CARRIERS, extra_carriers], "%d / %d carriers · %d extra" % [tot, MAX_CARRIERS, extra_carriers]) if has_base else _t("미니 캐리어 보유 후 구매 가능", "Own the mini carrier first")
	var lv := _mk_label(vb, lv_txt, 15, Color(0.49, 0.83, 0.99))
	lv.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var s_lbl := _mk_label(vb, _t("현재 등급 기준 구매 $%d · 최대 9대 · 판매 50%% (+$%d) 환급" % [buy_cost, sell_refund], "Equipped tier price: buy $%d · max 9 · sell 50%% (+$%d) refund" % [buy_cost, sell_refund]), 14, Color(0.62, 0.68, 0.76))
	s_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	vb.add_child(row)
	var b_buy := Button.new()
	b_buy.focus_mode = Control.FOCUS_NONE
	b_buy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_buy.text = _t("구매 $%d" % buy_cost, "Buy $%d" % buy_cost)
	if has_base and tot >= MAX_CARRIERS:
		b_buy.text = _t("MAX %d대" % MAX_CARRIERS, "MAX %d" % MAX_CARRIERS)
	b_buy.disabled = not can_buy
	if can_buy:
		_style_btn(b_buy, Color(0.95, 0.6, 0.06), Color(0.08, 0.1, 0.14), Color(1.0, 0.86, 0.5), 17)
	elif has_base and tot >= MAX_CARRIERS:
		_style_btn(b_buy, Color(0.08, 0.42, 0.2), Color(0.78, 0.97, 0.85), Color(0.2, 0.65, 0.35, 0.6), 17)
	else:
		_style_btn(b_buy, Color(0.2, 0.24, 0.3), Color(0.62, 0.68, 0.76), Color(0.3, 0.34, 0.4), 17)
	if can_buy:
		b_buy.pressed.connect(_buy_extra_carrier)
	row.add_child(b_buy)
	var b_sell := Button.new()
	b_sell.focus_mode = Control.FOCUS_NONE
	b_sell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_sell.text = _t("판매 +$%d" % sell_refund, "Sell +$%d" % sell_refund) if can_sell else _t("판매 불가", "No extras")
	b_sell.disabled = not can_sell
	if can_sell:
		_style_btn(b_sell, Color(0.2, 0.3, 0.5), Color(0.9, 0.95, 1.0), Color(0.6, 0.75, 1.0, 0.6), 17)
	else:
		_style_btn(b_sell, Color(0.2, 0.24, 0.3), Color(0.62, 0.68, 0.76), Color(0.3, 0.34, 0.4), 17)
	if can_sell:
		b_sell.pressed.connect(_sell_extra_carrier)
	row.add_child(b_sell)


func _build_dex_modal() -> void:
	_modal_dex = Control.new()
	_modal_dex.name = "DexModal"
	_modal_dex.mouse_filter = Control.MOUSE_FILTER_STOP
	_ui_root.add_child(_modal_dex)
	_modal_dex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_dex.visible = false
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.03, 0.09, 0.8)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_modal_dex.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var cc := CenterContainer.new()
	_modal_dex.add_child(cc)
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(1020.0, 760.0)
	panel.add_theme_stylebox_override("panel", _sb(Color(0.07, 0.09, 0.15), Color(1.0, 1.0, 1.0, 0.2), 2, 20))
	cc.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	panel.add_child(v)
	var head := HBoxContainer.new()
	v.add_child(head)
	var title := _mk_label(head, "📚 클립 컬렉션 도감", 28, Color(0.96, 0.97, 0.99))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dex_head = _mk_label(head, "", 20, Color(0.99, 0.8, 0.2))
	var close_b := _mk_button(head, "  ✕  ", 22)
	_style_btn(close_b, Color(0.24, 0.28, 0.34), Color.WHITE, Color(1.0, 1.0, 1.0, 0.25), 22)
	close_b.pressed.connect(_close_modals)
	var stripe := HazardStripe.new()
	stripe.custom_minimum_size = Vector2(0.0, 14.0)
	stripe.clip_contents = true
	v.add_child(stripe)
	_dex_summary = _mk_label(v, "", 19, Color(0.8, 0.86, 0.94))
	_dex_grid = GridContainer.new()
	_dex_grid.columns = 3
	_dex_grid.add_theme_constant_override("h_separation", 10)
	_dex_grid.add_theme_constant_override("v_separation", 10)
	v.add_child(_dex_grid)


func _rebuild_dex() -> void:
	for c in _dex_grid.get_children():
		_dex_grid.remove_child(c)
		c.queue_free()
	var cb: int = roundi(_perm_coin_bonus() * 100.0)
	var dm: float = _perm_dig_mult()
	var dm_txt: String = ("%.2f" % dm)
	if dm_txt.ends_with(".00"):
		dm_txt = dm_txt.substr(0, dm_txt.length() - 3)
	_dex_head.text = _t("동전 +%d%% · 파기 ×%s" % [cb, dm_txt], "Coins +%d%% · Dig ×%s" % [cb, dm_txt])
	_dex_summary.text = _t("수집 %d / %d종    ·    현재 도전 %s %s    ·    영구 동전 +%d%% · 영구 파기 ×%s" % [collected_clips.size(), CLIP_TIERS.size(), str(_cur_tier()["emo"]), str(_cur_tier()["name"]), cb, dm_txt], "Collected %d / %d    ·    Current %s %s    ·    Perm Coins +%d%% · Perm Dig ×%s" % [collected_clips.size(), CLIP_TIERS.size(), str(_cur_tier()["emo"]), str(_cur_tier()["en"]), cb, dm_txt])
	for t in CLIP_TIERS:
		var tidx: int = int(t["idx"])
		var got: bool = collected_clips.has(tidx)
		var active: bool = tier_idx == tidx
		var status: String = _t("🔥 도전 중", "🔥 In Progress") if active else (_t("✅ 수집 완료", "✅ Collected") if got else _t("미수집", "Not yet"))
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(316.0, 190.0)
		b.text = "%s\n%s\n%s\n%s" % [str(t["emo"]), _t(str(t["name"]), str(t["en"])), _t(str(t["bonus_txt"]), str(t["bonus_en"])), status]
		var bg := Color(0.11, 0.16, 0.24, 0.88)
		var border := Color(1.0, 1.0, 1.0, 0.15)
		if got:
			bg = Color(0.07, 0.3, 0.16, 0.85)
			border = Color(0.13, 0.77, 0.37)
		if active:
			border = Color(0.98, 0.75, 0.14)
		_style_btn(b, bg, Color(0.96, 0.97, 0.99), border, 19)
		b.pressed.connect(_select_tier.bind(tidx))
		_dex_grid.add_child(b)


func _build_reset_modal() -> void:
	_modal_reset = Control.new()
	_modal_reset.mouse_filter = Control.MOUSE_FILTER_STOP
	_ui_root.add_child(_modal_reset)
	_modal_reset.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_reset.visible = false
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.68)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_modal_reset.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var cc := CenterContainer.new()
	_modal_reset.add_child(cc)
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(560.0, 0.0)
	var sb := _sb(Color(0.11, 0.16, 0.24), Color(1.0, 1.0, 1.0, 0.2), 2, 20)
	sb.content_margin_left = 26.0
	sb.content_margin_right = 26.0
	sb.content_margin_top = 22.0
	sb.content_margin_bottom = 22.0
	panel.add_theme_stylebox_override("panel", sb)
	cc.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	panel.add_child(v)
	var title := _mk_label(v, "처음부터 다시 숨길까요?", 26, Color(0.96, 0.97, 0.99))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var desc := _mk_label(v, "10억 톤 우드칩 더미와 모든 업그레이드·출하 기록이 초기화되고,\n새 위치에 클립 1개가 다시 묻힙니다.", 18, Color(0.78, 0.84, 0.92))
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)
	var cancel := _mk_button(row, _t("취소", "Cancel"), 21)
	cancel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(cancel, Color(0.28, 0.33, 0.4), Color.WHITE, Color(1.0, 1.0, 1.0, 0.2), 21)
	cancel.pressed.connect(_close_modals)
	var ok := _mk_button(row, _t("초기화", "Reset"), 21)
	ok.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(ok, Color(0.92, 0.35, 0.05), Color.WHITE, Color(1.0, 0.8, 0.6, 0.5), 21)
	ok.pressed.connect(_confirm_full_reset)


func _build_win_modal() -> void:
	_modal_win = Control.new()
	_modal_win.mouse_filter = Control.MOUSE_FILTER_STOP
	_ui_root.add_child(_modal_win)
	_modal_win.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_win.visible = false
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.68)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_modal_win.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var cc := CenterContainer.new()
	_modal_win.add_child(cc)
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(600.0, 0.0)
	var sb := _sb(Color(0.11, 0.16, 0.24), Color(0.98, 0.75, 0.14, 0.7), 2, 20)
	sb.content_margin_left = 28.0
	sb.content_margin_right = 28.0
	sb.content_margin_top = 24.0
	sb.content_margin_bottom = 24.0
	panel.add_theme_stylebox_override("panel", sb)
	cc.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	panel.add_child(v)
	var title := _mk_label(v, "🎉 클립 발견!!", 30, Color(0.99, 0.88, 0.28))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_win_desc = _mk_label(v, "", 20, Color(0.9, 0.93, 0.97))
	_win_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)
	var keep := _mk_button(row, _t("더 파기", "Keep Digging"), 21)
	keep.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(keep, Color(0.28, 0.33, 0.4), Color.WHITE, Color(1.0, 1.0, 1.0, 0.2), 21)
	keep.pressed.connect(_close_modals)
	_win_restart = _mk_button(row, _t("새 우드칩 더미 도전", "New Woodchip Pile"), 21)
	_win_restart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(_win_restart, Color(0.09, 0.6, 0.24), Color.WHITE, Color(0.73, 0.97, 0.82), 21)
	_win_restart.pressed.connect(_on_win_restart)


func _set_modals_open(open: bool) -> void:
	_modal_any_open = open
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if open else Input.MOUSE_MODE_CAPTURED
	if open:
		hold_dig = false


func _close_modals() -> void:
	_modal_skill.visible = false
	_modal_dex.visible = false
	_modal_reset.visible = false
	_modal_win.visible = false
	_skill_open = false
	_dex_open = false
	_set_modals_open(false)


func _open_skill_tree() -> void:
	_close_modals()
	_rebuild_skill_tree()
	_modal_skill.visible = true
	_skill_open = true
	_set_modals_open(true)


func _open_dex() -> void:
	_close_modals()
	_rebuild_dex()
	_modal_dex.visible = true
	_dex_open = true
	_set_modals_open(true)


func _open_reset_confirm() -> void:
	_close_modals()
	_modal_reset.visible = true
	_set_modals_open(true)


func _show_win_modal() -> void:
	_close_modals()
	_modal_win.visible = true
	_set_modals_open(true)


func _show_toast(msg: String, kind: String = "") -> void:
	_lbl_toast.text = msg
	var panel: PanelContainer = _lbl_toast.get_meta("panel")
	var sb: StyleBoxFlat = panel.get_theme_stylebox("panel")
	if kind == "rare":
		sb.border_color = Color(0.98, 0.75, 0.14)
		_lbl_toast.add_theme_color_override("font_color", Color(0.99, 0.94, 0.54))
	else:
		sb.border_color = Color(1.0, 1.0, 1.0, 0.25)
		_lbl_toast.add_theme_color_override("font_color", Color.WHITE)
	panel.modulate.a = 1.0
	_toast_timer = 2.1


func _spawn_grain_pop(n: float, label: String, color: Color) -> void:
	var l := Label.new()
	l.text = (label + " " if label != "" else "-") + _fmt_mass(n)
	l.add_theme_font_size_override("font_size", 24)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.8))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_root.add_child(l)
	l.position = Vector2(960.0 + randf_range(-90.0, 90.0) - 60.0, 470.0)
	l.size = Vector2(240.0, 30.0)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", 470.0 - 96.0, 0.62).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "modulate:a", 0.0, 0.62).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(l.queue_free)


func _on_toggle_lang() -> void:
	lang_en = not lang_en
	_refresh_static_lang()
	_refresh_hud()
	if _skill_open:
		_rebuild_skill_tree()
	if _dex_open:
		_rebuild_dex()
	_mark_meta_dirty()


func _on_toggle_sound() -> void:
	sound_on = not sound_on
	_btn_sound.text = "🔊" if sound_on else "🔇"
	_mark_meta_dirty()


func _refresh_static_lang() -> void:
	_btn_lang.text = "KO" if lang_en else "EN"
	_btn_sound.text = "🔊" if sound_on else "🔇"
	_btn_dex.text = _t("📚 도감 ", "📚 Dex ") + "%d/%d" % [collected_clips.size(), CLIP_TIERS.size()]
	_btn_skill.text = _t("🛠️ 스킬트리", "🛠️ Skills")
	if lang_en:
		_lbl_hint.text = "WASD Move · Click Lock Mouse (ESC unlock) · LMB Dig · Tab/E/B Skills · 1 Cannon · 2 Dash · 3 Auto · R Pour / Send Carrier · F Pick · G Dispatch · L Lang"
	else:
		_lbl_hint.text = "WASD 이동 · 클릭 시점고정(ESC 해제) · 좌클릭 파기 · Tab/E/B 스킬트리 · 1 투입 · 2 돌진 · 3 자동 · R 쏟기/캐리어 조기투입 · F 줍기 · G 출하 · L 언어"


func _set_lbl(lbl, txt: String) -> void:
	# Only touch Label.text when it actually changed: avoids per-refresh text shaping / re-layout churn.
	if lbl != null and lbl.text != txt:
		lbl.text = txt


func _refresh_hud() -> void:
	if _lbl_remain == null:
		return
	var rem: float = _remaining()
	var pct: float = minf(100.0, (grains_removed / TOTAL_GRAINS) * 100.0)
	_set_lbl(_lbl_remain, _fmt_mass(rem))
	_bar.value = pct
	var pct_str: String = "0%"
	if pct > 0.0:
		if pct < 0.0001:
			pct_str = "%.7f%%" % pct
		elif pct < 0.01:
			pct_str = "%.5f%%" % pct
		elif pct < 1.0:
			pct_str = "%.3f%%" % pct
		else:
			pct_str = "%.1f%%" % pct
	_lbl_pct.text = pct_str
	_set_lbl(_lbl_money, "💰 " + _fmt_money(float(money)))
	var w: Variant = _cur_weapon()
	var t_info: Dictionary = _cur_tier()
	if w != null:
		_set_lbl(_lbl_dps, str(w["emo"]) + " " + _fmt_mass(float(w["gps"]) * _eff_mult()) + _t("/초", "/s"))
	else:
		_set_lbl(_lbl_dps, "🪏 " + _fmt_mass(_single_tap()))
	if won:
		_set_lbl(_lbl_clipstat, str(t_info["emo"]) + _t(" 회수!", " Claimed!"))
	elif nail_exposed:
		_set_lbl(_lbl_clipstat, str(t_info["emo"]) + _t(" 발견!", " Found!"))
	else:
		_set_lbl(_lbl_clipstat, str(t_info["emo"]) + " " + _t(str(t_info["name"]), str(t_info["en"])))
	_set_lbl(_btn_dex, _t("📚 도감 ", "📚 Dex ") + "%d/%d" % [collected_clips.size(), CLIP_TIERS.size()])

	# --- action buttons (clip CTA has priority over ship/pour)
	var ready_lanes: Array = _full_ready_lanes()
	var truck_ready: bool = ready_lanes.size() > 0
	var nail_dist: float = Vector2(nail_pos.x - player_pos.x, nail_pos.z - player_pos.z).length()
	var nail_cta_on: bool = nail_exposed and not won and nail_dist < 5.5
	_btn_nail.visible = nail_cta_on
	_btn_ship.visible = truck_ready and not nail_cta_on
	if _btn_ship.visible:
		var est_pay: int = roundi(float(_cur_truck()["pay"]) * _coin_mult()) * ready_lanes.size()
		if ready_lanes.size() > 1:
			_btn_ship.text = _t("🚚 %d대 동시 출하 (+" % ready_lanes.size(), "🚚 Dispatch %d trucks (+" % ready_lanes.size()) + _fmt_money(float(est_pay)) + ")"
		else:
			_btn_ship.text = _t("🚚 %s 출하하기 (+" % str(_cur_truck()["name"]), "🚚 Dispatch %s (+" % str(_cur_truck()["en"])) + _fmt_money(float(est_pay)) + ")"
	var near_lane: int = _facing_hopper()
	var near_hop: bool = near_lane >= 0
	var auto_carrier: bool = container_idx >= 2
	_btn_pour.visible = (not truck_ready) and carried > 0.0 and not nail_cta_on and (auto_carrier or near_hop) and (not auto_carrier or _first_parked_carrier() >= 0)
	if auto_carrier:
		if carried > 0.0:
			if _first_parked_carrier() >= 0:
				_btn_pour.text = _t("🚚 캐리어 투입 보내기! (", "🚚 Send Carrier! (") + _fmt_mass(carried) + ")"
			else:
				_btn_pour.text = _t("🚚 캐리어 복귀 중... (", "🚚 Carrier returning... (") + _fmt_mass(carried) + ")"
	else:
		_btn_pour.text = _t("🪣 투입구에 쏟기! (", "🪣 Pour into Hopper! (") + _fmt_mass(carried) + ")"

	# --- right-side skill action buttons
	_btn_auto.visible = int(upg.get("autoToggle", 0)) > 0
	_btn_auto.text = "AUTO ON" if auto_on else "AUTO"
	_btn_charge.visible = int(upg.get("charge", 0)) > 0
	_btn_charge.disabled = charge_cd > 0.0
	_btn_charge.text = ("⚡ %ds" % int(ceil(charge_cd))) if charge_cd > 0.0 else _t("⚡ 돌진", "⚡ Dash")
	_btn_cannon.visible = _cur_animal() != null
	if _cur_animal() != null:
		var an: Dictionary = _cur_animal()
		_btn_cannon.disabled = cannon_cd > 0.0
		_btn_cannon.text = (str(an["emo"]) + " %ds" % int(ceil(cannon_cd))) if cannon_cd > 0.0 else (str(an["emo"]) + _t(" 투입", " Deploy"))

	# --- buff / lane pills (rebuild only when the text signature changes)
	var parts: Array = []
	var c: Dictionary = _cur_container()
	var full: bool = carried >= float(c["cap"])
	parts.append("%s %s %s/%s%s" % [str(c["emo"]), _t(str(c["name"]), str(c["en"])), _fmt_mass(carried), _fmt_mass(float(c["cap"])), _t(" (가득!)", " (FULL!)") if full else ""])
	var u_lanes: int = _unlocked_lanes()
	var cap_t: float = float(_cur_truck()["cap"]) / 1000.0
	if u_lanes <= 1:
		var s1: String = "%s %s %.2f/%.1ft" % [str(_cur_truck()["emo"]), _t(str(_cur_truck()["name"]), str(_cur_truck()["en"])), float(lanes[0]["load_kg"]) / 1000.0, cap_t]
		if trucks_shipped > 0:
			s1 += " · %d%s" % [trucks_shipped, _t("차", " sent")]
		parts.append(s1)
	else:
		var lane_strs := PackedStringArray()
		for li in range(u_lanes):
			lane_strs.append("%d호 %.2f/%.1ft" % [li + 1, float(lanes[li]["load_kg"]) / 1000.0, cap_t])
		var s2: String = str(_cur_truck()["emo"]) + " " + " · ".join(lane_strs)
		if trucks_shipped > 0:
			s2 += (" (%d차)" % trucks_shipped) if not lang_en else (" (%d sent)" % trucks_shipped)
		parts.append(s2)
	if haul_bot_remaining > 0.0:
		parts.append("🤖 " + _t("자동 운반기 ", "Loader ") + _fmt_mass(haul_bot_remaining) + _t(" 남음", " left"))
	if container_idx >= 2 and _carrier_hauling():
		parts.append("🚚 " + _t("캐리어 투입 중...", "Carrier hauling..."))
	if container_idx >= 2 and _manual_weapon_index() == 2 and not won:
		var cbuf_full: bool = cyclone_buf >= CYCLONE_BUF_MAX - 0.01
		parts.append("🌀 " + _t("싸이클론 저장 ", "Cyclone tank ") + "%s/%skg" % [_fmt_int(roundi(cyclone_buf)), _fmt_int(int(CYCLONE_BUF_MAX))] + (_t(" (가득!)", " (FULL!)") if cbuf_full else ""))
	if buff_boost > 0.0:
		parts.append("⚡ 부스터 3x · %ds" % int(ceil(buff_boost)))
	if buff_gold > 0.0:
		parts.append("🪙 2배 %ds" % int(ceil(buff_gold)))
	var sig: String = "|".join(PackedStringArray(parts))
	if sig != _buff_sig:
		_buff_sig = sig
		for ch in _buff_box.get_children():
			_buff_box.remove_child(ch)
			ch.queue_free()
		for pi in range(parts.size()):
			var pill := PanelContainer.new()
			var col_bg := Color(0.6, 0.22, 0.04, 0.9)
			if pi > 0:
				col_bg = Color(0.08, 0.2, 0.42, 0.88)
			var psb := _sb(col_bg, Color(1.0, 1.0, 1.0, 0.3), 1, 14)
			psb.content_margin_left = 12.0
			psb.content_margin_right = 12.0
			psb.content_margin_top = 5.0
			psb.content_margin_bottom = 5.0
			pill.add_theme_stylebox_override("panel", psb)
			pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_buff_box.add_child(pill)
			var pl := _mk_label(pill, parts[pi], 17, Color.WHITE)
			pl.add_theme_constant_override("outline_size", 3)
			pl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.5))

# ---------------------------------------------------------------------------
#  ECONOMY FORMULAS (exact web formulas)
# ---------------------------------------------------------------------------
func _perm_coin_bonus() -> float:
	var sum: float = 0.0
	for t in CLIP_TIERS:
		if collected_clips.has(int(t["idx"])):
			sum += float(t["coin_bonus"])
	return sum


func _perm_dig_mult() -> float:
	var m: float = 1.0
	for t in CLIP_TIERS:
		if collected_clips.has(int(t["idx"])):
			m *= float(t["dig_mult"])
	return m


func _is_dual_active() -> bool:
	# permanent dual-wield upgrade (skill tree) only — the old temporary 쌍수 pickup is gone
	return int(upg.get("dualWield", 0)) > 0


func _work_mult() -> float:
	# booster pickup: EVERY work speed (player dig/suck, autonomous carriers, conveyor belts, heavy
	# machines, direct pipes) runs x BOOST_MULT while buff_boost is running.
	return BOOST_MULT if buff_boost > 0.0 else 1.0


func _coin_mult() -> float:
	return (1.0 + float(upg.get("golden", 0)) * 0.3 + _perm_coin_bonus()) * (2.0 if buff_gold > 0.0 else 1.0)


func _area_mult() -> float:
	return 1.0 + float(upg.get("biggerArea", 0)) * 0.12


func _eff_mult() -> float:
	return (1.0 + float(upg.get("biggerArea", 0)) * 0.25) * _perm_dig_mult() * (2.0 if _is_dual_active() else 1.0) * _work_mult()


func _carry_cap() -> float:
	return float(_cur_container()["cap"])


func _is_carry_full() -> bool:
	return carried >= _carry_cap()


func _single_tap() -> float:
	var w: Variant = _cur_weapon()
	if w == null:
		# 기본 막삽: realistic 5 kg per dig (no fake 60 kg hand shovel)
		return 5.0 * (2.0 if _is_dual_active() else 1.0) * _work_mult()
	return roundf(float(w["tap"]) * _eff_mult())


func _hold_interval() -> float:
	return maxf(0.07, 0.14 * pow(0.90, float(upg.get("holdPick", 0))))


func _hold_gps() -> float:
	var w: Variant = _cur_weapon()
	if w != null or int(upg.get("holdPick", 0)) > 0:
		return roundf(_single_tap() / _hold_interval())
	return 0.0


func _radius() -> float:
	var w: Variant = _cur_weapon()
	return (float(w["rad"]) if w != null else 0.48) * _area_mult()


func _depth() -> float:
	var w: Variant = _cur_weapon()
	return (float(w["depth"]) if w != null else 0.08) * (1.0 + float(upg.get("biggerArea", 0)) * 0.08)


func _reach() -> float:
	var w: Variant = _cur_weapon()
	return float(w["reach"]) if w != null else 4.2


func _buff_dur() -> float:
	return roundf(30.0 * (1.0 + float(upg.get("crate_dur", 0)) * 0.2))


func _facing_hopper() -> int:
	# Strict per-hopper interaction: returns the exact lane index (0 / 1 / 2) of the unlocked intake
	# hopper the player is standing near and facing, or -1 when none. Locked lanes' hoppers are ignored.
	if cam == null:
		return -1
	var fwd: Vector3 = -cam.global_transform.basis.z
	fwd.y = 0.0
	if fwd.length_squared() < 0.000001:
		return -1
	fwd = fwd.normalized()
	var best: int = -1
	var best_score: float = -1.0
	for mi in _active_hopper_machines():
		var hp: Vector3 = _machine_hopper_center(mi)
		var dx: float = hp.x - player_pos.x
		var dz: float = hp.z - player_pos.z
		var dist: float = sqrt(dx * dx + dz * dz)
		if dist < 7.5:
			var to_hop := Vector3(dx, 0.0, dz).normalized()
			var dot_h: float = fwd.dot(to_hop)
			if dot_h > 0.42:
				var score: float = dot_h - dist * 0.035
				if score > best_score:
					best_score = score
					best = mi
	return best


# ---------------------------------------------------------------------------
#  DIGGING / DEFORM / SLOW SLUMP
# ---------------------------------------------------------------------------
func _deform_at(wx: float, wz: float, rad: float, depth: float) -> float:
	var removed: float = 0.0
	var weighted: float = 0.0
	var max_weighted: float = 0.0
	var r2: float = rad * rad
	var gx0: int = clampi(int(floor(wx - GRID_X0 - rad)), 0, M_SEG_X)
	var gx1: int = clampi(int(ceil(wx - GRID_X0 + rad)), 0, M_SEG_X)
	var gz0: int = clampi(int(floor(wz - GRID_Z0 - rad)), 0, M_SEG_Z)
	var gz1: int = clampi(int(ceil(wz - GRID_Z0 + rad)), 0, M_SEG_Z)
	for gz in range(gz0, gz1 + 1):
		var vz: float = GRID_Z0 + float(gz)
		var base: int = gz * STRIDE
		var dz: float = vz - wz
		for gx in range(gx0, gx1 + 1):
			var vx: float = GRID_X0 + float(gx)
			var dx: float = vx - wx
			var d2: float = dx * dx + dz * dz
			if d2 < r2:
				var fall: float = 1.0 - sqrt(d2) / rad
				max_weighted += fall
				var i: int = base + gx
				var cur: float = heights[i]
				if cur <= 0.0:
					continue
				var raw_next: float = cur - depth * fall
				var next_y: float = -0.02 if raw_next <= 0.08 else raw_next
				var delta: float = maxf(0.0, cur - maxf(0.0, raw_next))
				if delta > 0.0001:
					heights[i] = next_y
					removed += delta
					var depth_ratio: float = minf(1.0, delta / maxf(0.0001, depth * fall))
					var thick_ratio: float = minf(1.0, cur / 0.25)
					weighted += fall * depth_ratio * thick_ratio
	var raw_ratio: float = 0.0
	if max_weighted > 0.0:
		raw_ratio = clampf(weighted / max_weighted, 0.0, 1.0)
	last_deform_ratio = minf(1.0, raw_ratio / 0.45)
	if removed > 0.0:
		cur_vol = maxf(0.0, cur_vol - removed)
		_sync_terrain_region(gx0, gx1, gz0, gz1)
		_check_nail_exposed()
		_check_buried_coins(wx, wz, rad)
		_queue_slow_slump(wx, wz, rad)
		_schedule_terrain_save()
	return removed


func _queue_slow_slump(wx: float, wz: float, rad: float) -> void:
	slump_x = wx
	slump_z = wz
	slump_r = clampf(rad + 3.2, 4.0, 10.0)
	slump_timer = 3.6


func _slow_slump_step(wx: float, wz: float, rad: float) -> bool:
	var g_min_x: int = maxi(1, int(floor(wx - GRID_X0 - rad)))
	var g_max_x: int = mini(M_SEG_X - 1, int(ceil(wx - GRID_X0 + rad)))
	var g_min_z: int = maxi(1, int(floor(wz - GRID_Z0 - rad)))
	var g_max_z: int = mini(M_SEG_Z - 1, int(ceil(wz - GRID_Z0 + rad)))
	var changed: bool = false
	var total_move: float = 0.0
	var best_move: float = 0.0
	var best_gx: int = 0
	var best_gz: int = 0
	var best_dx: int = 0
	var best_dz: int = 0
	for gz in range(g_min_z, g_max_z + 1):
		var base: int = gz * STRIDE
		for gx in range(g_min_x, g_max_x + 1):
			var i: int = base + gx
			var h: float = heights[i]
			if h <= 0.12:
				continue
			var max_excess: float = 0.0
			var low_i: int = -1
			var j: int = i + 1
			var nh: float = maxf(0.0, heights[j])
			var ex: float = (h - nh) - SLUMP_MAX_DIFF
			if ex > max_excess:
				max_excess = ex
				low_i = j
			j = i - 1
			nh = maxf(0.0, heights[j])
			ex = (h - nh) - SLUMP_MAX_DIFF
			if ex > max_excess:
				max_excess = ex
				low_i = j
			j = i + STRIDE
			nh = maxf(0.0, heights[j])
			ex = (h - nh) - SLUMP_MAX_DIFF
			if ex > max_excess:
				max_excess = ex
				low_i = j
			j = i - STRIDE
			nh = maxf(0.0, heights[j])
			ex = (h - nh) - SLUMP_MAX_DIFF
			if ex > max_excess:
				max_excess = ex
				low_i = j
			if low_i >= 0 and max_excess > 0.02:
				var move: float = minf(SLUMP_MAX_STEP, max_excess * SLUMP_RATE)
				var next_hi: float = h - move
				var next_lo: float = maxf(0.0, heights[low_i]) + move
				heights[i] = -0.02 if next_hi <= 0.04 else next_hi
				heights[low_i] = -0.02 if next_lo <= 0.04 else next_lo
				changed = true
				total_move += move
				if move > best_move:
					best_move = move
					best_gx = gx
					best_gz = gz
					var diff_i: int = low_i - i
					if diff_i == 1:
						best_dx = 1
						best_dz = 0
					elif diff_i == -1:
						best_dx = -1
						best_dz = 0
					elif diff_i == STRIDE:
						best_dx = 0
						best_dz = 1
					else:
						best_dx = 0
						best_dz = -1
	if changed:
		_sync_terrain_region(g_min_x - 1, g_max_x + 1, g_min_z - 1, g_max_z + 1)
		_schedule_terrain_save()
		# 4) tumbling / sliding woodchip slope particles wherever height actually moved downhill
		if best_move > 0.008 and total_move > 0.0 and _slump_fx_cd <= 0.0:
			var fx_x: float = GRID_X0 + float(best_gx) + 0.5 + float(best_dx) * 0.5
			var fx_z: float = GRID_Z0 + float(best_gz) + 0.5 + float(best_dz) * 0.5
			var fx_y: float = _get_height_at(fx_x, fx_z)
			var steep: float = clampf(best_move * 14.0, 0.15, 1.3)
			var down_dir: Vector3 = Vector3(float(best_dx), -(1.0 + steep), float(best_dz))
			_emit_slump_fx(Vector3(fx_x, fx_y + 0.07, fx_z), down_dir, clampf(best_move / SLUMP_MAX_STEP, 0.25, 1.0))
	return changed


func _vac_mode() -> bool:
	# Fixed cyclone air vacuum + autonomous carrier fleet: sucked kg go through the cyclone tank buffer.
	return _manual_weapon_index() == 2 and container_idx >= 2 and not won


func _add_vacuum_grains(n: float) -> int:
	# Cyclone-vacuum fleet mode: sucked kg are stored inside the FIXED CYCLONE tank buffer (max 1,000 kg)
	# instead of the hand container. 1:1 kg — adds only what fits; returns the integer kg added.
	var space: float = maxf(0.0, CYCLONE_BUF_MAX - cyclone_buf)
	var add: float = minf(roundf(n), space)
	if add <= 0.0:
		return 0
	cyclone_buf = minf(CYCLONE_BUF_MAX, cyclone_buf + add)
	grains_removed = minf(TOTAL_GRAINS, grains_removed + add)
	_mark_meta_dirty()
	if grains_removed >= TOTAL_GRAINS and not nail_exposed:
		nail_exposed = true
		_check_nail_exposed()
		_show_toast("📎 10억 톤 우드칩을 모두 빼고 마지막 클립을 찾았어요!!", "rare")
	return int(add)


func _add_sucked(n: float) -> int:
	# Single entry point for kg removed by the player's held tool (hold-dig, click dig, dash, aura):
	# cyclone-vacuum fleet mode -> cyclone tank buffer; every other case -> the carried container.
	if _vac_mode():
		return _add_vacuum_grains(n)
	return _add_grains_removed(n)


func _notify_cyclone_full() -> void:
	if _full_toast_cd > 0.0:
		return
	_full_toast_cd = 1.5
	_show_toast(_t("🌀 싸이클론 저장 가득! (%s/%skg) — 캐리어가 비우면 자동으로 이어서 흡입!" % [_fmt_int(roundi(cyclone_buf)), _fmt_int(int(CYCLONE_BUF_MAX))], "🌀 Cyclone tank FULL! (%s/%skg) — resumes as soon as a carrier empties it!" % [_fmt_int(roundi(cyclone_buf)), _fmt_int(int(CYCLONE_BUF_MAX))]), "rare")


func _add_grains_removed(n: float, bypass_cap: bool = false, to_carried: bool = true) -> int:
	# Single kg accounting entry point for everything taken out of the pile by the player.
	# `to_carried = false` is used by belt-direct sources (auto loader bot): the same kg is credited
	# to grains_removed and fed to the belt once, never double-counted into the hand container.
	# Returns the exact integer kg actually added (<= remaining carry space unless bypass_cap).
	var add: int = maxi(0, roundi(n))
	if not bypass_cap:
		var space: int = maxi(0, roundi(_carry_cap() - carried))
		if space <= 0:
			return 0
		add = mini(add, space)
	if add <= 0:
		return 0
	grains_removed = minf(TOTAL_GRAINS, grains_removed + float(add))
	if to_carried:
		carried = minf(_carry_cap(), carried + float(add))
	_mark_meta_dirty()
	if grains_removed >= TOTAL_GRAINS and not nail_exposed:
		nail_exposed = true
		_check_nail_exposed()
		_show_toast("📎 10억 톤 우드칩을 모두 빼고 마지막 클립을 찾았어요!!", "rare")
	return add


func _notify_carry_full() -> void:
	if _full_toast_cd > 0.0:
		return
	_full_toast_cd = 1.5
	var c: Dictionary = _cur_container()
	if container_idx >= 2:
		if _first_parked_carrier() < 0:
			_show_toast(str(c["emo"]) + " " + _t(str(c["name"]) + " 복귀 중... 잠시만요!", str(c["en"]) + " returning... one moment!"), "")
			return
		_show_toast(str(c["emo"]) + " " + _t(str(c["name"]) + " 가득 참! (%s/%s) 자동 투입 출발!" % [_fmt_mass(carried), _fmt_mass(float(c["cap"]))], str(c["en"]) + " FULL! (%s/%s) Auto-dispatching!" % [_fmt_mass(carried), _fmt_mass(float(c["cap"]))]), "rare")
		return
	_show_toast(str(c["emo"]) + " " + _t(str(c["name"]) + " 가득 참! (%s/%s) 투입구로 가세요!" % [_fmt_mass(carried), _fmt_mass(float(c["cap"]))], str(c["en"]) + " FULL! (%s/%s) Pour at hopper!" % [_fmt_mass(carried), _fmt_mass(float(c["cap"]))]), "rare")


func _play_dig_sfx() -> void:
	if weapon_idx < 0:
		_play_sfx("dig0", -8.0)
	elif weapon_idx == 0:
		_play_sfx("dig1", -5.0)
	elif weapon_idx == 1:
		_play_sfx("dig1", -3.0)
	elif weapon_idx == 2:
		_play_sfx("dig0", -2.0)
	elif weapon_idx == 3:
		_play_sfx("dig2", -4.0)
	else:
		_play_sfx("dig2", -2.0)


func _perform_dig(wx: float, wz: float, wy: float, mult: float, show_pop: bool) -> void:
	if won or wy <= 0.03:
		return
	if _autonomous_dig_blocked():
		_notify_wait_carrier()
		return
	if _hand_tool_dig_blocked():
		_notify_carrier_too_far()
		return
	var vac_buf: bool = _vac_mode()
	if (not vac_buf) and _is_carry_full():
		_notify_carry_full()
		return
	# 1:1 mass: only bite as deep as the remaining space can accept (so a near-full container / full
	# cyclone buffer never tears a full-size hole out of the pile while crediting only a few kg).
	var space: float = maxf(0.0, float(roundi((CYCLONE_BUF_MAX - cyclone_buf) if vac_buf else (_carry_cap() - carried))))
	if space <= 0.0:
		if vac_buf:
			_notify_cyclone_full()
		else:
			_notify_carry_full()
		return
	var expected: float = maxf(1.0, _single_tap() * mult)
	var bite_scale: float = clampf(space / expected, 0.0, 1.0)
	var removed: float = _deform_at(wx, wz, _radius(), _depth() * minf(2.0, mult) * bite_scale)
	if removed <= 0.0:
		return
	dig_count += 1
	var ratio: float = maxf(0.02, last_deform_ratio)
	var g: float = clampf(maxf(1.0, roundf(_single_tap() * mult * ratio)), 1.0, space)
	_add_sucked(g)
	if show_pop:
		_spawn_grain_pop(g, "", Color(1.0, 0.96, 0.82))
	_spawn_burst(wx, wy, wz, 7, false)
	swing_anim = 1.0
	shake_amt = minf(0.11, shake_amt + (0.045 if weapon_idx >= 3 else 0.022))
	_play_dig_sfx()
	_check_crates_hit(wx, wz, _radius())
	if nail_exposed and not won:
		_show_toast("📎 앗!! 우드칩 속에서 클립이 튀어나왔어요!!", "rare")
	_mark_meta_dirty()
	_refresh_hud()


func _raycast_terrain(origin: Vector3, dir: Vector3, max_dist: float) -> Vector3:
	var step: float = 0.12
	var t: float = 0.25
	var prev_t: float = 0.0
	var hit_t: float = -1.0
	while t <= max_dist:
		var p: Vector3 = origin + dir * t
		if p.x >= GRID_X0 and p.x <= GRID_X1 and p.z >= GRID_Z0 and p.z <= GRID_Z1:
			if p.y <= _get_height_at(p.x, p.z):
				hit_t = t
				break
		prev_t = t
		t += step
	if hit_t < 0.0:
		return Vector3(0.0, -1.0, 0.0)
	var lo: float = prev_t
	var hi: float = hit_t
	for _i in range(10):
		var mid: float = (lo + hi) * 0.5
		var pm: Vector3 = origin + dir * mid
		if pm.y <= _get_height_at(pm.x, pm.z):
			hi = mid
		else:
			lo = mid
	var pf: Vector3 = origin + dir * hi
	pf.y = _get_height_at(pf.x, pf.z)
	return pf


func _can_step_to(from_x: float, from_z: float, to_x: float, to_z: float) -> bool:
	var cur_h: float = _get_height_at(from_x, from_z)
	var next_h: float = _get_height_at(to_x, to_z)
	var dx: float = to_x - from_x
	var dz: float = to_z - from_z
	var dist: float = sqrt(dx * dx + dz * dz)
	if dist < 0.00001:
		return true
	var dh: float = next_h - cur_h
	if dh > HUMAN_MAX_STEP_UP:
		return false
	if dh > FREE_STEP_H and (dh / dist) > HUMAN_MAX_SLOPE:
		return false
	var dir_x: float = dx / dist
	var dir_z: float = dz / dist
	var probe_h: float = _get_height_at(to_x + dir_x * 0.55, to_z + dir_z * 0.55)
	if probe_h - cur_h > HUMAN_MAX_STEP_UP and probe_h > next_h + 0.12:
		return false
	return true


# ---------------------------------------------------------------------------
#  PLAYER SOLID-STRUCTURE COLLISION (XZ circle vs AABB / circle push-out)
# ---------------------------------------------------------------------------
func _setup_player_colliders() -> void:
	# Static colliders derived from the real construction geometry (world metres):
	#  - every intake hopper body (scaled 1.6x, rotated 90 deg): x = lx +- 2.128, z = -5.246 .. -1.086
	#  - every conveyor's LOW intake run (belt centreline below BELT_WALK_UNDER_H = 3.9 m): x = lx +- 1.18,
	#    from the intake z = -5.0 toward the exit until the belt is high enough to walk under; the
	#    elevated part of every conveyor stays open so the player passes cleanly beneath it
	#  - fixed cyclone tank leg footprint:   x = CYCLONE_POS.x +- 2.96, z = CYCLONE_POS.z +- 2.56
	#  - motorized hose reel (legs / motor / fairlead): x = HOSE_REEL_POS.x - 1.26 .. + 1.32,
	#    z = HOSE_REEL_POS.z - 1.30 .. + 1.20
	_static_col_boxes.clear()
	_static_col_circles.clear()
	var hb_x: float = 2.13
	for li in range(conv_machines.size()):
		var lx: float = float(CONVEYOR_LANES[clampi(li, 0, CONVEYOR_LANES.size() - 1)]["x"])
		# hopper body
		_static_col_boxes.append([lx - hb_x, -5.25, lx + hb_x, -1.09])
		# low belt intake run: belt centreline y(d) = CONV_INTAKE_Y + (CONV_EXIT_Y - CONV_INTAKE_Y) * d / blen
		var blen: float = maxf(0.01, float((conv_machines[li] as Dictionary)["length"]))
		var exit_v: Vector3 = (conv_machines[li] as Dictionary)["exit"]
		var dz_full: float = -(exit_v.z - CONV_INTAKE_Z)
		var d_low: float = clampf((BELT_WALK_UNDER_H - CONV_INTAKE_Y) * blen / maxf(0.01, CONV_EXIT_Y - CONV_INTAKE_Y), 0.5, blen)
		var low_z: float = CONV_INTAKE_Z - d_low * (dz_full / blen)
		_static_col_boxes.append([lx - 1.18, low_z, lx + 1.18, CONV_INTAKE_Z])
	# cyclone tank + hose reel
	_static_col_boxes.append([CYCLONE_POS.x - 2.96, CYCLONE_POS.z - 2.56, CYCLONE_POS.x + 2.96, CYCLONE_POS.z + 2.56])
	_static_col_boxes.append([HOSE_REEL_POS.x - 1.26, HOSE_REEL_POS.z - 1.30, HOSE_REEL_POS.x + 1.32, HOSE_REEL_POS.z + 1.20])
	# shredder floor trestle (posts + crossbar at z = 102, reaches the concrete floor -> always solid)
	_static_col_boxes.append([PILE_CENTER.x - 2.5, 101.75, PILE_CENTER.x + 2.5, 102.25])


func _truck_half_width_world() -> float:
	# Half width of the active truck tier model in world metres (trucks sit rotated +90 deg on the
	# horizontal roads, so the model width is the world Z half-extent).
	var sc: float = float(_cur_truck()["scale"])
	if truck_idx >= 5:
		return 2.55 * sc   # 450t BelAZ mega haul truck (8 m wide body)
	return 1.42 * sc       # 1t..50t cab-over trucks / articulated trailer


func _carrier_col_radius() -> float:
	# World XZ radius of the active autonomous carrier tier (track / bed footprint).
	var base_r: float = 0.80
	if container_idx == 3:
		base_r = 1.22
	elif container_idx == 4:
		base_r = 1.04
	elif container_idx >= 5:
		base_r = 1.42
	return base_r * _carrier_scale() + 0.08


func _collect_dynamic_colliders() -> void:
	_dyn_col_boxes.clear()
	_dyn_col_circles.clear()
	# trucks: parked bay trucks + departing trucks driving straight out east
	var re: float = _truck_rear_extent()
	var fe: float = _truck_front_extent()
	var hw: float = _truck_half_width_world()
	for ln in lanes:
		if int(ln["idx"]) >= _unlocked_lanes():
			continue
		for tr in (ln["queue"] as Array):
			var g: Node3D = (tr as Dictionary)["group"]
			if g == null or not is_instance_valid(g) or not g.visible:
				continue
			_dyn_col_boxes.append([g.position.x - re, g.position.z - hw, g.position.x + fe, g.position.z + hw])
	for d in departing_trucks:
		var dg: Node3D = (d as Dictionary)["group"]
		if dg == null or not is_instance_valid(dg):
			continue
		_dyn_col_boxes.append([dg.position.x - re, dg.position.z - hw, dg.position.x + fe, dg.position.z + hw])
	# autonomous carriers
	var cr: float = _carrier_col_radius()
	var n: int = mini(_carrier_count(), shuttles.size())
	for si in range(n):
		var sh: Dictionary = shuttles[si]
		var sn: Node3D = sh["node"]
		if sn == null or not is_instance_valid(sn) or not sn.visible:
			continue
		_dyn_col_circles.append([sn.position.x, sn.position.z, cr])


func _circle_box_push(px: float, pz: float, r: float, minx: float, minz: float, maxx: float, maxz: float) -> Array:
	# Push-out vector [dx, dz] for a circle at (px, pz) overlapping an XZ box; empty = no contact.
	var cx: float = clampf(px, minx, maxx)
	var cz: float = clampf(pz, minz, maxz)
	var dx: float = px - cx
	var dz: float = pz - cz
	var d2: float = dx * dx + dz * dz
	if d2 >= r * r:
		return []
	if d2 > 0.0000001:
		var d: float = sqrt(d2)
		var push: float = r - d
		return [dx / d * push, dz / d * push]
	# circle centre is INSIDE the box -> leave through the nearest face
	var ex_l: float = px - minx
	var ex_r: float = maxx - px
	var ez_t: float = pz - minz
	var ez_b: float = maxz - pz
	var m: float = minf(minf(ex_l, ex_r), minf(ez_t, ez_b))
	if m == ex_l:
		return [-(ex_l + r), 0.0]
	if m == ex_r:
		return [ex_r + r, 0.0]
	if m == ez_t:
		return [0.0, -(ez_t + r)]
	return [0.0, ez_b + r]


func _circle_circle_push(px: float, pz: float, r: float, cx: float, cz: float, cr: float) -> Array:
	var dx: float = px - cx
	var dz: float = pz - cz
	var rr: float = r + cr
	var d2: float = dx * dx + dz * dz
	if d2 >= rr * rr:
		return []
	if d2 > 0.0000001:
		var d: float = sqrt(d2)
		var push: float = rr - d
		return [dx / d * push, dz / d * push]
	return [0.0, rr]


func _resolve_player_colliders() -> void:
	# Iterative push-out (4 passes max) — after it the player circle is outside every collider and any
	# remaining motion is purely tangential, so walking diagonally into a wall slides along smoothly.
	if not (is_finite(player_pos.x) and is_finite(player_pos.z)):
		player_pos = SPAWN_POS
		return
	_collect_dynamic_colliders()
	var px: float = player_pos.x
	var pz: float = player_pos.z
	var rr: float = PLAYER_COL_R
	for _iter in range(4):
		var moved: bool = false
		for bi in range(_static_col_boxes.size()):
			var b: Array = _static_col_boxes[bi]
			var res: Array = _circle_box_push(px, pz, rr, float(b[0]), float(b[1]), float(b[2]), float(b[3]))
			if res.size() > 0:
				px += float(res[0])
				pz += float(res[1])
				moved = true
		for bi2 in range(_dyn_col_boxes.size()):
			var b2: Array = _dyn_col_boxes[bi2]
			var res2: Array = _circle_box_push(px, pz, rr, float(b2[0]), float(b2[1]), float(b2[2]), float(b2[3]))
			if res2.size() > 0:
				px += float(res2[0])
				pz += float(res2[1])
				moved = true
		# height-aware structures (elevated shredder housing / discharge chute / hood / hanger posts):
		# block only when the player's body [ground + 0.1, ground + 1.9] vertically overlaps the box
		if not _static_col_yboxes.is_empty():
			var gy_b: float = _get_height_at(px, pz)
			var body_lo: float = gy_b + 0.10
			var body_hi: float = gy_b + 1.92
			for bi3 in range(_static_col_yboxes.size()):
				var b3: Array = _static_col_yboxes[bi3]
				if body_hi <= float(b3[4]) or body_lo >= float(b3[5]):
					continue
				var res5: Array = _circle_box_push(px, pz, rr, float(b3[0]), float(b3[1]), float(b3[2]), float(b3[3]))
				if res5.size() > 0:
					px += float(res5[0])
					pz += float(res5[1])
					moved = true
		for ci in range(_static_col_circles.size()):
			var c: Array = _static_col_circles[ci]
			var res3: Array = _circle_circle_push(px, pz, rr, float(c[0]), float(c[1]), float(c[2]))
			if res3.size() > 0:
				px += float(res3[0])
				pz += float(res3[1])
				moved = true
		for ci2 in range(_dyn_col_circles.size()):
			var c2: Array = _dyn_col_circles[ci2]
			var res4: Array = _circle_circle_push(px, pz, rr, float(c2[0]), float(c2[1]), float(c2[2]))
			if res4.size() > 0:
				px += float(res4[0])
				pz += float(res4[1])
				moved = true
		if not moved:
			break
	player_pos.x = clampf(px, PLAYER_MIN_X, PLAYER_MAX_X)
	player_pos.z = clampf(pz, PLAYER_MIN_Z, PLAYER_MAX_Z)


func _player_collider_penetration() -> float:
	# Worst penetration depth of the player circle into any static/dynamic collider (0.0 = fully clear).
	_collect_dynamic_colliders()
	var px: float = player_pos.x
	var pz: float = player_pos.z
	var rr: float = PLAYER_COL_R
	var worst: float = 0.0
	var all_b: Array = []
	all_b.append_array(_static_col_boxes)
	all_b.append_array(_dyn_col_boxes)
	for b in all_b:
		var cx: float = clampf(px, float(b[0]), float(b[2]))
		var cz: float = clampf(pz, float(b[1]), float(b[3]))
		var d: float = sqrt((px - cx) * (px - cx) + (pz - cz) * (pz - cz))
		worst = maxf(worst, rr - d)
	for yb in _static_col_yboxes:
		var gy_p: float = _get_height_at(px, pz)
		if gy_p + 1.92 <= float(yb[4]) or gy_p + 0.10 >= float(yb[5]):
			continue
		var cx3: float = clampf(px, float(yb[0]), float(yb[2]))
		var cz3: float = clampf(pz, float(yb[1]), float(yb[3]))
		var d3: float = sqrt((px - cx3) * (px - cx3) + (pz - cz3) * (pz - cz3))
		worst = maxf(worst, rr - d3)
	var all_c: Array = []
	all_c.append_array(_static_col_circles)
	all_c.append_array(_dyn_col_circles)
	for c in all_c:
		var d2: float = sqrt((px - float(c[0])) * (px - float(c[0])) + (pz - float(c[1])) * (pz - float(c[1])))
		worst = maxf(worst, rr + float(c[2]) - d2)
	return worst


func _move_with_cliff_barrier(dx: float, dz: float, min_x: float, max_x: float, min_z: float, max_z: float) -> void:
	var cx: float = player_pos.x
	var cz: float = player_pos.z
	var nx: float = clampf(cx + dx, min_x, max_x)
	var nz: float = clampf(cz + dz, min_z, max_z)
	if _can_step_to(cx, cz, nx, nz):
		player_pos.x = nx
		player_pos.z = nz
	elif _can_step_to(cx, cz, nx, cz):
		player_pos.x = nx
	elif _can_step_to(cx, cz, cx, nz):
		player_pos.z = nz


# ---------------------------------------------------------------------------
#  CONVEYOR / POUR / DISPATCH / CLIP / PICKUPS / ANIMAL CANNON
# ---------------------------------------------------------------------------
func _belt_span_half(kg: float) -> float:
	var k: float = maxf(1.0, kg)
	return minf(0.22, maxf(0.012, 0.009 + sqrt(k) * 0.0042))


func _spawn_belt_packet(mi: int, grains: float) -> bool:
	if mi < 0 or mi >= lanes.size() or grains <= 0.0:
		return false
	var pk: Array = lanes[mi]["packets"]
	if pk.size() >= 36:
		return false
	pk.append({"u": 0.0, "amt": grains})
	return true


func _pour_carried() -> void:
	if _modal_any_open:
		return
	if carried <= 0.0:
		return
	if container_idx >= 2:
		# autonomous carrier fleet: R (or the pour button) sends the first parked carrier early
		var psi: int = _first_parked_carrier()
		if psi >= 0:
			_launch_shuttle(psi)
		else:
			_show_toast(_t("🚚 캐리어 투입/복귀 중... 잠시만요!", "🚚 Carrier is hauling! One moment!"), "")
		return
	var mi: int = _facing_hopper()
	if mi < 0:
		_show_toast(_t("🪣 컨베이어 투입구 앞에서 쏟아 주세요!", "🪣 Get close to the intake hopper and face it!"), "")
		return
	if not _lane_arrived(lanes[mi]):
		_show_toast(_t("🚚 %d호기 빈 트럭이 진입 중이에요! 잠시만요." % (mi + 1), "🚚 Lane %d empty truck is pulling in! Wait a second." % (mi + 1)), "")
		return
	if not _lane_has_room(mi):
		_show_toast(_t("🚚 %d호기 트럭이 가득 찼어요! [출하] 눌러 주세요!" % (mi + 1), "🚚 Lane %d truck is FULL! Tap Dispatch!" % (mi + 1)), "rare")
		return
	var amt: float = carried
	carried = 0.0
	_feed_belt(mi, amt)
	_play_dig_sfx()
	_spawn_grain_pop(amt, _t("🪣 상차!", "🪣 Loaded!"), Color(0.99, 0.88, 0.28))
	var cap: float = float(_cur_truck()["cap"])
	var est_pct: float = minf(100.0, ((float(lanes[mi]["load_kg"]) + amt) / cap) * 100.0)
	if lang_en:
		_show_toast("🪣 Loaded %s into Hopper #%d! Truck ~%.1f%%" % [_fmt_mass(amt), mi + 1, est_pct], "")
	else:
		_show_toast("🪣 %d호기 투입구에 %s 투입! (트럭 약 %.1f%%)" % [mi + 1, _fmt_mass(amt), est_pct], "")
	_mark_meta_dirty()
	_refresh_hud()


func _spawn_text_pop(txt: String, color: Color, start_y: float = 430.0) -> void:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", 28)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("outline_size", 7)
	l.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.85))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_root.add_child(l)
	l.position = Vector2(700.0, start_y)
	l.size = Vector2(520.0, 36.0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", start_y - 80.0, 1.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "modulate:a", 0.0, 1.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(l.queue_free)


func _dispatch_truck() -> void:
	if _modal_any_open:
		return
	var ready: Array = _full_ready_lanes()
	if ready.is_empty():
		return
	var unit_pay: int = roundi(float(_cur_truck()["pay"]) * _coin_mult())
	var total_pay: int = unit_pay * ready.size()
	trucks_shipped += ready.size()
	money += total_pay
	total_coins += total_pay
	_play_sfx("horn", -3.0)
	var spawn_x: float = _truck_spawn_x()
	for ln in ready:
		ln["full_notified"] = false
		var q: Array = ln["queue"]
		if q.is_empty():
			continue
		var leaving: Dictionary = q.pop_front()
		leaving["speed"] = 1.8
		var li_dep: int = int(ln["idx"])
		leaving["lane_idx"] = li_dep
		leaving["front_ext"] = _truck_front_extent()
		leaving["rear_ext"] = _truck_rear_extent()
		departing_trucks.append(leaving)
		ln["load_kg"] = 0.0
		ln["visual_load_kg"] = 0.0
		ln["pour_stream_timer"] = 0.0
		ln["level_sweep"] = -1.0
		ln["level_done"] = false
		ln["flatness"] = 0.0
		# Fresh empty truck appears on the WEST apron outside its own west entrance gate, facing +X,
		# and drives straight forward in through the west gate once the departing truck has cleared
		# the bay — one-way drive-through, zero reversing.
		var fresh: Dictionary = _build_truck_entity()
		fresh["group"].position = Vector3(spawn_x, 0.0, _lane_road_z(li_dep))
		fresh["group"].rotation.y = PI * 0.5
		q.append(fresh)
	_sync_truck_scale()
	_sync_dump_pile()
	var tr: Dictionary = _cur_truck()
	if lang_en:
		_spawn_text_pop("🚚 ×%d Shipped! +%s" % [ready.size(), _fmt_money(float(total_pay))], Color(0.29, 0.87, 0.5))
		if ready.size() > 1:
			_show_toast("%s %d trucks departing! +%s" % [str(tr["emo"]), ready.size(), _fmt_money(float(total_pay))], "rare")
		else:
			_show_toast("%s %s Departing! +%s (next truck pulling in)" % [str(tr["emo"]), str(tr["en"]), _fmt_money(float(total_pay))], "rare")
	else:
		_spawn_text_pop("🚚 %d대 출하! +%s" % [ready.size(), _fmt_money(float(total_pay))], Color(0.29, 0.87, 0.5))
		if ready.size() > 1:
			_show_toast("%s %d대 동시 출하 출발! (+%s)" % [str(tr["emo"]), ready.size(), _fmt_money(float(total_pay))], "rare")
		else:
			_show_toast("%s %s 출하 출발! 다음 트럭 진입 중 (+%s)" % [str(tr["emo"]), str(tr["name"]), _fmt_money(float(total_pay))], "rare")
	_mark_meta_dirty()
	_refresh_hud()


func _pick_up_nail() -> void:
	if _modal_any_open:
		return
	if not nail_exposed or won:
		return
	won = true
	var t_info: Dictionary = _cur_tier()
	if not collected_clips.has(int(t_info["idx"])):
		collected_clips.append(int(t_info["idx"]))
	_play_sfx("win", -2.0)
	var sec: int = maxi(1, roundi((Time.get_unix_time_from_system() * 1000.0 - start_ms) / 1000.0))
	var cleared: float = (grains_removed / TOTAL_GRAINS) * 100.0
	var cleared_txt: String = ("%.4f%%" % cleared) if grains_removed < TOTAL_GRAINS * 0.01 else ("%.2f%%" % cleared)
	var has_next: bool = int(t_info["idx"]) + 1 < CLIP_TIERS.size()
	if lang_en:
		_win_desc.text = "%s %s registered in the collection! (%d/%d)\nPermanent effect: %s\n\nWoodchip pile removed: %s\nTime: %d min %d sec\nTotal earned: %s" % [
			str(t_info["emo"]), str(t_info["en"]), collected_clips.size(), CLIP_TIERS.size(), str(t_info["bonus_en"]),
			cleared_txt, int(sec / 60), sec % 60, _fmt_money(float(total_coins)),
		]
	else:
		_win_desc.text = "%s %s 도감 등록 완료! (%d/%d)\n영구 효과: %s\n\n깎아낸 우드칩 산: %s\n소요 시간: %d분 %d초\n총 획득 동전: %s" % [
			str(t_info["emo"]), str(t_info["name"]), collected_clips.size(), CLIP_TIERS.size(), str(t_info["bonus_txt"]),
			cleared_txt, int(sec / 60), sec % 60, _fmt_money(float(total_coins)),
		]
	if has_next:
		var nt: Dictionary = CLIP_TIERS[int(t_info["idx"]) + 1]
		_win_restart.text = str(nt["emo"]) + " " + _t(str(nt["name"]), str(nt["en"])) + _t(" 도전!", " Challenge!")
	else:
		_win_restart.text = _t("👑 새 우드칩 더미 자유 도전", "👑 Free New Woodchip Pile")
	_show_win_modal()
	_mark_meta_dirty()
	_refresh_hud()


func _lane_cap_kg(_li: int) -> float:
	# Max tonnage of the truck currently running on lane `li` (all lanes share the equipped tier).
	return float(_cur_truck()["cap"])


func _auto_load_trucks(amount: float) -> Dictionary:
	# Auto-loader pickup loading rule (strict):
	#   1) among the UNLOCKED lanes, pick the highest-tonnage truck first (max cap);
	#   2) tie on capacity -> the truck with the LOWEST current load (fill) first;
	#   3) load 1:1 kg into its bed; a full truck passes the remainder to the next lowest-load truck;
	#   4) if every unlocked truck is full, the remainder waits 1:1 on that lane's belt queue (pending)
	#      -> 0 % loss, nothing is created or destroyed.
	var n_un: int = _unlocked_lanes()
	var count: int = mini(n_un, lanes.size())
	var order: Array = []
	for i in range(count):
		order.append(i)
	order.sort_custom(func(a: int, b: int) -> bool:
		var ca: float = _lane_cap_kg(a)
		var cb: float = _lane_cap_kg(b)
		if absf(ca - cb) > 0.001:
			return ca > cb
		var fa: float = float(lanes[a]["load_kg"])
		var fb: float = float(lanes[b]["load_kg"])
		if absf(fa - fb) > 0.0001:
			return fa < fb
		return a < b)
	var remaining: float = maxf(0.0, amount)
	var alloc: Array = []
	for li in order:
		if remaining <= 0.0001:
			break
		var ln: Dictionary = lanes[li]
		var cap: float = _lane_cap_kg(li)
		var room: float = maxf(0.0, cap - float(ln["load_kg"]))
		if room <= 0.0001:
			continue
		var take: float = minf(room, remaining)
		ln["load_kg"] = float(ln["load_kg"]) + take
		ln["pour_stream_timer"] = maxf(float(ln["pour_stream_timer"]), 1.45)
		ln["kick"] = maxf(float(ln["kick"]), 0.6)
		pit_arrived = minf(TOTAL_GRAINS, pit_arrived + take)
		remaining -= take
		alloc.append({"lane": li, "kg": take})
		if float(ln["load_kg"]) >= cap - 0.0001:
			ln["load_kg"] = cap
	var pending_kg: float = 0.0
	if remaining > 0.0001 and count > 0:
		# every unlocked truck is full -> the remainder rides that lane's belt queue 1:1 (no loss)
		var pl: Dictionary = lanes[order[0]]
		pl["pending"] = float(pl["pending"]) + remaining
		pending_kg = remaining
		alloc.append({"lane": -1, "kg": remaining})
		remaining = 0.0
	var res: Dictionary = {"amount": amount, "alloc": alloc, "loaded": amount - pending_kg, "pending": pending_kg}
	autoload_credits_kg += amount - pending_kg
	autoload_pending_kg += pending_kg
	last_autoload = res
	_mark_meta_dirty()
	return res


func _bomb_blast(wx: float, wz: float) -> void:
	# Bomb pickup: NO money, NO truck load, NO bonus. 1,000 t of woodchips evaporate from the pile
	# and a wide, clearly visible crater is carved around the blast point (repeated carve passes +
	# slow slump trigger + big burst / boom / screen shake).
	_suppress_coin_reward = true
	for pass_i in range(BOMB_CRATER_PASSES):
		var rad_p: float = BOMB_CRATER_R - float(pass_i) * (BOMB_CRATER_R * 0.135)
		var dep_p: float = 1.30 - float(pass_i) * 0.12
		_deform_at(wx, wz, maxf(1.2, rad_p), dep_p)
	_suppress_coin_reward = false
	_queue_slow_slump(wx, wz, BOMB_CRATER_R + 0.5)
	_add_grains_removed(BOMB_EVAP_KG, true, false)
	bomb_evap_kg_total += BOMB_EVAP_KG
	var hy: float = _get_height_at(wx, wz)
	_spawn_burst(wx, hy + 0.3, wz, 26, true)
	_spawn_burst(wx, hy + 0.8, wz, 14, true)
	_play_sfx("boom", -1.0)
	shake_amt = minf(0.34, shake_amt + 0.30)
	_spawn_grain_pop(BOMB_EVAP_KG, "💣", Color(0.99, 0.55, 0.22))
	_show_toast(_t("💣 폭발! 우드칩 1,000톤 증발 (보상 없음)", "💣 BOOM! 1,000 t evaporated (no reward)"), "rare")


func _trigger_crate(c: Dictionary, wx: float, wz: float) -> void:
	if is_instance_valid(c["node"]):
		c["node"].queue_free()
	var slot: int = int(c["slot"])
	if not collected_pickups.has(slot):
		collected_pickups.append(slot)
		_mark_meta_dirty()
	var kind: String = str(c["kind"])
	if kind == "bomb":
		_bomb_blast(wx, wz)
	elif kind == "boost":
		var dur_b: float = _buff_dur()
		if buff_boost > 0.0:
			buff_boost = minf(BOOST_STACK_MAX, buff_boost + dur_b)
		else:
			buff_boost = dur_b
		_play_sfx("coin_big", -4.0)
		_show_toast(_t("⚡ 부스터! %d초간 전체 작업속도 ×3배!" % int(roundf(buff_boost)), "⚡ BOOSTER! All work speed ×3 for %ds!" % int(roundf(buff_boost))), "rare")
	else:
		var amt: float = HAUL_SMALL_KG
		var tier_ko: String = _t("소형 자동운반기", "Small Auto-Loader")
		var tier_en: String = "Small Auto-Loader"
		if kind == "haul_m":
			amt = HAUL_MID_KG
			tier_ko = "중형 자동운반기"
			tier_en = "Mid Auto-Loader"
		elif kind == "haul_b":
			amt = HAUL_BIG_KG
			tier_ko = "대형 자동운반기"
			tier_en = "Large Auto-Loader"
		_add_grains_removed(amt, true, false)
		var res: Dictionary = _auto_load_trucks(amt)
		_play_sfx("coin_big", -4.0)
		var segs: Array = []
		for al in (res["alloc"] as Array):
			var ad: Dictionary = al
			var al_kg: float = float(ad["kg"])
			if int(ad["lane"]) >= 0:
				var li_a: int = int(ad["lane"])
				segs.append(_t("%d호기 +%s (%.2f/%.2ft)" % [li_a + 1, _fmt_mass(al_kg), float(lanes[li_a]["load_kg"]) / 1000.0, _lane_cap_kg(li_a) / 1000.0], "Lane %d +%s (%.2f/%.2ft)" % [li_a + 1, _fmt_mass(al_kg), float(lanes[li_a]["load_kg"]) / 1000.0, _lane_cap_kg(li_a) / 1000.0]))
			else:
				segs.append(_t("트럭 만차 → 벨트 대기 %s" % _fmt_mass(al_kg), "Trucks full → belt queue %s" % _fmt_mass(al_kg)))
		var head: String = ("🤖 " + (tier_ko if not lang_en else tier_en) + " " + _fmt_mass(amt)) if not lang_en else ("🤖 " + tier_en + " " + _fmt_mass(amt))
		_show_toast(head + " → " + " · ".join(PackedStringArray(segs)), "rare")
		_dbg("autoload %s %skg -> %s" % [kind, str(amt), str(segs)])
	_refresh_hud()


func _check_crates_hit(wx: float, wz: float, rad: float) -> void:
	for i in range(crates.size() - 1, -1, -1):
		var c: Dictionary = crates[i]
		if not c["exposed"]:
			if _get_height_at(float(c["x"]), float(c["z"])) <= float(c["y"]) + 0.65:
				c["exposed"] = true
				c["node"].visible = true
			else:
				continue
		if Vector2(float(c["x"]) - wx, float(c["z"]) - wz).length() < rad + 1.05:
			_trigger_crate(c, wx, wz)
			crates.remove_at(i)


func _spawn_animal_projectile(angle_offset: float) -> void:
	var a: Variant = _cur_animal()
	if a == null:
		return
	var red_lv: int = int(upg.get("animal_red", 0))
	var red_chance: float = 0.02 + float(red_lv) * 0.02
	var is_red: bool = red_lv > 0 and randf() < red_chance
	var sc: float = float(a["sc"]) * (1.9 if is_red else 1.0)
	var g := Node3D.new()
	g.name = "AnimalProjectile"
	add_child(g)
	var body_mat := _std(Color(0.94, 0.27, 0.27) if is_red else a["col"], 0.35, 0.42)
	if is_red:
		body_mat.emission_enabled = true
		body_mat.emission = Color(0.5, 0.11, 0.11)
		body_mat.emission_energy_multiplier = 0.9
	var dark := _std(Color(0.12, 0.16, 0.23), 0.5, 0.65)
	_add_box(g, Vector3(0.86 * sc, 0.42 * sc, 1.05 * sc), Vector3.ZERO, body_mat)
	_add_box(g, Vector3(0.62 * sc, 0.3 * sc, 0.52 * sc), Vector3(0.0, 0.32 * sc, 0.08 * sc), dark)
	_add_box(g, Vector3(0.98 * sc, 0.26 * sc, 0.16 * sc), Vector3(0.0, -0.06 * sc, -0.58 * sc), dark)
	_add_box(g, Vector3(0.18 * sc, 0.22 * sc, 1.02 * sc), Vector3(-0.42 * sc, -0.22 * sc, 0.0), dark)
	_add_box(g, Vector3(0.18 * sc, 0.22 * sc, 1.02 * sc), Vector3(0.42 * sc, -0.22 * sc, 0.0), dark)
	var bcol := Color(1.0, 0.3, 0.3) if is_red else Color(1.0, 0.75, 0.14)
	_add_cyl(g, 0.07 * sc, 0.08 * sc, 0.12 * sc, 8, Vector3(0.0, 0.52 * sc, 0.08 * sc), _emissive(bcol, bcol, 2.0))
	var pyaw: float = yaw + angle_offset
	g.position = Vector3(player_pos.x - sin(pyaw) * 1.4, maxf(0.4, player_pos.y - 0.5), player_pos.z - cos(pyaw) * 1.4)
	g.rotation.y = pyaw
	projectiles.append({"node": g, "yaw": pyaw, "life": 3.4, "nib": 0.0, "is_red": is_red, "animal": a})


# ---------------------------------------------------------------------------
#  PURCHASES (skill tree)
# ---------------------------------------------------------------------------
func _buy_weapon(idx: int) -> void:
	if idx != weapon_idx + 1 or idx < 0 or idx >= WEAPONS.size():
		return
	var w: Dictionary = WEAPONS[idx]
	var cost: int = int(w["cost"])
	if money < cost:
		return
	money -= cost
	weapon_idx = idx
	_sync_machines()
	_vm_rebuild_tool()
	_play_sfx("coin_big", -4.0)
	if idx >= 3:
		_show_toast(str(w["emo"]) + " " + _t(str(w["name"]) + " 자동 가동 시작! 현장에서 알아서 굴착·상차합니다!", str(w["en"]) + " autonomous machine online! It digs and loads the belt by itself."), "rare")
	else:
		_show_toast(str(w["emo"]) + " " + _t(str(w["name"]), str(w["en"])) + _t(" 장착!", " equipped!"))
	_mark_meta_dirty()
	_refresh_hud()
	_rebuild_skill_tree()


func _buy_container(idx: int) -> void:
	if idx != container_idx + 1 or idx < 0 or idx >= CONTAINERS.size():
		return
	var c: Dictionary = CONTAINERS[idx]
	var cost: int = int(c["cost"])
	if money < cost:
		return
	money -= cost
	container_idx = idx
	if carried > _carry_cap():
		carried = _carry_cap()
	_vm_rebuild_container()
	_play_sfx("coin_big", -4.0)
	_show_toast(str(c["emo"]) + " " + _t(str(c["name"]) + " 업그레이드! (" + _fmt_mass(float(c["cap"])) + ")", str(c["en"]) + " upgraded! (" + _fmt_mass(float(c["cap"])) + ")"))
	_mark_meta_dirty()
	_refresh_hud()
	_rebuild_skill_tree()


func _extra_carrier_cost() -> int:
	# Price of ONE extra carrier = the equipped carrier tier's own price (500kg $120, 1.5t $450,
	# 3.0t $1,200, 6.0t $2,600). Buying a higher tier makes extra carriers proportionally pricier.
	if container_idx < 2 or container_idx >= CONTAINERS.size():
		return EXTRA_CARRIER_COST
	return int(CONTAINERS[container_idx]["cost"])


func _extra_carrier_sell() -> int:
	# Selling an extra carrier refunds exactly 50% of the current tier's extra-carrier price.
	return int(_extra_carrier_cost() / 2)


func _buy_extra_carrier() -> void:
	# Extra autonomous carrier: price follows the equipped carrier tier, total carriers capped at 9.
	if container_idx < 2:
		return
	if _carrier_count() >= MAX_CARRIERS:
		return
	var cost_now: int = _extra_carrier_cost()
	if money < cost_now:
		return
	money -= cost_now
	extra_carriers += 1
	_play_sfx("coin_big", -4.0)
	var tot: int = _carrier_count()
	_show_toast(_t("🚜 캐리어 추가 구매 완료! (-$%d · 보유 %d/%d대)" % [cost_now, tot, MAX_CARRIERS], "🚜 Extra carrier purchased! (-$%d · %d/%d carriers)" % [cost_now, tot, MAX_CARRIERS]), "rare")
	_mark_meta_dirty()
	_refresh_hud()
	_rebuild_skill_tree()


func _sell_extra_carrier() -> void:
	# Sell the most recently added extra carrier for 50% = $60 back. Conveyor-unlocked base carriers
	# (1 per unlocked lane) can never be sold. Mass safety: any load on the sold carrier is moved
	# 1:1 into the cyclone tank (clamped to CYCLONE_BUF_MAX), then the player's carry, then straight
	# onto its lane's belt -> no kg is ever lost or duplicated.
	if extra_carriers <= 0:
		return
	var base: int = _unlocked_lanes()
	if _carrier_count() <= base:
		return
	var idx: int = _carrier_count() - 1
	if idx < 0 or idx >= shuttles.size():
		return
	var sh: Dictionary = shuttles[idx]
	var load_amt: float = maxf(0.0, float(sh["load"]))
	if load_amt > 0.0001:
		var to_tank: float = minf(maxf(0.0, CYCLONE_BUF_MAX - cyclone_buf), load_amt)
		cyclone_buf = minf(CYCLONE_BUF_MAX, cyclone_buf + to_tank)
		load_amt -= to_tank
		var to_carry: float = minf(maxf(0.0, _carry_cap() - carried), load_amt)
		carried = minf(_carry_cap(), carried + to_carry)
		load_amt -= to_carry
		if load_amt > 0.0001:
			_feed_belt(clampi(int(sh.get("lane", _carrier_lane(idx))), 0, maxi(0, lanes.size() - 1)), load_amt)
			load_amt = 0.0
	sh["load"] = 0.0
	sh["state"] = "parked"
	sh["dump_t"] = 0.0
	sh["feeding"] = false
	sh["spawned"] = false
	sh["home_ready"] = false
	sh["tilt_ready"] = false
	sh["vac_claim"] = 0
	sh["vac_in_band"] = false
	sh["vac_go"] = false
	sh["vac_dest"] = Vector3.ZERO
	sh["ticket"] = -1
	sh["launch_seq"] = 0
	sh["active"] = false
	var sn: Node3D = sh["node"]
	if sn != null:
		sn.visible = false
	extra_carriers = maxi(0, mini(extra_carriers - 1, maxi(0, MAX_CARRIERS - base)))
	var refund_now: int = _extra_carrier_sell()
	money += refund_now
	if _vac_turn >= maxi(1, _carrier_count()):
		_vac_turn = 0
	_vac_cor_dir = 0
	_vac_cor_turn = -1
	_vac_wd_si = -1
	_play_sfx("coin_big", -4.0)
	_show_toast(_t("🚜 캐리어 판매 완료! +$%d 환급 (보유 %d/%d대)" % [refund_now, _carrier_count(), MAX_CARRIERS], "🚜 Carrier sold! +$%d refund (%d/%d carriers)" % [refund_now, _carrier_count(), MAX_CARRIERS]), "rare")
	_mark_meta_dirty()
	_refresh_hud()
	_rebuild_skill_tree()


func _buy_pipe(idx: int) -> void:
	# Direct cyclone -> belt transfer pipe for conveyor lane `idx` ($3,000). Needs that conveyor unlocked.
	if idx < 0 or idx >= 3:
		return
	if idx >= _unlocked_lanes():
		return
	if bool(pipe_unlocked[idx]):
		return
	if money < PIPE_COST:
		return
	money -= PIPE_COST
	pipe_unlocked[idx] = true
	_sync_pipe_visuals()
	_play_sfx("horn", -3.0)
	_show_toast(_t("🔗 %d호기 직결 배관 연결 완료! 싸이클론 → %d호기 벨트 자동 이송 (%dkg/s)" % [idx + 1, idx + 1, int(PIPE_FLOW_KG_S)], "🔗 Pipe #%d linked! Cyclone → Conveyor #%d auto transfer (%dkg/s)" % [idx + 1, idx + 1, int(PIPE_FLOW_KG_S)]), "rare")
	_mark_meta_dirty()
	_refresh_hud()
	_rebuild_skill_tree()


func _buy_auto_ship() -> void:
	# Auto-ship ($1,000 one-time): every full truck dispatches automatically.
	if auto_ship:
		return
	if money < AUTO_SHIP_COST:
		return
	money -= AUTO_SHIP_COST
	auto_ship = true
	_play_sfx("horn", -3.0)
	_show_toast(_t("🚛 자동 출하 가동 시작! 만차 트럭이 자동으로 출하됩니다.", "🚛 Auto-Ship online! Full trucks dispatch automatically."), "rare")
	_mark_meta_dirty()
	_refresh_hud()
	_rebuild_skill_tree()


func _buy_conveyor(idx: int) -> void:
	if idx != _unlocked_lanes() or idx < 1 or idx >= CONVEYOR_LANES.size():
		return
	var cl: Dictionary = CONVEYOR_LANES[idx]
	var cost: int = int(cl["cost"])
	if money < cost:
		return
	money -= cost
	conveyor_lanes = idx + 1
	# total carriers stay capped at 9: if base + extras now exceeds 9, the new lane carrier replaces
	# one extra purchase slot so the fleet count never exceeds MAX_CARRIERS
	extra_carriers = mini(extra_carriers, maxi(0, MAX_CARRIERS - _unlocked_lanes()))
	_sync_truck_scale()
	_sync_dump_pile()
	_sync_machines()
	_play_sfx("horn", -3.0)
	_show_toast(str(cl["emo"]) + " " + _t(str(cl["name"]) + " 증설 완료! 동시 상차 가동!", str(cl["en"]) + " OPEN! Simultaneous loading!"), "rare")
	_mark_meta_dirty()
	_refresh_hud()
	_rebuild_skill_tree()


func _buy_truck(idx: int) -> void:
	if idx != truck_idx + 1 or idx < 0 or idx >= TRUCKS.size():
		return
	var t: Dictionary = TRUCKS[idx]
	var cost: int = int(t["cost"])
	if money < cost:
		return
	money -= cost
	truck_idx = idx
	_rebuild_truck_queue()
	_play_sfx("horn", -3.0)
	_show_toast(str(t["emo"]) + " " + _t(str(t["name"]) + " 업그레이드! (" + str(t["sub"]) + ")", str(t["en"]) + " unlocked! (" + str(t["sub_en"]) + ")"), "rare")
	_mark_meta_dirty()
	_refresh_hud()
	_rebuild_skill_tree()


func _buy_animal(idx: int) -> void:
	if idx != animal_idx + 1 or idx < 0 or idx >= ANIMALS.size():
		return
	var a: Dictionary = ANIMALS[idx]
	var cost: int = int(a["cost"])
	if money < cost:
		return
	money -= cost
	animal_idx = idx
	_play_sfx("coin_big", -4.0)
	_show_toast(str(a["emo"]) + " " + _t(str(a["name"]) + " 해금! 우측 버튼으로 발사!", str(a["en"]) + " unlocked! Fire with the button!"))
	_mark_meta_dirty()
	_refresh_hud()
	_rebuild_skill_tree()


func _buy_upg(uid: String) -> void:
	var found: Dictionary = {}
	for u in all_upgs:
		if str(u["id"]) == uid:
			found = u
			break
	if found.is_empty():
		return
	var lv: int = int(upg.get(uid, 0))
	if lv >= int(found["max"]):
		return
	var cost: int = _upg_cost(found)
	if money < cost:
		return
	money -= cost
	upg[uid] = lv + 1
	_play_sfx("coin_big", -4.0)
	_show_toast(str(found["emo"]) + " " + _t(str(found["name"]), str(found["en"])) + _t(" 완료!", " upgraded!"))
	if uid == "charge":
		charge_cd = 0.0
	_mark_meta_dirty()
	_refresh_hud()
	_rebuild_skill_tree()


# ---------------------------------------------------------------------------
#  SKILL BUTTONS / ROUND MANAGEMENT
# ---------------------------------------------------------------------------
func _on_auto_pressed() -> void:
	if _modal_any_open:
		return
	if int(upg.get("autoToggle", 0)) <= 0:
		return
	auto_on = not auto_on
	_mark_meta_dirty()
	_refresh_hud()
	_show_toast(_t("🔁 자동 파기 ON!", "🔁 Auto Dig ON!") if auto_on else _t("⏸️ 자동 파기 OFF", "⏸️ Auto Dig OFF"))


func _on_cannon_pressed() -> void:
	if _modal_any_open:
		return
	if _cur_animal() == null or cannon_cd > 0.0:
		return
	var count: int = 1 + int(upg.get("animal_multi", 0))
	for i in range(count):
		var off: float = 0.0
		if count > 1:
			off = ((float(i) / float(count - 1)) - 0.5) * 0.42
		_spawn_animal_projectile(off)
	cannon_cd = maxf(2.5, 9.5 * pow(0.85, float(upg.get("animal_cd", 0))))
	var an: Dictionary = _cur_animal()
	_show_toast(str(an["emo"]) + " " + _t(str(an["name"]) + " %d기 투입!" % count, str(an["en"]) + " x%d deployed!" % count), "")
	_refresh_hud()


func _on_charge_pressed() -> void:
	if _modal_any_open:
		return
	if int(upg.get("charge", 0)) <= 0 or charge_cd > 0.0:
		return
	charge_timer = 0.48
	var base_cd: float = maxf(2.2, 8.0 * pow(0.82, float(upg.get("charge_cd", 0))))
	charge_cd = base_cd
	_show_toast(_t("⚡ 돌진!! 최대 50만 kg 관통!", "⚡ DASH!! Up to 500t punch-through!"), "rare")
	_refresh_hud()


func _select_tier(tidx: int) -> void:
	if tidx == tier_idx:
		return
	tier_idx = tidx
	_start_round_keeping_dex()
	_close_modals()


func _on_win_restart() -> void:
	if tier_idx + 1 < CLIP_TIERS.size():
		tier_idx += 1
	_start_round_keeping_dex()
	_close_modals()


func _confirm_full_reset() -> void:
	tier_idx = 0
	collected_clips.clear()
	_start_round_keeping_dex()
	_close_modals()
	_show_toast(_t("전체 초기화 완료! 나무 클립부터 다시 시작해요.", "Full reset done! Starting again from the Wood Clip."))


func _start_round_keeping_dex() -> void:
	money = 0
	total_coins = 0
	dig_count = 0
	grains_removed = 0.0
	weapon_idx = -1
	container_idx = 0
	truck_idx = 0
	animal_idx = -1
	auto_on = false
	won = false
	start_ms = Time.get_unix_time_from_system() * 1000.0
	carried = 0.0
	cyclone_buf = 0.0
	extra_carriers = 0
	pipe_unlocked = [false, false, false]
	auto_ship = false
	_pipe_turn = 0
	_sync_pipe_visuals()
	_vac_turn = 0
	_vac_ticket_n = 0
	_launch_seq_n = 0
	_vac_transfer_amt = 0.0
	_vac_load_wait = 0.0
	# full reset: parked carriers drop any leftover load / haul state (no phantom kg after reset)
	for sh in shuttles:
		sh["load"] = 0.0
		sh["state"] = "parked"
		sh["dump_t"] = 0.0
		sh["feeding"] = false
		sh["spawned"] = false
		sh["home_ready"] = false
		sh["tilt_ready"] = false
		sh["vac_claim"] = 0
		sh["vac_in_band"] = false
		sh["vac_go"] = false
		sh["ticket"] = -1
		sh["launch_seq"] = 0
		if sh["node"] != null:
			(sh["node"] as Node3D).visible = false
	for ln in lanes:
		ln["pending"] = 0.0
		ln["packets"].clear()
		ln["kick"] = 0.0
		ln["belt_active"] = false
		ln["belt_speed"] = 0.0
	collected_pickups = []
	haul_bot_remaining = 0.0
	haul_bot_node.visible = false
	found_coins = []
	buff_boost = 0.0
	buff_gold = 0.0
	last_autoload = {}
	for u in all_upgs:
		upg[u["id"]] = 0
	for p in projectiles:
		if is_instance_valid(p["node"]):
			p["node"].queue_free()
	projectiles.clear()
	for c in crates:
		if is_instance_valid(c["node"]):
			c["node"].queue_free()
	crates.clear()
	for pc in popped_coins:
		if is_instance_valid(pc["node"]):
			pc["node"].queue_free()
	popped_coins.clear()
	_init_mountain_heights()
	cur_vol = 1.0
	_sync_terrain_region(0, M_SEG_X, 0, M_SEG_Z)
	pit_arrived = 0.0
	trucks_shipped = 0
	for d in departing_trucks:
		if is_instance_valid(d["group"]):
			d["group"].queue_free()
	departing_trucks.clear()
	var rg: float = _truck_slot_gap()
	for ln in lanes:
		ln["load_kg"] = 0.0
		ln["visual_load_kg"] = 0.0
		ln["pour_stream_timer"] = 0.0
		ln["full_notified"] = false
		ln["level_sweep"] = -1.0
		ln["level_done"] = false
		ln["flatness"] = 0.0
		for i in range(ln["queue"].size()):
			var tr: Dictionary = ln["queue"][i]
			var tx: float = _queue_slot_x(int(ln["idx"]), i, rg)
			tr["group"].position = Vector3(tx, 0.0, _lane_road_z(int(ln["idx"])))
			tr["group"].rotation.y = PI * 0.5
			tr["speed"] = 0.0
			_apply_truck_load_visual(tr, 0.0, 0.0)
		ln["respawn"] = false
		for cc in ln["chute_chips"]:
			cc["mesh"].visible = false
	poured_total = 0.0
	charge_timer = 0.0
	charge_cd = 0.0
	cannon_cd = 0.0
	_sync_truck_scale()
	_sync_dump_pile()
	_sync_clip_material()
	_place_nail(0)
	_scatter_buried_coins(nail_seed_val)
	_spawn_round_pickups(nail_seed_val)
	_sync_machines()
	_vm_rebuild_tool()
	_vm_rebuild_container()
	player_pos = SPAWN_POS
	yaw = SPAWN_YAW
	pitch = SPAWN_PITCH
	_terrain_dirty = true
	_terrain_b64 = ""
	_refresh_static_lang()
	_refresh_hud()
	_save_all_now()
	_show_toast(str(_cur_tier()["emo"]) + " " + _t(str(_cur_tier()["name"]) + " 도전 시작! (도감 보너스 유지)", str(_cur_tier()["en"]) + " challenge start! (Dex bonus kept)"), "rare")


# ---------------------------------------------------------------------------
#  ONE-TIME MOBILE (WEB) SAVE TRANSFER — mobile_save.json placed next to the .exe
# ---------------------------------------------------------------------------
func _json_int_list(v: Variant) -> Array:
	var out: Array = []
	if v is Array:
		for it in (v as Array):
			if typeof(it) == TYPE_INT or typeof(it) == TYPE_FLOAT or typeof(it) == TYPE_STRING:
				out.append(int(float(it)))
	return out


func _convert_mobile_save(src: Dictionary) -> Dictionary:
	# Maps the web localStorage keys exported by index.html (bnail3d_v10_* prefix stripped, upgrades as
	# "u_<id>") onto the exact key names of Godot's user://save.json written by _collect_save_dict().
	# A dictionary that already uses Godot key names (upg{} / pendingBeltGrains) is accepted as well.
	var d: Dictionary = {}
	d["money"] = int(float(src.get("money", 0)))
	d["totalCoins"] = int(float(src.get("totalCoins", 0)))
	d["digCount"] = int(float(src.get("digCount", 0)))
	d["grainsRemoved"] = roundi(float(src.get("grainsRemoved", 0.0)))
	d["weaponIdx"] = clampi(int(float(src.get("weaponIdx", -1))), -1, WEAPONS.size() - 1)
	var mci_local: int = clampi(int(float(src.get("containerIdx", 0))), 0, 4)
	if mci_local >= 3:
		mci_local += 1  # web/mobile save: 3 was the 3.0t e-dump cart -> now container tier 4
	d["containerIdx"] = clampi(mci_local, 0, CONTAINERS.size() - 1)
	d["truckIdx"] = clampi(int(float(src.get("truckIdx", 0))), 0, TRUCKS.size() - 1)
	d["conveyorLanes"] = clampi(int(float(src.get("conveyorLanes", 1))), 1, 3)
	d["extraCarriers"] = 0
	d["pipeUnlocked"] = [false, false, false]
	d["autoShip"] = false
	d["animalIdx"] = clampi(int(float(src.get("animalIdx", -1))), -1, ANIMALS.size() - 1)
	d["autoOn"] = bool(src.get("autoOn", false))
	d["sound"] = bool(src.get("sound", true))
	d["won"] = bool(src.get("won", false))
	d["startMs"] = float(src.get("startMs", Time.get_unix_time_from_system() * 1000.0))
	var ns_v: Variant = src.get("nailSeed", 0)
	d["nailSeed"] = 0 if ns_v == null else int(float(ns_v))
	d["foundCoins"] = _json_int_list(src.get("foundCoins", []))
	d["tierIdx"] = clampi(int(float(src.get("tierIdx", 0))), 0, CLIP_TIERS.size() - 1)
	d["collectedClips"] = _json_int_list(src.get("collectedClips", []))
	d["lang"] = "en" if str(src.get("lang", "ko")) == "en" else "ko"
	d["carriedSand"] = roundi(float(src.get("carriedSand", 0.0)))
	d["pouredTotal"] = roundi(float(src.get("pouredTotal", 0.0)))
	d["pitArrivedGrains"] = roundi(float(src.get("pitArrivedGrains", 0.0)))
	d["pendingBeltGrains"] = roundi(float(src.get("pendingBeltGrains", 0.0)))
	var lane_loads: Array = []
	var ll_v: Variant = src.get("laneLoads", [])
	if ll_v is Array:
		for it in (ll_v as Array):
			lane_loads.append(roundi(float(it)))
	var tlk_v: Variant = src.get("truckLoadKg", null)
	if tlk_v == null and lane_loads.size() > 0:
		tlk_v = lane_loads[0]
	d["truckLoadKg"] = roundi(float(tlk_v)) if tlk_v != null else 0
	d["laneLoads"] = lane_loads
	var pp: Dictionary = {}
	var pp_v: Variant = src.get("playerPos", null)
	if pp_v is Dictionary:
		pp = pp_v as Dictionary
	d["playerPos"] = {
		"x": clampf(float(pp.get("x", SPAWN_POS.x)), PLAYER_MIN_X, PLAYER_MAX_X),
		"z": clampf(float(pp.get("z", SPAWN_POS.z)), PLAYER_MIN_Z, PLAYER_MAX_Z),
		"yaw": snappedf(float(pp.get("yaw", SPAWN_YAW)), 0.001),
		"pitch": clampf(float(pp.get("pitch", SPAWN_PITCH)), -1.3, 1.3),
	}
	d["trucksShipped"] = int(float(src.get("trucksShipped", 0)))
	d["collectedPickups"] = _json_int_list(src.get("collectedPickups", []))
	var upg_out: Dictionary = {}
	var upg_v: Variant = src.get("upg", null)
	for u in all_upgs:
		var uid: String = str(u["id"])
		var lv: int = 0
		if src.has("u_" + uid):
			lv = int(float(src.get("u_" + uid, 0)))
		elif upg_v is Dictionary:
			lv = int(float((upg_v as Dictionary).get(uid, 0)))
		upg_out[uid] = clampi(lv, 0, int(u["max"]))
	d["upg"] = upg_out
	d["mtn_ver"] = "fullpile44"
	d["terrainVer"] = TERRAIN_VER
	var terr_v: Variant = src.get("terrain", null)
	if terr_v is String and str(terr_v) != "":
		var bytes: PackedByteArray = Marshalls.base64_to_raw(str(terr_v))
		if bytes.size() == STRIDE * ROWS * 2:
			d["terrain"] = str(terr_v)
	return d


func _import_mobile_save_if_present() -> bool:
	# Checks mobile_save.json next to the .exe (primary) and in the user data dir (fallback).
	# Valid JSON saves are written to user://save.json and the file is renamed to
	# mobile_save.imported.json so the transfer runs exactly once. Absent file -> no effect.
	var candidates: Array = [
		OS.get_executable_path().get_base_dir().path_join("mobile_save.json"),
		OS.get_user_data_dir().path_join("mobile_save.json"),
	]
	var marker_path: String = "user://mobile_save_imported.txt"
	var marker: String = ""
	if FileAccess.file_exists(marker_path):
		var mf := FileAccess.open(marker_path, FileAccess.READ)
		if mf != null:
			marker = mf.get_as_text().strip_edges()
			mf.close()
	for p_v in candidates:
		var p: String = str(p_v)
		if not FileAccess.file_exists(p):
			continue
		var f := FileAccess.open(p, FileAccess.READ)
		if f == null:
			continue
		var txt: String = f.get_as_text()
		f.close()
		var sig: String = str(txt.hash())
		if marker == sig:
			continue  # this exact file was already imported (e.g. rename blocked)
		var parsed: Variant = JSON.parse_string(txt)
		if not (parsed is Dictionary):
			continue  # not valid JSON -> leave the file untouched
		var src: Dictionary = parsed
		if src.has("keys") and src["keys"] is Dictionary:
			src = src["keys"]
		if not (src.has("money") or src.has("grainsRemoved") or src.has("terrain") or src.has("laneLoads")):
			continue  # not a woodchip factory save
		var gsave: Dictionary = _convert_mobile_save(src)
		_write_save(gsave)
		# one-time: rename to mobile_save.imported.json
		var dst: String = p.get_basename() + ".imported.json"
		var rerr: int = DirAccess.rename_absolute(p, dst)
		if rerr != OK:
			pass  # read-only folder: the content-hash marker below still makes the import one-time
		var mf2 := FileAccess.open(marker_path, FileAccess.WRITE)
		if mf2 != null:
			mf2.store_string(sig)
			mf2.close()
		return true
	return false


# ---------------------------------------------------------------------------
#  SAVE / LOAD (user://save.json — JSON + Uint16 base64 terrain like the web)
# ---------------------------------------------------------------------------

func _load_save() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return {}
	var txt: String = f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(txt)
	if parsed is Dictionary:
		return parsed
	return {}


func _init_or_load_heights(save: Dictionary) -> void:
	heights.resize(STRIDE * ROWS)
	var loaded: bool = false
	# atomic 21625 layout: STRICTLY ONLY load a saved heightmap written for THIS exact terrain layout
	# (TERRAIN_VER = fullpile44_v4: full round pile centred at (-6, +52), grid 129 x 177). Any older
	# save (old 129 x 129 grid, old pile centre (-18, +32) or the cut retaining-wall pile) is
	# discarded and the fresh FULL round 44 m pile is generated instead -> an offset zombie pile can
	# never come back.
	if save.has("terrain") and str(save.get("terrainVer", "")) == TERRAIN_VER:
		var b64: String = str(save["terrain"])
		var bytes: PackedByteArray = Marshalls.base64_to_raw(b64)
		if bytes.size() == STRIDE * ROWS * 2:
			var ok_h: bool = true
			for i in range(STRIDE * ROWS):
				var hv: float = H_MIN + (float(bytes.decode_u16(i * 2)) / 65535.0) * H_SPAN
				if not is_finite(hv):
					ok_h = false
					break
				heights[i] = hv
			if ok_h:
				loaded = true
				_terrain_b64 = b64
	if not loaded:
		_init_mountain_heights()
		_terrain_b64 = ""
	# final safety net: every grid sample must be a finite number in range (a NaN height would poison
	# the terrain normals and mesh buffers on the GPU)
	var sum: float = 0.0
	for i in range(STRIDE * ROWS):
		if not is_finite(heights[i]):
			heights[i] = -0.02
		sum += maxf(0.0, heights[i])
	cur_vol = maxf(1.0, sum)


func _apply_loaded_state(save: Dictionary) -> void:
	if not save.is_empty():
		money = int(save.get("money", 0))
		total_coins = int(save.get("totalCoins", 0))
		dig_count = int(save.get("digCount", 0))
		grains_removed = float(save.get("grainsRemoved", 0.0))
		weapon_idx = clampi(int(save.get("weaponIdx", -1)), -1, WEAPONS.size() - 1)
		var sci_local: int = int(save.get("containerIdx", 0))
		if int(save.get("contVer", 1)) < 2 and sci_local >= 3:
			sci_local += 1  # save migration: old tier 3 (3.0t e-dump cart) -> tier 4 (tier 3 is now the 1.5t large tracked carrier)
		container_idx = clampi(sci_local, 0, CONTAINERS.size() - 1)
		truck_idx = clampi(int(save.get("truckIdx", 0)), 0, TRUCKS.size() - 1)
		conveyor_lanes = clampi(int(save.get("conveyorLanes", 1)), 1, 3)
		extra_carriers = clampi(int(save.get("extraCarriers", 0)), 0, MAX_CARRIERS - 1)
		extra_carriers = mini(extra_carriers, maxi(0, MAX_CARRIERS - _unlocked_lanes()))
		var pu_v: Variant = save.get("pipeUnlocked", [])
		pipe_unlocked = [false, false, false]
		if pu_v is Array:
			for pi in range(3):
				pipe_unlocked[pi] = bool((pu_v as Array)[pi]) if pi < (pu_v as Array).size() else false
		# a direct pipe can only exist on a lane whose conveyor is unlocked
		for pi in range(3):
			if pi >= _unlocked_lanes():
				pipe_unlocked[pi] = false
		auto_ship = bool(save.get("autoShip", false))
		animal_idx = clampi(int(save.get("animalIdx", -1)), -1, ANIMALS.size() - 1)
		auto_on = bool(save.get("autoOn", false))
		sound_on = bool(save.get("sound", true))
		won = bool(save.get("won", false))
		start_ms = float(save.get("startMs", start_ms))
		nail_seed_val = int(save.get("nailSeed", 0))
		found_coins = []
		var fc_v: Variant = save.get("foundCoins", [])
		if fc_v is Array:
			for v in fc_v:
				found_coins.append(int(v))
		tier_idx = clampi(int(save.get("tierIdx", 0)), 0, CLIP_TIERS.size() - 1)
		collected_clips = []
		var cc_v: Variant = save.get("collectedClips", [])
		if cc_v is Array:
			for v in cc_v:
				collected_clips.append(int(v))
		lang_en = str(save.get("lang", "ko")) == "en"
		carried = float(save.get("carriedSand", 0.0))
		cyclone_buf = clampf(float(save.get("cycloneBuf", 0.0)), 0.0, CYCLONE_BUF_MAX)
		if not is_finite(cyclone_buf):
			cyclone_buf = 0.0
		_vac_turn = maxi(0, int(save.get("vacTurn", 0)))
		poured_total = float(save.get("pouredTotal", 0.0))
		pit_arrived = float(save.get("pitArrivedGrains", 0.0))
		for ln in lanes:
			ln["pending"] = 0.0
			ln["packets"].clear()
			ln["kick"] = 0.0
			ln["last_spawn"] = -10.0
		var pend_legacy: float = float(save.get("pendingBeltGrains", 0.0))
		if lanes.size() > 0:
			lanes[0]["pending"] = pend_legacy
		var lane_pends_v: Variant = save.get("lanePendings", [])
		if lane_pends_v is Array:
			for i in range(lanes.size()):
				if i < (lane_pends_v as Array).size():
					lanes[i]["pending"] = maxf(0.0, float(lane_pends_v[i]))
		trucks_shipped = int(save.get("trucksShipped", 0))
		collected_pickups = []
		var cp_v: Variant = save.get("collectedPickups", [])
		if cp_v is Array:
			for v in cp_v:
				collected_pickups.append(int(v))
		# 45-item rework + rebuilt pile: slot indices from an older layout (18-item pool) no longer map
		# to the same buried items -> respawn all 45 pickups and re-hide coins for the new pile.
		if str(save.get("terrainVer", "")) != TERRAIN_VER:
			collected_pickups = []
			found_coins = []
		var upg_v: Variant = save.get("upg", {})
		if upg_v is Dictionary:
			for k in (upg_v as Dictionary).keys():
				if upg.has(k):
					upg[k] = int(upg_v[k])
		var pp_v: Variant = save.get("playerPos", null)
		if pp_v is Dictionary:
			# Old-save fallback: any save written for another terrain layout (terrainVer != fullpile44_v4),
			# a position outside the floor bounds, or a position that now sits on/inside the relocated
			# full round pile (pile centre -6, 52) falls back to the default spawn (-6, 2.3, 2.5),
			# yaw 0 (straight NORTH), pitch +0.08.
			var spx_raw: float = float(pp_v.get("x", SPAWN_POS.x))
			var spz_raw: float = float(pp_v.get("z", SPAWN_POS.z))
			if not is_finite(spx_raw):
				spx_raw = SPAWN_POS.x
			if not is_finite(spz_raw):
				spz_raw = SPAWN_POS.z
			var spx_c: float = clampf(spx_raw, PLAYER_MIN_X, PLAYER_MAX_X)
			var spz_c: float = clampf(spz_raw, PLAYER_MIN_Z, PLAYER_MAX_Z)
			var old_layout: bool = str(save.get("terrainVer", "")) != TERRAIN_VER
			if old_layout or absf(spx_raw - spx_c) > 0.01 or absf(spz_raw - spz_c) > 0.01 or _get_height_at(spx_c, spz_c) > 0.25:
				player_pos = SPAWN_POS
				yaw = SPAWN_YAW
				pitch = SPAWN_PITCH
			else:
				player_pos = Vector3(spx_c, 2.3, spz_c)
				yaw = float(pp_v.get("yaw", SPAWN_YAW))
				if not is_finite(yaw):
					yaw = SPAWN_YAW
				pitch = clampf(float(pp_v.get("pitch", SPAWN_PITCH)), -1.3, 1.3)
				if not is_finite(pitch):
					pitch = SPAWN_PITCH
		var saved_loads: Variant = save.get("laneLoads", [])
		for i in range(lanes.size()):
			var lv: float = 0.0
			if saved_loads is Array and i < (saved_loads as Array).size():
				var sv: Variant = saved_loads[i]
				if typeof(sv) == TYPE_INT or typeof(sv) == TYPE_FLOAT:
					lv = maxf(0.0, float(sv))
			elif i == 0:
				lv = maxf(0.0, float(save.get("truckLoadKg", 0.0)))
			lanes[i]["load_kg"] = lv
			lanes[i]["visual_load_kg"] = lv
	if carried > _carry_cap():
		carried = _carry_cap()
	if _vac_turn >= maxi(1, _carrier_count()):
		_vac_turn = 0
	_vac_load_wait = 0.0
	_vac_ticket_n = 0
	_launch_seq_n = 0
	_pipe_turn = 0
	_sync_pipe_visuals()
	for sh_l in shuttles:
		sh_l["vac_claim"] = 0
		sh_l["vac_in_band"] = false
		sh_l["vac_go"] = false
		sh_l["ticket"] = -1
		sh_l["launch_seq"] = 0
	# rebuild parked trucks with the loaded tier's cab/axle/paint configuration
	_rebuild_truck_queue()
	_sync_clip_material()
	_place_nail(nail_seed_val)
	_scatter_buried_coins(nail_seed_val)
	_spawn_round_pickups(nail_seed_val)
	_sync_machines()
	_vm_rebuild_tool()
	_vm_rebuild_container()
	_refresh_static_lang()
	_refresh_hud()


func _mark_meta_dirty() -> void:
	_meta_save_timer = 0.8


func _schedule_terrain_save() -> void:
	_terrain_dirty = true
	if _terrain_save_timer <= 0.0:
		_terrain_save_timer = 1.2


func _collect_save_dict(with_terrain: bool) -> Dictionary:
	if with_terrain:
		var bytes := PackedByteArray()
		bytes.resize(STRIDE * ROWS * 2)
		for i in range(STRIDE * ROWS):
			var norm: float = clampf((heights[i] - H_MIN) / H_SPAN, 0.0, 1.0)
			bytes.encode_u16(i * 2, int(round(norm * 65535.0)))
		_terrain_b64 = Marshalls.raw_to_base64(bytes)
		_terrain_dirty = false
	var lane_loads: Array = []
	var lane_pends: Array = []
	var pend_sum: float = 0.0
	for ln in lanes:
		lane_loads.append(roundi(float(ln["load_kg"])))
		lane_pends.append(roundi(float(ln["pending"])))
		pend_sum += float(ln["pending"])
	var d: Dictionary = {
		"money": money,
		"totalCoins": total_coins,
		"digCount": dig_count,
		"grainsRemoved": roundi(grains_removed),
		"weaponIdx": weapon_idx,
		"containerIdx": container_idx,
		"contVer": 2,
		"truckIdx": truck_idx,
		"conveyorLanes": conveyor_lanes,
		"extraCarriers": extra_carriers,
		"pipeUnlocked": [bool(pipe_unlocked[0]), bool(pipe_unlocked[1]), bool(pipe_unlocked[2])],
		"autoShip": auto_ship,
		"animalIdx": animal_idx,
		"autoOn": auto_on,
		"sound": sound_on,
		"won": won,
		"startMs": start_ms,
		"nailSeed": nail_seed_val,
		"foundCoins": found_coins,
		"tierIdx": tier_idx,
		"collectedClips": collected_clips,
		"lang": "en" if lang_en else "ko",
		"carriedSand": roundi(carried),
		"cycloneBuf": roundi(cyclone_buf),
		"vacTurn": _vac_turn,
		"pouredTotal": roundi(poured_total),
		"pitArrivedGrains": roundi(pit_arrived),
		"pendingBeltGrains": roundi(pend_sum),
		"lanePendings": lane_pends,
		"truckLoadKg": roundi(float(lanes[0]["load_kg"])) if not lanes.is_empty() else 0,
		"laneLoads": lane_loads,
		"playerPos": {"x": snappedf(player_pos.x, 0.01), "z": snappedf(player_pos.z, 0.01), "yaw": snappedf(yaw, 0.001), "pitch": snappedf(pitch, 0.001)},
		"trucksShipped": trucks_shipped,
		"collectedPickups": collected_pickups,
		"upg": upg.duplicate(),
		"mtn_ver": "fullpile44",
		"terrainVer": TERRAIN_VER,
	}
	if _terrain_b64 != "":
		d["terrain"] = _terrain_b64
	return d


func _write_save(d: Dictionary) -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(d))
	f.close()


func _save_meta_now() -> void:
	_meta_save_timer = 0.0
	if heights.is_empty():
		return
	_write_save(_collect_save_dict(false))


func _save_terrain_now() -> void:
	_terrain_save_timer = 0.0
	if heights.is_empty():
		return
	if not _terrain_dirty:
		return
	_write_save(_collect_save_dict(true))


func _save_all_now() -> void:
	if heights.is_empty():
		return
	_meta_save_timer = 0.0
	_terrain_save_timer = 0.0
	_write_save(_collect_save_dict(true))

# ---------------------------------------------------------------------------
#  INPUT
# ---------------------------------------------------------------------------

func _on_viewport_resized() -> void:
	if vm_viewport == null:
		return
	var sz: Vector2 = get_viewport().get_visible_rect().size
	if not (is_finite(sz.x) and is_finite(sz.y)):
		return
	# clamp the full-window viewmodel SubViewport to a sane range (never 0, never a runaway size) and
	# only touch it when the size really changed (avoids redundant render-target reallocations)
	var w: int = clampi(int(round(sz.x)), 64, 4096)
	var h: int = clampi(int(round(sz.y)), 64, 4096)
	if vm_viewport.size != Vector2i(w, h):
		vm_viewport.size = Vector2i(w, h)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not _modal_any_open:
			var mm: InputEventMouseMotion = event as InputEventMouseMotion
			yaw -= mm.relative.x * 0.0024
			pitch = clampf(pitch - mm.relative.y * 0.0022, -1.3, 1.3)
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				if _modal_any_open:
					return
				if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
					var hovered: Control = get_viewport().gui_get_hovered_control()
					if hovered != null:
						return
					Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
					return
				hold_dig = true
				if last_hit_valid:
					_perform_dig(last_hit.x, last_hit.z, last_hit.y, 1.0, true)
			else:
				hold_dig = false
	elif event is InputEventKey:
		var k: InputEventKey = event as InputEventKey
		if not k.pressed or k.echo:
			return
		match k.keycode:
			KEY_ESCAPE:
				if _modal_any_open:
					_close_modals()
				else:
					if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
						Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
						hold_dig = false
					else:
						Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			KEY_TAB, KEY_E, KEY_B:
				if _modal_any_open:
					_close_modals()
				else:
					_open_skill_tree()
			KEY_F:
				_pick_up_nail()
			KEY_G:
				_dispatch_truck()
			KEY_R:
				_pour_carried()
			KEY_L:
				_on_toggle_lang()
			KEY_1:
				_on_cannon_pressed()
			KEY_2:
				_on_charge_pressed()
			KEY_3:
				_on_auto_pressed()


# ---------------------------------------------------------------------------
#  MAIN LOOP (faithful port of the web animate() loop)
# ---------------------------------------------------------------------------
func _process(delta: float) -> void:
	var dt: float = minf(0.05, delta)
	model_t += dt
	if _dbg_file != null:
		_dbg_frame += 1
		if _dbg_frame <= 3 or _dbg_frame == 10 or _dbg_frame == 30 or _dbg_frame == 60 or (_dbg_frame % 600) == 0:
			_dbg("frame=" + str(_dbg_frame) + " dt=" + str(snappedf(delta, 0.0001)) + " fps=" + str(Engine.get_frames_per_second()) + " pos=" + str(player_pos) + " lanes=" + str(_unlocked_lanes()) + " weapon=" + str(weapon_idx))

	# toast fade
	if _toast_timer > 0.0:
		_toast_timer -= dt
		var panel: PanelContainer = _lbl_toast.get_meta("panel")
		panel.modulate.a = clampf(_toast_timer / 0.35, 0.0, 1.0)
	if _full_toast_cd > 0.0:
		_full_toast_cd -= dt
	if _wait_carrier_cd > 0.0:
		_wait_carrier_cd -= dt
	if _far_carrier_cd > 0.0:
		_far_carrier_cd -= dt

	# debounced saves
	if _meta_save_timer > 0.0:
		_meta_save_timer -= dt
		if _meta_save_timer <= 0.0:
			_save_meta_now()
	if _terrain_save_timer > 0.0:
		_terrain_save_timer -= dt
		if _terrain_save_timer <= 0.0:
			_save_terrain_now()

	# buff timers
	if buff_boost > 0.0:
		buff_boost = maxf(0.0, buff_boost - dt)
	if buff_gold > 0.0:
		buff_gold = maxf(0.0, buff_gold - dt)
	if cannon_cd > 0.0:
		cannon_cd = maxf(0.0, cannon_cd - dt)
	if charge_cd > 0.0:
		charge_cd = maxf(0.0, charge_cd - dt)

	# --- booster pickup (buff_boost): all work speeds run on the boosted clock
	var dt_w: float = dt * _work_mult()
	# --- Autonomous carrier shuttle (container_idx >= 2): auto dispatch at 100% full, dump, return
	_update_shuttle(dt_w)
	# --- Direct cyclone -> belt pipes ($3,000 each): tank buffer streams 1:1 onto linked belts
	_update_direct_pipes(dt_w)
	# --- Auto-ship ($1,000): every truck that reaches 100% dispatches automatically
	if auto_ship and not _modal_any_open:
		if (_full_ready_lanes() as Array).size() > 0:
			_dispatch_truck()
	# --- Autonomous heavy equipment (weapon_idx >= 3): excavators + wheel loader work the pile on their own
	_update_machines(dt_w)
	# --- Live 4-channel wall Jumbotron CCTV feeds (staggered 1 channel/frame)
	_update_cctv(dt)

	# slow realistic woodchip slumping
	if slump_timer > 0.0:
		slump_timer = maxf(0.0, slump_timer - dt)
		slump_acc += dt
		if slump_acc >= SLUMP_INTERVAL:
			slump_acc = 0.0
			if not _slow_slump_step(slump_x, slump_z, slump_r):
				slump_timer = 0.0

	# --- Movement
	var mx: float = 0.0
	var mz: float = 0.0
	if not _modal_any_open:
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			mz -= 1.0
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
			mz += 1.0
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			mx -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			mx += 1.0
	var moving: bool = sqrt(mx * mx + mz * mz) > 0.05
	if charge_timer > 0.0:
		charge_timer = maxf(0.0, charge_timer - dt)
		var spd_c: float = 38.0 * dt
		_move_with_cliff_barrier(-sin(yaw) * spd_c, -cos(yaw) * spd_c, PLAYER_MIN_X, PLAYER_MAX_X, PLAYER_MIN_Z, PLAYER_MAX_Z)
		var ch_rad: float = 2.0 + float(upg.get("charge_cd", 0)) * 0.25
		if not _is_carry_full() and not _autonomous_dig_blocked() and not _hand_tool_dig_blocked() and _deform_at(player_pos.x, player_pos.z, ch_rad, 0.42) > 0.0:
			_add_sucked(roundf(500000.0 * dt / 0.48))
			_spawn_burst(player_pos.x, _get_height_at(player_pos.x, player_pos.z) + 0.5, player_pos.z, 3, true)
			_check_crates_hit(player_pos.x, player_pos.z, ch_rad)
		elif _hand_tool_dig_blocked():
			_notify_carrier_too_far()
		elif _is_carry_full():
			_notify_carry_full()
	elif moving:
		var spd: float = 8.6 * dt
		var sn: float = sin(yaw)
		var cs: float = cos(yaw)
		_move_with_cliff_barrier((mx * cs + mz * sn) * spd, (mz * cs - mx * sn) * spd, PLAYER_MIN_X, PLAYER_MAX_X, PLAYER_MIN_Z, PLAYER_MAX_Z)
	# --- solid structures & vehicles: push the player circle out so nothing can be walked through
	_resolve_player_colliders()

	# --- Camera eye height + anti-clipping cushion against the woodchip slope
	var ground_y: float = _get_height_at(player_pos.x, player_pos.z)
	var near_low: float = ground_y
	near_low = maxf(near_low, _get_height_at(player_pos.x + 0.45, player_pos.z))
	near_low = maxf(near_low, _get_height_at(player_pos.x - 0.45, player_pos.z))
	near_low = maxf(near_low, _get_height_at(player_pos.x, player_pos.z + 0.45))
	near_low = maxf(near_low, _get_height_at(player_pos.x, player_pos.z - 0.45))
	near_low = maxf(near_low, _get_height_at(player_pos.x + 0.7, player_pos.z + 0.7))
	near_low = maxf(near_low, _get_height_at(player_pos.x - 0.7, player_pos.z + 0.7))
	near_low = maxf(near_low, _get_height_at(player_pos.x + 0.7, player_pos.z - 0.7))
	near_low = maxf(near_low, _get_height_at(player_pos.x - 0.7, player_pos.z - 0.7))
	var target_y: float = minf(ground_y + 3.0, maxf(ground_y + 2.3, near_low + 0.65))
	player_pos.y += (target_y - player_pos.y) * (1.0 - exp(-16.0 * dt))
	if shake_amt > 0.001:
		shake_amt *= pow(0.001, dt)
	else:
		shake_amt = 0.0
	var sx: float = (randf() - 0.5) * shake_amt
	var sy: float = (randf() - 0.5) * shake_amt
	cam.position = Vector3(player_pos.x + sx, player_pos.y + sy, player_pos.z)
	cam.rotation = Vector3(pitch, yaw, 0.0)

	# --- Raycast the woodchip pile (analytic heightfield ray-march)
	last_hit_valid = false
	if not _modal_any_open:
		var fwd: Vector3 = -cam.global_transform.basis.z
		var origin: Vector3 = cam.global_transform.origin
		var hit: Vector3 = _raycast_terrain(origin, fwd, _reach())
		if hit.y > 0.03:
			last_hit = hit
			last_hit_valid = true
	_crosshair.hit = last_hit_valid
	if _crosshair.hit != _crosshair_hit_prev:
		_crosshair_hit_prev = _crosshair.hit
		_crosshair.queue_redraw()
	if last_hit_valid:
		var holding: bool = (hold_dig and (int(upg.get("holdPick", 0)) > 0 or _cur_weapon() != null)) or (auto_on and int(upg.get("autoToggle", 0)) > 0)
		if holding and _autonomous_dig_blocked():
			if _vac_mode():
				_notify_cyclone_full()
			else:
				_notify_wait_carrier()
			dig_accum = 0.0
		elif holding and _hand_tool_dig_blocked():
			_notify_carrier_too_far()
			dig_accum = 0.0
		elif holding:
			dig_accum += dt
			var gps: float = _hold_gps()
			var hold_iv: float = _hold_interval()
			if dig_accum >= hold_iv and gps > 0.0:
				var steps: int = maxi(1, int(floor(dig_accum / hold_iv)))
				dig_accum -= float(steps) * hold_iv
				var vac_buf: bool = _vac_mode()
				# space for the next sucked kg: fixed cyclone tank buffer (1,000 kg) in vacuum fleet mode,
				# otherwise the hand container
				var space_raw: float = (CYCLONE_BUF_MAX - cyclone_buf) if vac_buf else (_carry_cap() - carried)
				var space_h: float = maxf(0.0, float(roundi(space_raw)))
				if space_h <= 0.0:
					if vac_buf:
						_notify_cyclone_full()
					else:
						_notify_carry_full()
				else:
					var steps_n: int = mini(3, steps)
					var expected_h: float = maxf(1.0, _single_tap() * float(steps_n))
					var bite_h: float = clampf(space_h / expected_h, 0.0, 1.0)
					var rem: float = _deform_at(last_hit.x, last_hit.z, _radius(), _depth() * float(steps_n) * bite_h)
					if rem > 0.0:
						dig_count += 1
						var ratio: float = maxf(0.02, last_deform_ratio)
						var yield_amt: float = clampf(maxf(1.0, roundf(_single_tap() * float(steps_n) * ratio)), 1.0, space_h)
						_add_sucked(yield_amt)
						_spawn_burst(last_hit.x, last_hit.y, last_hit.z, 3, false)
						swing_anim = 0.7
						_play_dig_sfx()
						_check_crates_hit(last_hit.x, last_hit.z, _radius())
						_mark_meta_dirty()
						_refresh_hud()

	# --- Electric dust vacuum aura (every 5s)
	if int(upg.get("aura", 0)) > 0 and not won:
		aura_timer -= dt
		if aura_timer <= 0.0:
			aura_timer = 5.0
			var lv_a: int = int(upg.get("aura", 0))
			var rad_a: float = 2.6 + float(lv_a) * 0.55
			if not _is_carry_full() and not _autonomous_dig_blocked() and not _hand_tool_dig_blocked() and _deform_at(player_pos.x, player_pos.z, rad_a, 0.16 + float(lv_a) * 0.04) > 0.0:
				var g_a: float = roundf((4500.0 + float(lv_a) * 5000.0) * (1.0 + float(upg.get("biggerArea", 0)) * 0.2))
				_add_sucked(g_a)
				_spawn_grain_pop(g_a, "⚡", Color(0.49, 0.83, 0.99))
				_spawn_burst(player_pos.x, _get_height_at(player_pos.x, player_pos.z) + 0.3, player_pos.z, 6, false)
				_refresh_hud()

	# --- Metal detector (sound only within 5 m)
	if int(upg.get("detector", 0)) > 0 and not won:
		var min_d: float = Vector3(nail_pos.x - player_pos.x, nail_pos.y - player_pos.y, nail_pos.z - player_pos.z).length()
		var near_is_nail: bool = true
		for c in crates:
			var cd: float = Vector3(float(c["x"]) - player_pos.x, float(c["y"]) - player_pos.y, float(c["z"]) - player_pos.z).length()
			if cd < min_d:
				min_d = cd
				near_is_nail = false
		if min_d <= 5.0:
			beep_acc += dt
			if beep_acc >= maxf(0.14, min_d * 0.11):
				beep_acc = 0.0
				_play_sfx("beep_hi" if near_is_nail else "beep_lo", -6.0)
		else:
			beep_acc = 0.0

	# --- Animal breaker projectiles
	for i in range(projectiles.size() - 1, -1, -1):
		var p: Dictionary = projectiles[i]
		p["life"] = float(p["life"]) - dt
		p["nib"] = float(p["nib"]) + dt
		var pn: Node3D = p["node"]
		var pyaw: float = float(p["yaw"])
		var pspd: float = 6.5 * dt
		var pp: Vector3 = pn.position
		pp.x -= sin(pyaw) * pspd
		pp.z -= cos(pyaw) * pspd
		pp.y = _get_height_at(pp.x, pp.z) + 0.35
		pn.position = pp
		var an: Dictionary = p["animal"]
		var is_red: bool = bool(p["is_red"])
		if float(p["nib"]) >= 0.2:
			p["nib"] = 0.0
			var r_p: float = _deform_at(pp.x, pp.z, float(an["rad"]) * (1.6 if is_red else 0.72), 0.15)
			if r_p > 0.0:
				_add_grains_removed(float(an["eat_gps"]) * 0.2 * (3.0 if is_red else 1.0))
				_spawn_burst(pp.x, pp.y, pp.z, 3, is_red)
		if float(p["life"]) <= 0.0 or absf(pp.x) > 30.0 or absf(pp.z) > 30.0:
			var bx: float = pp.x
			var bz: float = pp.z
			var boom_mult: float = (1.0 + float(upg.get("animal_boom", 0)) * 0.25) * (3.0 if is_red else 1.0)
			_deform_at(bx, bz, float(an["rad"]) * boom_mult * 0.9, 0.38 * (1.8 if is_red else 1.0))
			var boom_g: float = roundf(float(an["boom"]) * boom_mult)
			_add_grains_removed(boom_g)
			_check_crates_hit(bx, bz, float(an["rad"]) * boom_mult)
			_spawn_burst(bx, _get_height_at(bx, bz) + 0.4, bz, 18 if is_red else 10, true)
			_play_sfx("boom", -2.0)
			shake_amt = minf(0.24, shake_amt + (0.2 if is_red else 0.1))
			_spawn_grain_pop(boom_g, "🔴💥" if is_red else "💥", Color(0.97, 0.44, 0.44) if is_red else Color(0.99, 0.88, 0.28))
			var c_gain: int = roundi((6.0 if is_red else 2.0) * _coin_mult())
			money += c_gain
			total_coins += c_gain
			pn.queue_free()
			projectiles.remove_at(i)
			_mark_meta_dirty()
			_refresh_hud()

	# --- Buried pickups bob / expose
	for c in crates:
		if not c["exposed"]:
			if _get_height_at(float(c["x"]), float(c["z"])) <= float(c["y"]) + 0.65:
				c["exposed"] = true
				c["node"].visible = true
			else:
				continue
		c["phase"] = float(c["phase"]) + dt * 3.0
		var cn: Node3D = c["node"]
		cn.rotation.y += dt * 1.4
		var cpos: Vector3 = cn.position
		cpos.y = maxf(float(c["y"]), _get_height_at(float(c["x"]), float(c["z"]))) + 0.34 + sin(float(c["phase"])) * 0.1
		cn.position = cpos

	# --- Popped coins bounce
	for i in range(popped_coins.size() - 1, -1, -1):
		var pc: Dictionary = popped_coins[i]
		pc["life"] = float(pc["life"]) - dt
		var pcn: MeshInstance3D = pc["node"]
		if float(pc["life"]) <= 0.0:
			pcn.queue_free()
			popped_coins.remove_at(i)
			continue
		pc["vy"] = float(pc["vy"]) - 10.0 * dt
		var pcpos: Vector3 = pcn.position
		pcpos.y += float(pc["vy"]) * dt
		pcn.position = pcpos
		pcn.rotation.y += dt * 11.0

	# --- Woodchip debris particles
	for i in range(particles.size() - 1, -1, -1):
		var pt: Dictionary = particles[i]
		pt["life"] = float(pt["life"]) - dt
		var pm: MeshInstance3D = pt["node"]
		if float(pt["life"]) <= 0.0:
			pm.queue_free()
			particles.remove_at(i)
			continue
		pt["vy"] = float(pt["vy"]) - 11.0 * dt
		var ppos: Vector3 = pm.position
		ppos.x += float(pt["vx"]) * dt
		ppos.y += float(pt["vy"]) * dt
		ppos.z += float(pt["vz"]) * dt
		pm.position = ppos
		pm.rotation.x += float(pt["rx"]) * dt
		pm.rotation.y += float(pt["ry"]) * dt

	# --- Per-lane belts: each unlocked lane's conveyor runs strictly on its OWN hopper feed.
	#     Hopper `mi` -> Conveyor `mi` -> Truck `mi` only (no auto-distribute, no cross-lane spillover).
	for li in range(lanes.size()):
		var bln: Dictionary = lanes[li]
		if li >= _unlocked_lanes():
			continue
		# blocked while this lane's truck is still pulling in or already 100% full
		var b_blocked: bool = (not _lane_arrived(bln)) or (not _lane_has_room(li))
		bln["kick"] = maxf(0.0, float(bln["kick"]) - dt * 1.4)
		var pkts: Array = bln["packets"]
		if not b_blocked and float(bln["pending"]) > 0.00001 and pkts.size() < 36 and (model_t - float(bln["last_spawn"])) * _work_mult() >= 0.24:
			var pend: float = float(bln["pending"])
			# 1:1 mass: never take more than pending (no round-up creation) and only deduct when the
			# packet was actually appended to the stream (no loss when all 36 packet slots are busy).
			var take: float = minf(pend, maxf(1.0, roundf(minf(pend, maxf(1.0, pend * 0.45)))))
			if _spawn_belt_packet(li, take):
				bln["pending"] = maxf(0.0, pend - take)
				bln["last_spawn"] = model_t
		var b_active: bool = not b_blocked and (pkts.size() > 0 or float(bln["kick"]) > 0.05 or (li == 0 and haul_bot_remaining > 0.0))
		var b_speed: float = 0.0
		if not b_blocked:
			b_speed = (0.95 + float(bln["kick"]) * 0.35) if b_active else 0.22
		bln["belt_active"] = b_active
		bln["belt_speed"] = b_speed
		_update_machine_belt_visuals(li, dt_w, b_speed)
		var cap_kg: float = float(_cur_truck()["cap"])
		for i in range(pkts.size() - 1, -1, -1):
			var bp: Dictionary = pkts[i]
			if b_blocked:
				continue
			bp["u"] = float(bp["u"]) + dt_w * b_speed * 0.42
			if float(bp["u"]) >= 1.0:
				var drop_kg: float = maxf(0.0001, float(bp["amt"]))
				var room_kg: float = maxf(0.0, cap_kg - float(bln["load_kg"]))
				var accepted: float = minf(drop_kg, room_kg)
				var leftover: float = drop_kg - accepted
				pit_arrived = minf(TOTAL_GRAINS, pit_arrived + accepted)
				bln["load_kg"] = float(bln["load_kg"]) + accepted
				bln["pour_stream_timer"] = maxf(float(bln["pour_stream_timer"]), 1.45)
				if leftover > 0.0:
					bln["pending"] = float(bln["pending"]) + leftover
				if float(bln["load_kg"]) >= cap_kg:
					bln["load_kg"] = cap_kg
					if not bln["full_notified"]:
						bln["full_notified"] = true
						var tr_w: Dictionary = _cur_truck()
						var rc: int = _full_ready_lanes().size()
						var wait_total: float = float(bln["pending"])
						for idx2 in range(pkts.size()):
							if idx2 != i:
								wait_total += float(pkts[idx2]["amt"])
						_play_sfx("coin_big", -4.0)
						if lang_en:
							var msg_e: String = str(tr_w["emo"]) + " Lane %d FULL — belt paused!" % (li + 1)
							if wait_total > 0.0:
								msg_e += " (%s waiting)" % _fmt_mass(wait_total)
							_show_toast(msg_e, "rare")
						else:
							var msg_k: String = str(tr_w["emo"]) + " %d호기 만차! 벨트 정지" % (li + 1)
							if wait_total > 0.0:
								msg_k += " (남은 %s 대기)" % _fmt_mass(wait_total)
							else:
								msg_k += " · %d대 출하 가능" % rc
							_show_toast(msg_k, "rare")
				_mark_meta_dirty()
				pkts.remove_at(i)
				_sync_dump_pile()
				_refresh_hud()
	_hopper_ring_mat.albedo_color = Color(0.98, 0.75, 0.14, 0.42 + sin(model_t * 4.0) * 0.28)

	# --- Auto loader bot (5 trips x 2.5t = 12.5t)
	if haul_bot_remaining > 0.0 and not won and _remaining() > 0.0:
		haul_bot_node.visible = true
		hb_beacon.visible = int(floor(model_t * 6.0)) % 2 == 0
		haul_bot_phase = fmod(haul_bot_phase + dt * 0.46, 1.0)
		if haul_bot_phase < 0.22:
			var ph1: float = haul_bot_phase / 0.22
			haul_bot_node.position = hb_mound_pos
			haul_bot_node.rotation.y = PI
			hb_arm.rotation.z = -0.35 + ph1 * 0.18
			hb_bucket.rotation.z = 0.45 - ph1 * 0.85
			hb_sand.visible = ph1 > 0.45
			if ph1 > 0.5 and haul_bot_scoop_tick != 1:
				haul_bot_scoop_tick = 1
				_deform_at(hb_mound_pos.x - 3.0, hb_mound_pos.z, 1.8, 0.14)
				_spawn_burst(hb_mound_pos.x - 2.6, 0.9, hb_mound_pos.z, 8, false)
		elif haul_bot_phase < 0.52:
			var ph2: float = (haul_bot_phase - 0.22) / 0.30
			haul_bot_node.position = hb_mound_pos.lerp(hb_hopper_pos, ph2)
			haul_bot_node.position.y = sin(model_t * 16.0) * 0.04
			haul_bot_node.rotation.y = atan2(-(hb_hopper_pos.z - hb_mound_pos.z), hb_hopper_pos.x - hb_mound_pos.x)
			hb_arm.rotation.z = 0.25
			hb_bucket.rotation.z = -0.35
			hb_sand.visible = true
			haul_bot_scoop_tick = 0
		elif haul_bot_phase < 0.72:
			var ph3: float = (haul_bot_phase - 0.52) / 0.20
			haul_bot_node.position = hb_hopper_pos
			haul_bot_node.rotation.y = 0.0
			hb_arm.rotation.z = 0.45 + ph3 * 0.12
			hb_bucket.rotation.z = -0.35 + ph3 * 1.45
			hb_sand.visible = ph3 < 0.55
			if ph3 > 0.45 and haul_bot_scoop_tick != 2:
				haul_bot_scoop_tick = 2
				var load_kg: float = minf(haul_bot_remaining, 2500.0)
				haul_bot_remaining = maxf(0.0, haul_bot_remaining - load_kg)
				# belt-direct source: credit grains_removed only (the same kg is fed to the belt below,
				# never double-added into the hand container -> 1:1 mass)
				_add_grains_removed(load_kg, true, false)
				_feed_belt(0, load_kg)
				_spawn_burst(BELT_INTAKE.x, BELT_INTAKE.y + 1.0, BELT_INTAKE.z, 10, true)
				_mark_meta_dirty()
				_refresh_hud()
		else:
			var ph4: float = (haul_bot_phase - 0.72) / 0.28
			haul_bot_node.position = hb_hopper_pos.lerp(hb_mound_pos, ph4)
			haul_bot_node.position.y = sin(model_t * 16.0) * 0.04
			haul_bot_node.rotation.y = PI
			hb_arm.rotation.z = 0.10 * (1.0 - ph4)
			hb_bucket.rotation.z = 0.55 * (1.0 - ph4)
			hb_sand.visible = false
			haul_bot_scoop_tick = 0
		if haul_bot_remaining <= 0.0:
			haul_bot_node.visible = false
			_show_toast(_t("🤖 자동 운반기 12.5t 상차 완료!", "🤖 Auto-Loader finished 12.5t!"), "rare")
			_refresh_hud()
	elif haul_bot_node.visible:
		haul_bot_node.visible = false

	# --- Optional menu blocker (ESC unlocks the mouse)
	if _modal_any_open:
		hold_dig = false

	# --- Royal rainbow shimmer for tier 6 clip
	if tier_idx == 5 and nail_node.visible:
		var hue: float = fmod(model_t * 0.35, 1.0)
		_clip_mat.albedo_color = Color.from_hsv(hue, 0.9, 0.62)
		_clip_glint_mat.albedo_color = Color.from_hsv(fmod(hue + 0.5, 1.0), 0.95, 0.68)

	# --- Horizontal-road trucks: departing trucks drive straight out east through their own road gate;
	#     the fresh empty truck on the same road waits outside until the loaded one has cleared the gate,
	#     then reverses straight back along that same road into its bay under its conveyor's exit chute.
	var cur_tr: Dictionary = _cur_truck()
	var cur_tr_bd: Dictionary = _bed_dims_for_tier(truck_idx)
	var wheel_radius: float = maxf(0.4, 0.95 * float(cur_tr["scale"]))
	for i in range(departing_trucks.size() - 1, -1, -1):
		var d: Dictionary = departing_trucks[i]
		d["speed"] = float(d["speed"]) + (13.5 - float(d["speed"])) * (1.0 - exp(-0.80 * dt))
		var dx_d: float = float(d["speed"]) * dt
		var dg: Node3D = d["group"]
		var dgp: Vector3 = dg.position
		# trucks face +X (east): dispatch drives straight forward out through their own east road gate
		dgp.x += dx_d
		dg.position = dgp
		d["beacon"].visible = int(floor(model_t * 7.0)) % 2 == 0
		var rot: float = dx_d / wheel_radius
		for wg in d["wheels"]:
			var wr: Vector3 = wg.rotation
			wr.x += rot
			wg.rotation = wr
		if dg.position.x - float(d.get("rear_ext", 4.0)) > W_X1 + 2.0:
			# whole truck (tailgate included) is clear outside the EAST exit gate
			dg.queue_free()
			departing_trucks.remove_at(i)

	var gap2: float = _truck_slot_gap()
	var u_cnt: int = _unlocked_lanes()
	var any_lane_busy: bool = departing_trucks.size() > 0
	for li in range(lanes.size()):
		var ln: Dictionary = lanes[li]
		if li >= u_cnt:
			for cc in ln["chute_chips"]:
				cc["mesh"].visible = false
			_set_lane_puff(li, false)
			continue
		var q: Array = ln["queue"]
		var ln_belt_active: bool = bool(ln["belt_active"])
		var ln_rz: float = float(ln["road_z"])
		var ln_bay_x: float = _truck_bay_x(li)
		for i in range(q.size()):
			var tr: Dictionary = q[i]
			var g: Node3D = tr["group"]
			var target_x: float = _queue_slot_x(li, i, gap2)
			var dist: float = target_x - g.position.x
			if dist > 0.02:
				# ONE-WAY DRIVE-THROUGH: empty truck drives straight FORWARD (+X) in through the west
				# gate to its bay. It holds outside the west gate while a departing truck on THIS road
				# (the full truck just ahead of it) is still pulling out of the bay — the arriving truck
				# always trails behind the leaving one, so they can never collide on the same lane.
				var hold_enter: bool = false
				for d2 in departing_trucks:
					if int(d2.get("lane_idx", -1)) == li:
						var d2g: Node3D = d2["group"]
						if d2g.position.x - float(d2.get("rear_ext", 4.0)) < target_x + 1.5:
							hold_enter = true
							break
				if hold_enter:
					tr["speed"] = 0.0
					tr["beacon"].visible = false
				else:
					var desired: float = minf(13.5, maxf(0.6, dist * 1.6))
					tr["speed"] = float(tr["speed"]) + (desired - float(tr["speed"])) * (1.0 - exp(-4.0 * dt))
					var step: float = minf(dist, float(tr["speed"]) * dt)
					var gp: Vector3 = g.position
					gp.x += step
					g.position = gp
					var rot2: float = step / wheel_radius
					for wg2 in tr["wheels"]:
						var wr2: Vector3 = wg2.rotation
						# truck faces +X and advances +X -> wheels spin forward
						wr2.x += rot2
						wg2.rotation = wr2
					tr["beacon"].visible = int(floor(model_t * 6.0)) % 2 == 0
					any_lane_busy = true
			else:
				var gp2: Vector3 = g.position
				gp2.x = target_x
				gp2.z = ln_rz
				g.position = gp2
				tr["speed"] = 0.0
				if i == 0:
					var is_full: bool = float(ln["load_kg"]) >= float(cur_tr["cap"])
					if is_full:
						tr["beacon"].visible = int(floor(model_t * 6.0)) % 2 == 0
					else:
						tr["beacon"].visible = ln_belt_active and int(floor(model_t * 4.0)) % 2 == 0
				else:
					tr["beacon"].visible = false

		# smooth rising woodchip pile inside the active truck
		var l_gap: float = float(ln["load_kg"]) - float(ln["visual_load_kg"])
		if absf(l_gap) > 0.05:
			var dlt: float = l_gap * (1.0 - exp(-3.4 * dt))
			ln["visual_load_kg"] = float(ln["visual_load_kg"]) + dlt
			if absf(float(ln["load_kg"]) - float(ln["visual_load_kg"])) < 0.15:
				ln["visual_load_kg"] = ln["load_kg"]
			if q.size() > 0:
				_apply_truck_load_visual(q[0], clampf(float(ln["visual_load_kg"]) / float(cur_tr["cap"]), 0.0, 1.0), float(ln["flatness"]))
		if float(ln["pour_stream_timer"]) > 0.0:
			ln["pour_stream_timer"] = maxf(0.0, float(ln["pour_stream_timer"]) - dt)
		var ln_pouring: bool = float(ln["pour_stream_timer"]) > 0.0 or absf(l_gap) > 0.35
		_set_lane_puff(li, ln_pouring)
		if ln_pouring:
			any_lane_busy = true

		# overhead one-shot leveling scraper bar (sweeps back -> front once on 100% FULL)
		var ln_full: bool = float(ln["load_kg"]) >= float(cur_tr["cap"]) - 0.01
		if not ln_full:
			ln["level_done"] = false
			ln["level_sweep"] = -1.0
			ln["flatness"] = 0.0
		elif not ln["level_done"] and float(ln["level_sweep"]) < 0.0 and _lane_arrived(ln) and float(ln["visual_load_kg"]) >= float(cur_tr["cap"]) * 0.96:
			ln["level_sweep"] = 0.0
		var carriage: Node3D = ln["carriage"]
		var blade: Node3D = ln["blade"]
		var sc_t: float = float(cur_tr["scale"])
		var load_frac: float = clampf(float(ln["visual_load_kg"]) / float(cur_tr["cap"]), 0.0, 1.0)
		var bd_t: Dictionary = cur_tr_bd
		var ky_t: float = float(bd_t["ky"])
		# NOTE: the gantry node itself is scaled by sc*ky (see _sync_truck_scale), so rim_top_y / park_y
		# are truck-local heights; the blade node y is converted into the gantry's compressed Y space.
		var rim_top_y: float = float(bd_t["base"]) + 0.14 + load_frac * (float(bd_t["h"]) - 0.18)
		var bed_rear: float = float(bd_t["cz"]) - float(bd_t["l"]) * 0.5
		var bed_front: float = float(bd_t["cz"]) + float(bd_t["l"]) * 0.5
		var sweep_rear: float = bed_rear - 0.17
		var sweep_front: float = bed_front + 0.20
		var rest_z: float = sweep_rear - 0.08
		if float(ln["level_sweep"]) >= 0.0:
			ln["level_sweep"] = minf(1.0, float(ln["level_sweep"]) + dt * 0.58)
			var sw: float = float(ln["level_sweep"])
			var ease: float = (2.0 * sw * sw) if sw < 0.5 else (1.0 - pow(-2.0 * sw + 2.0, 2.0) / 2.0)
			var lev_z: float = sweep_rear + ease * (sweep_front - sweep_rear)
			var cp: Vector3 = carriage.position
			cp.z += (lev_z - cp.z) * (1.0 - exp(-12.0 * dt))
			carriage.position = cp
			var bp2: Vector3 = blade.position
			bp2.y += (rim_top_y / ky_t - bp2.y) * (1.0 - exp(-10.0 * dt))
			blade.position = bp2
			ln["flatness"] = minf(1.0, maxf(float(ln["flatness"]), ease * 1.08))
			if q.size() > 0:
				_apply_truck_load_visual(q[0], load_frac, float(ln["flatness"]))
			any_lane_busy = true
			if sw >= 1.0:
				ln["level_sweep"] = -1.0
				ln["level_done"] = true
				ln["flatness"] = 1.0
				if q.size() > 0:
					_apply_truck_load_visual(q[0], load_frac, 1.0)
		else:
			var cp2: Vector3 = carriage.position
			cp2.z += (rest_z - cp2.z) * (1.0 - exp(-3.5 * dt))
			carriage.position = cp2
			var park_y: float = maxf(rim_top_y + 0.65, float(bd_t["base"]) + float(bd_t["h"]) + 0.5) / ky_t
			var bp3: Vector3 = blade.position
			bp3.y += (park_y - bp3.y) * (1.0 - exp(-4.0 * dt))
			blade.position = bp3

		# falling woodchip cascade from lane `li`'s 90° head transfer chute snout: chips ride the short
		# lengthwise feeder +X (rear -> front over the dump bed) and cascade off its discharge lip,
		# sweeping from the tailgate end toward the cab end as the load rises
		var mach_e: Dictionary = conv_machines[li]
		var hc_e: Dictionary = mach_e.get("head_chute", {})
		var m_exit: Vector3 = hc_e["end_pos"] if not hc_e.is_empty() else mach_e["exit"]
		var start_y: float = m_exit.y - 0.05
		var chips: Array = ln["chute_chips"]
		var bed_target_y: float = (float(bd_t["base"]) + 0.3 + load_frac * (float(bd_t["h"]) - 0.15)) * sc_t
		var bay_x_f: float = float(ln["bay_x"])
		var bed_rear_x: float = bay_x_f + (float(bd_t["cz"]) - float(bd_t["l"]) * 0.5) * sc_t
		var bed_front_x: float = bay_x_f + (float(bd_t["cz"]) + float(bd_t["l"]) * 0.5) * sc_t
		var sweep_lo: float = maxf(bed_rear_x + 0.35 * sc_t, m_exit.x - 0.75 * sc_t)
		var sweep_hi: float = minf(bed_front_x - 0.42 * sc_t, m_exit.x + 1.15 * sc_t)
		if sweep_hi < sweep_lo:
			sweep_hi = sweep_lo
		var tgt_x: float = lerpf(sweep_lo, sweep_hi, clampf(load_frac, 0.0, 1.0))
		var tgt_z: float = ln_rz
		var z_spread: float = maxf(0.25, sc_t * (float(bd_t["w"]) * 0.5 - 0.16))
		var x_spread: float = sc_t * 0.5
		for ci in range(chips.size()):
			var cc2: Dictionary = chips[ci]
			var cm: MeshInstance3D = cc2["mesh"]
			if not ln_pouring:
				cm.visible = false
				continue
			cc2["p"] = fmod(float(cc2["p"]) + dt * float(cc2["spd"]), 1.0)
			var u2: float = float(cc2["p"])
			cm.visible = true
			var land_x: float = tgt_x + float(cc2["oz"]) * x_spread * 2.0
			var land_z: float = tgt_z + float(cc2["ox"]) * z_spread
			cm.position = Vector3(
				m_exit.x + (land_x - m_exit.x) * u2 + float(cc2["ox"]) * 0.18 * (1.0 - u2),
				start_y - (u2 * u2) * (start_y - bed_target_y),
				m_exit.z + (land_z - m_exit.z) * u2
			)
			cm.rotation = Vector3(model_t * 7.0 + float(ci), model_t * 5.0 + float(ci) * 0.7, model_t * 6.0)

	# --- Final 100t helper beacon ring around the buried clip
	if not won and not nail_exposed and _remaining() <= 100000.0:
		_beacon_ring.visible = true
		_beacon_ring.position = Vector3(nail_pos.x, _get_height_at(nail_pos.x, nail_pos.z) + 0.14, nail_pos.z)
		var bs: float = 1.0 + sin(model_t * 6.0) * 0.25
		_beacon_ring.scale = Vector3(bs, 1.0, bs)
	else:
		_beacon_ring.visible = false

	# --- First-person viewmodel animation (SubViewport layer)
	var bob: float = (sin(model_t * 10.0) * 0.032) if moving else (sin(model_t * 2.0) * 0.01)
	if swing_anim > 0.0:
		swing_anim = maxf(0.0, swing_anim - dt * 5.2)
	var c_idx: int = container_idx
	var is_cart: bool = c_idx > 0
	var hv: bool = _manual_weapon_index() >= 2
	var dip: float = sin(swing_anim * PI) * (0.028 if hv else 0.14)
	var swing_rot: float = -sin(swing_anim * PI) * (0.045 if hv else 0.52)
	var sweep: float = sin(swing_anim * PI) * (0.045 if (is_cart or hv) else 0.16)
	vm_tool_pivot.position = Vector3(0.46 - sweep, -0.38 + bob * (0.35 if hv else 1.0) - dip, -0.74)
	vm_tool_pivot.rotation = Vector3(swing_rot, sweep * (0.5 if hv else 1.1), sweep * (0.3 if hv else 0.55))
	if hv:
		_vm_animate_heavy(dt, moving)
	if c_idx == 0:
		vm_cont_pivot.position = Vector3(-0.42, -0.42 + bob * 0.55, -0.76)
		vm_cont_pivot.rotation = Vector3(0.06, 0.0, sin(swing_anim * PI) * 0.04)
	elif c_idx == 1:
		var rx1: float = 0.02 + (sin(model_t * 10.0) * 0.018 if moving else 0.0)
		var rz1: float = (cos(model_t * 5.0) * 0.014) if moving else 0.0
		vm_cont_pivot.position = Vector3(0.0, -0.58 + bob * 0.40, -1.08)
		vm_cont_pivot.rotation = Vector3(rx1, 0.0, rz1)
	else:
		var rx2: float = 0.02 + (sin(model_t * 9.0) * 0.014 if moving else 0.0)
		var rz2: float = (cos(model_t * 4.5) * 0.010) if moving else 0.0
		vm_cont_pivot.position = Vector3(0.0, -0.60 + bob * 0.32, -1.16)
		vm_cont_pivot.rotation = Vector3(rx2, 0.0, rz2)
	var spin_speed: float = 18.0 if (hold_dig or auto_on) else 2.2
	for sp in vm_spinners:
		var sr: Vector3 = sp.rotation
		sr.z += dt * spin_speed
		sp.rotation = sr
	if moving:
		for wh in vm_wheels:
			var wr3: Vector3 = wh.rotation
			wr3.x -= dt * 8.5
			wh.rotation = wr3
	if vm_fill_mesh != null:
		var cap_v: float = maxf(1.0, _carry_cap())
		var fill_frac: float = clampf(carried / cap_v, 0.0, 1.0)
		vm_fill_mesh.visible = fill_frac > 0.002
		if vm_fill_mesh.visible:
			var s_y: float = maxf(0.05, fill_frac)
			vm_fill_mesh.scale = Vector3(1.0, s_y, 1.0)
			var fp: Vector3 = vm_fill_mesh.position
			fp.y = vm_fill_base_y + (vm_fill_max_h * s_y) * 0.5
			vm_fill_mesh.position = fp

	# --- third-person 3D worker avatar (layer 2 ONLY -> CCTV sees the player, 1st-person cam never)
	_update_worker_avatar(dt, moving, ground_y)

	# --- cyclone vacuum hose (single continuous tube) + motorized reel + spout: updated AFTER the
	#     camera + viewmodel pose for this frame so the hose start stays welded to the nozzle coupling
	_update_vacuum_system(dt)

	# --- Photoreal atmosphere FX: dust motes follow player, hopper dust, motion blur
	_update_atmosphere_fx(dt)
	_update_motion_blur(dt, moving)

	# --- HUD refresh (throttled, plus immediate refreshes happen after events)
	_hud_acc += dt
	if _hud_acc >= 0.1:
		_hud_acc = 0.0
		_refresh_hud()




# ---------------------------------------------------------------------------
#  GIANT WALL-MOUNTED 2x2 4-CHANNEL CCTV JUMBOTRON (田) — FULL UPPER NORTH WALL
# ---------------------------------------------------------------------------
func _apply_cctv_cam_spec(cam: Camera3D, spec: Dictionary) -> void:
	var cpos: Vector3 = spec["pos"]
	var clook: Vector3 = spec["look"]
	var cup: Vector3 = spec["up"]
	var ortho: float = float(spec.get("ortho", 0.0))
	if ortho > 0.0:
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.size = ortho
		cam.fov = float(spec["fov"])
		cam.look_at_from_position(cpos, clook, cup)
	else:
		cam.projection = Camera3D.PROJECTION_PERSPECTIVE
		cam.fov = float(spec["fov"])
		cam.look_at_from_position(cpos, clook, cup)


func _setup_cctv() -> void:
	# NORTH-wall 16:9 2x2 4-channel CCTV Jumbotron (田) centered on the factory centre axis x = -6.0:
	# outer dark-steel cabinet 62.756 m x 35.3 m = EXACT 16:9 (x = -37.38 .. +25.38, y = 13.35 ..
	# 48.65), flush on the north wall inner face (z = W_Z0 + 0.74 = -77.26), facing +Z SOUTH toward
	# the pile & spawn. Inner screen 58.844 m x 33.1 m = exact 16:9; each of the 4 quadrants
	# 29.422 m x 16.55 m = exact 16:9 shows a live 960x540 SubViewport (exact 16:9 -> zero stretch,
	# zero mirroring; UI overlays scale by viewport height: ui_s = min(vh/384, vw/640)). CH1-CH3 are
	# per-lane truck bed close-ups (CH2/CH3 carry a NO SIGNAL / 2·3호기 미가동 badge while locked),
	# CH4 looks down/north from the 44 m pile peak. Cameras render layer 2 only -> CeilingRig (layer
	# 9) never blocks any feed; the shadow-casting sun is layer 1 only -> CCTV casts ZERO shadows.
	_cctv_env = Environment.new()
	_cctv_env.background_mode = Environment.BG_COLOR
	_cctv_env.background_color = Color(0.04, 0.05, 0.07)
	_cctv_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_cctv_env.ambient_light_color = Color(0.76, 0.82, 0.90)
	_cctv_env.ambient_light_energy = 0.62
	_cctv_env.tonemap_mode = Environment.TONE_MAPPER_ACES
	_cctv_env.tonemap_exposure = 1.0
	_cctv_env.tonemap_white = 6.0
	_cctv_env.glow_enabled = false
	_cctv_env.fog_enabled = false
	var frame_dark: Material = _std(Color(0.06, 0.07, 0.09), 0.55, 0.42)
	var panel_dark: Material = _std(Color(0.03, 0.038, 0.052), 0.5, 0.36)
	var bezel_steel: Material = _std(Color(0.15, 0.18, 0.22), 0.55, 0.40)
	var bezel_steel_dk: Material = _std(Color(0.10, 0.12, 0.15), 0.5, 0.45)
	var div_mat: Material = _unshaded(Color(0.006, 0.008, 0.012))
	var qw: float = CCTV_QUAD_W
	var qh: float = CCTV_QUAD_H
	var qgap: float = CCTV_QUAD_GAP
	var inner_w: float = qw * 2.0 + qgap
	var inner_h: float = qh * 2.0 + qgap
	var out_w: float = CCTV_OUT_W
	var out_h: float = CCTV_OUT_H
	var bw_v: float = CCTV_BEZEL
	var bw_h: float = CCTV_BEZEL_H
	var mon := Node3D.new()
	mon.name = "CCTVJumbotron"
	mon.position = Vector3(CCTV_JUM_X, CCTV_JUM_Y, CCTV_JUM_Z)
	# local +Z -> world +Z SOUTH (faces the woodchip pile & spawn); local +X -> world +X = screen right
	# seen from the pile looking north (NOT mirrored); local +Y = world +Y (NOT upside-down).
	mon.rotation.y = 0.0
	add_child(mon)
	# dark steel back cabinet flush on the wall + recessed dark faceplate behind the screens
	_add_box(mon, Vector3(out_w, out_h, 0.42), Vector3(0.0, 0.0, -0.06), frame_dark)
	_add_box(mon, Vector3(inner_w + 0.4, inner_h + 0.4, 0.10), Vector3(0.0, 0.0, 0.16), panel_dark)
	# clean dark-steel bezel frame: 4 industrial rails (top/bottom 1.1 m, sides 1.956 m so BOTH the
	# outer cabinet and the inner screen stay exact 16:9), seated on a slim steel wall flange
	_add_box(mon, Vector3(out_w + 0.36, out_h + 0.36, 0.14), Vector3(0.0, 0.0, -0.215), bezel_steel_dk)
	_add_box(mon, Vector3(out_w, bw_v, 0.56), Vector3(0.0, out_h * 0.5 - bw_v * 0.5, 0.02), bezel_steel)
	_add_box(mon, Vector3(out_w, bw_v, 0.56), Vector3(0.0, -out_h * 0.5 + bw_v * 0.5, 0.02), bezel_steel)
	_add_box(mon, Vector3(bw_h, out_h - bw_v * 2.0, 0.56), Vector3(out_w * 0.5 - bw_h * 0.5, 0.0, 0.02), bezel_steel)
	_add_box(mon, Vector3(bw_h, out_h - bw_v * 2.0, 0.56), Vector3(-out_w * 0.5 + bw_h * 0.5, 0.0, 0.02), bezel_steel)
	# thin brushed-steel inner trim around the screen opening
	_add_box(mon, Vector3(inner_w + 0.18, 0.09, 0.50), Vector3(0.0, inner_h * 0.5 + 0.045, 0.06), bezel_steel_dk)
	_add_box(mon, Vector3(inner_w + 0.18, 0.09, 0.50), Vector3(0.0, -inner_h * 0.5 - 0.045, 0.06), bezel_steel_dk)
	# black crosshair dividers between the 4 channels (tile the exact inner 16:9 opening, zero gap)
	_add_quad(mon, inner_w, 0.30, Vector3(0.0, 0.0, 0.245), div_mat)
	_add_quad(mon, 0.30, inner_h, Vector3(0.0, 0.0, 0.245), div_mat)
	var qoff: Array = [Vector2(-qw * 0.5, qh * 0.5), Vector2(qw * 0.5, qh * 0.5), Vector2(-qw * 0.5, -qh * 0.5), Vector2(qw * 0.5, -qh * 0.5)]
	_cctv_vps.clear()
	_cctv_cams.clear()
	_cctv_rec_labels.clear()
	_cctv_title_labels.clear()
	_cctv_cap_labels.clear()
	_cctv_nosig_panels.clear()
	var theme_ui := Theme.new()
	theme_ui.default_font = _ui_font()
	var vw: float = float(CCTV_VP_SIZE.x)
	var vh: float = float(CCTV_VP_SIZE.y)
	# HD 16:9 feed scale: overlays scale with the 960x540 viewport (same visual weight as before)
	var ui_s: float = minf(vh / 384.0, vw / 640.0)
	theme_ui.default_font_size = int(round(14.0 * ui_s))
	for i in range(CCTV_SPECS.size()):
		var spec: Dictionary = CCTV_SPECS[i]
		var vp := SubViewport.new()
		vp.name = "CCTVViewport%d" % (i + 1)
		vp.size = CCTV_VP_SIZE
		vp.own_world_3d = false
		vp.transparent_bg = false
		vp.msaa_3d = Viewport.MSAA_DISABLED
		vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
		vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		vp.handle_input_locally = false
		vp.gui_disable_input = true
		add_child(vp)
		var cam := Camera3D.new()
		cam.name = "CCTVCam%d" % (i + 1)
		# every CCTV camera renders layer 2 only -> never sees the CeilingRig (layer 9)
		cam.cull_mask = int(spec.get("cull", 2))
		cam.near = 0.4
		cam.far = 190.0
		cam.environment = _cctv_env
		vp.add_child(cam)
		_apply_cctv_cam_spec(cam, spec)
		_cctv_vps.append(vp)
		_cctv_cams.append(cam)
		# --- crisp 2D channel graphics INSIDE each live feed: header bar, title, blinking REC, caption
		var ui_layer := CanvasLayer.new()
		ui_layer.name = "FeedUI%d" % (i + 1)
		vp.add_child(ui_layer)
		var ui_root := Control.new()
		ui_root.theme = theme_ui
		ui_root.position = Vector2.ZERO
		ui_root.size = Vector2(vw, vh)
		ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_layer.add_child(ui_root)
		# translucent NO SIGNAL badge shown on locked channels (CH2 / CH3); header & caption stay on top
		if spec.has("nosig_ko"):
			var ns_dim := ColorRect.new()
			ns_dim.color = Color(0.01, 0.014, 0.022, 0.58)
			ns_dim.position = Vector2(0.0, 27.0 * ui_s)
			ns_dim.size = Vector2(vw, vh - 54.0 * ui_s)
			ns_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ns_dim.visible = false
			ui_root.add_child(ns_dim)
			var ns_main := Label.new()
			ns_main.text = "NO SIGNAL"
			ns_main.add_theme_font_size_override("font_size", int(round(40.0 * ui_s)))
			ns_main.add_theme_color_override("font_color", Color(1.0, 0.30, 0.20))
			ns_main.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			ns_main.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			ns_main.position = Vector2(0.0, vh * 0.5 - 52.0 * ui_s)
			ns_main.size = Vector2(vw, 52.0 * ui_s)
			ns_main.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ns_dim.add_child(ns_main)
			var ns_sub := Label.new()
			ns_sub.text = str(spec["nosig_ko"]) if not lang_en else str(spec["nosig_en"])
			ns_sub.add_theme_font_size_override("font_size", int(round(22.0 * ui_s)))
			ns_sub.add_theme_color_override("font_color", Color(0.93, 0.95, 0.98))
			ns_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			ns_sub.position = Vector2(0.0, vh * 0.5 + 4.0 * ui_s)
			ns_sub.size = Vector2(vw, 34.0 * ui_s)
			ns_sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ns_dim.add_child(ns_sub)
			_cctv_nosig_panels.append({"root": ns_dim, "main": ns_main, "sub": ns_sub, "spec_idx": i})
		var hdr := ColorRect.new()
		hdr.color = Color(0.025, 0.04, 0.065, 0.84)
		hdr.position = Vector2(0.0, 0.0)
		hdr.size = Vector2(vw, 27.0 * ui_s)
		hdr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_root.add_child(hdr)
		var ttl := Label.new()
		ttl.text = str(spec["ko"]) if not lang_en else str(spec["en"])
		ttl.add_theme_font_size_override("font_size", int(round(15.0 * ui_s)))
		ttl.add_theme_color_override("font_color", Color(0.56, 0.94, 0.72))
		ttl.position = Vector2(9.0 * ui_s, 2.0 * ui_s)
		ttl.size = Vector2(470.0 * ui_s, 23.0 * ui_s)
		ttl.clip_text = true
		ttl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_root.add_child(ttl)
		var rec := Label.new()
		rec.text = "● REC"
		rec.add_theme_font_size_override("font_size", int(round(14.0 * ui_s)))
		rec.add_theme_color_override("font_color", Color(1.0, 0.25, 0.2))
		rec.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		rec.position = Vector2(vw - 100.0 * ui_s, 2.0 * ui_s)
		rec.size = Vector2(90.0 * ui_s, 23.0 * ui_s)
		rec.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_root.add_child(rec)
		var cbar := ColorRect.new()
		cbar.color = Color(0.025, 0.04, 0.065, 0.86)
		cbar.position = Vector2(0.0, vh - 27.0 * ui_s)
		cbar.size = Vector2(vw, 27.0 * ui_s)
		cbar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_root.add_child(cbar)
		var cap := Label.new()
		cap.text = str(spec["cap_ko"]) if not lang_en else str(spec["cap_en"])
		cap.add_theme_font_size_override("font_size", int(round(12.0 * ui_s)))
		cap.add_theme_color_override("font_color", Color(0.86, 0.90, 0.95))
		cap.position = Vector2(9.0 * ui_s, vh - 23.0 * ui_s)
		cap.size = Vector2(vw - 18.0 * ui_s, 21.0 * ui_s)
		cap.clip_text = true
		cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_root.add_child(cap)
		_cctv_title_labels.append(ttl)
		_cctv_rec_labels.append(rec)
		_cctv_cap_labels.append(cap)
		# --- live screen quadrant: unshaded SubViewport texture (UV 0,0 bottom-left -> top-left NOT flipped)
		var sm := StandardMaterial3D.new()
		sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		sm.albedo_texture = vp.get_texture()
		sm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
		sm.disable_receive_shadows = true
		var so: Vector2 = qoff[i]
		var qmi := _add_quad(mon, qw, qh, Vector3(so.x, so.y, 0.235), sm)
		qmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		qmi.set_meta("no_shadow", true)
	_cctv_lang_en = lang_en
	_apply_shadow_policy(mon)
	for vp2 in _cctv_vps:
		(vp2 as SubViewport).render_target_update_mode = SubViewport.UPDATE_ONCE


func _update_cctv_bed_cam(cam: Camera3D, spec: Dictionary) -> void:
	# CH1-CH3: clean ELEVATED 3/4 diagonal load-bay cameras (south-west, looking down into the open
	# dump bed from ~33 deg above). The framing box covers the whole truck (tailgate -> cab front)
	# plus the overhead conveyor head chute above the bed, and the camera distance is solved every
	# frame so all 8 box corners fit inside the 16:9 feed with clean breathing room for every tier
	# (1t / 5t / 15t / 25t / 50t trailer / 450t mega haul truck) — zero roof cropping, zero wall cut.
	var li: int = int(spec.get("lane", 0))
	var ti: int = clampi(truck_idx, 0, TRUCKS.size() - 1)
	var sc: float = float(TRUCKS[ti]["scale"])
	var bd: Dictionary = _bed_dims_for_tier(ti)
	var rzz: float = _lane_road_z(li)
	var gx: float = _truck_bay_x(li)
	if lanes.size() > li and (lanes[li]["queue"] as Array).size() > 0:
		var qg: Node3D = lanes[li]["queue"][0]["group"]
		if qg != null and is_instance_valid(qg):
			gx = qg.position.x
	var lane_x: float = float(CONVEYOR_LANES[clampi(li, 0, CONVEYOR_LANES.size() - 1)]["x"])
	var rear_e: float = float(bd["rear"]) * sc + 0.35
	var front_e: float = (float(bd["model_len"]) - float(bd["rear"])) * sc + 0.35
	var hw_t: float = (2.55 if ti >= 5 else 1.45) * sc + 0.15
	# focus box: whole truck + the overhead conveyor head chute over the bed
	var bx0: float = minf(gx - rear_e, lane_x - 1.25)
	var bx1: float = maxf(gx + front_e, lane_x + 3.45)
	var by0: float = 0.10
	var by1: float = 12.45
	var bz0: float = rzz - maxf(hw_t, 1.20)
	var bz1: float = rzz + maxf(hw_t, 1.20)
	var ctr := Vector3((bx0 + bx1) * 0.5, (by0 + by1) * 0.5, (bz0 + bz1) * 0.5)
	# fixed clean elevated 3/4 diagonal view (camera south-west of the bay, looking north-east & down)
	var az: float = deg_to_rad(30.0)
	var el: float = deg_to_rad(58.0)
	var dir_v := Vector3(-sin(az) * cos(el), sin(el), cos(az) * cos(el))
	var fov_v: float = float(spec["fov"])
	var tan_v: float = tan(deg_to_rad(fov_v * 0.5))
	var aspect: float = float(CCTV_VP_SIZE.x) / float(CCTV_VP_SIZE.y)
	var tan_h: float = tan_v * aspect
	var fill: float = 0.86
	var dist: float = 18.0
	for it in range(16):
		var cpos: Vector3 = ctr + dir_v * dist
		var fw: Vector3 = (ctr - cpos).normalized()
		var rt: Vector3 = fw.cross(Vector3.UP).normalized()
		var upv: Vector3 = rt.cross(fw).normalized()
		var req: float = 0.0
		for ci in range(8):
			var corner := Vector3(
				bx0 if (ci & 1) == 0 else bx1,
				by0 if (ci & 2) == 0 else by1,
				bz0 if (ci & 4) == 0 else bz1)
			var rel: Vector3 = corner - cpos
			var dz: float = rel.dot(fw)
			if dz < 0.2:
				continue
			var x_r: float = absf(rel.dot(rt)) / dz
			var y_r: float = absf(rel.dot(upv)) / dz
			req = maxf(req, maxf(y_r / tan_v, x_r / tan_h))
		if req <= 0.0001:
			break
		var k: float = req / fill
		if absf(k - 1.0) < 0.012:
			break
		dist = clampf(dist * k, 8.0, 90.0)
	var cam_pos: Vector3 = ctr + dir_v * dist
	# keep the camera above ground and clear of hoppers / tank / reel (safety for big tiers)
	cam_pos.y = maxf(cam_pos.y, 4.0)
	cam.fov = fov_v
	cam.look_at_from_position(cam_pos, ctr, Vector3.UP)


func _update_cctv(_dt: float) -> void:
	if _cctv_vps.is_empty():
		return
	_cctv_frame += 1
	# language toggle updates the channel header / caption text inside every live feed
	if _cctv_lang_en != lang_en:
		_cctv_lang_en = lang_en
		for i in range(mini(_cctv_title_labels.size(), CCTV_SPECS.size())):
			var spec_l: Dictionary = CCTV_SPECS[i]
			(_cctv_title_labels[i] as Label).text = str(spec_l["ko"]) if not lang_en else str(spec_l["en"])
			(_cctv_cap_labels[i] as Label).text = str(spec_l["cap_ko"]) if not lang_en else str(spec_l["cap_en"])
		for np_l in _cctv_nosig_panels:
			var sp_l: Dictionary = CCTV_SPECS[int(np_l["spec_idx"])]
			(np_l["sub"] as Label).text = str(sp_l["nosig_ko"]) if not lang_en else str(sp_l["nosig_en"])
	# CH1-CH3 dynamic per-lane bed cameras follow their lane's truck loading bay
	for i in range(_cctv_cams.size()):
		var sp: Dictionary = CCTV_SPECS[i]
		if str(sp.get("dyn", "")) == "bed":
			_update_cctv_bed_cam(_cctv_cams[i] as Camera3D, sp)
	# NO SIGNAL / N호기 미가동 overlay on channels whose lane is still locked (vanishes when unlocked)
	var unlocked_lanes: int = _unlocked_lanes()
	for np in _cctv_nosig_panels:
		var sp_n: Dictionary = CCTV_SPECS[int(np["spec_idx"])]
		(np["root"] as ColorRect).visible = int(sp_n.get("lock_lane", -1)) >= unlocked_lanes
	var busy: bool = departing_trucks.size() > 0
	if not busy:
		for li in range(unlocked_lanes):
			var ln: Dictionary = lanes[li]
			if bool(ln["belt_active"]) or float(ln["pour_stream_timer"]) > 0.0 or not _lane_arrived(ln):
				busy = true
				break
	var do_update: bool = busy or (_cctv_frame % 2 == 0)
	if do_update:
		var vp: SubViewport = _cctv_vps[_cctv_next]
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		_cctv_next = (_cctv_next + 1) % _cctv_vps.size()
	var blink_on: bool = int(floor(model_t * 2.0)) % 2 == 0
	for rl in _cctv_rec_labels:
		var rlab: Label = rl
		rlab.add_theme_color_override("font_color", Color(1.0, 0.25, 0.2) if blink_on else Color(0.34, 0.08, 0.07))


# ---------------------------------------------------------------------------
#  FIXED CYCLONE VACUUM SYSTEM (고정 진공흡입기) + SINGLE CONTINUOUS 100 m HOSE TUBE
# ---------------------------------------------------------------------------
func _build_cyclone_vacuum() -> void:
	# Clean zero-rust industrial cyclone vacuum tank on steel gantry legs on the flat concrete between
	# the woodchip pile and the hoppers, with a clear bay underneath where the tracked crawler carrier
	# parks directly under the discharge spout to be filled.
	var blue: Material = _mat_painted_blue
	var steel: Material = _mat_steel_bare
	var yellow: Material = _mat_painted_yellow
	var gun: Material = _mat_gunmetal
	_cyc_node = _node(self, "CycloneVacuum", CYCLONE_POS)
	var base: Node3D = _cyc_node
	for lx in [-2.6, 2.6]:
		for lz in [-2.2, 2.2]:
			_add_box(base, Vector3(0.26, 5.3, 0.26), Vector3(lx, 2.65, lz), steel)
			_add_box(base, Vector3(0.72, 0.2, 0.72), Vector3(lx, 0.1, lz), _mat_concrete_prop)
		_add_box(base, Vector3(0.16, 0.16, 4.66), Vector3(lx, 5.2, 0.0), steel)
		# diagonal safety brace snapped exactly between the two corner posts of this side frame
		# (endpoints embedded in the posts at z = -2.2 / +2.2, y = 0.55 / 2.70 -> nothing floating)
		var br_a := Vector3(lx, 2.70, -2.2) if lx < 0.0 else Vector3(lx, 0.55, 2.2)
		var br_b := Vector3(lx, 0.55, 2.2) if lx < 0.0 else Vector3(lx, 2.70, -2.2)
		var br_d: Vector3 = br_b - br_a
		var br_len: float = br_d.length()
		var br_rot: float = atan2(-br_d.y, br_d.z)
		var br_mi: MeshInstance3D = _add_box(base, Vector3(0.14, 0.14, br_len), (br_a + br_b) * 0.5, yellow, Vector3(br_rot, 0.0, 0.0))
		br_mi.name = "CycloneSideBrace"
	for lz2 in [-2.2, 2.2]:
		_add_box(base, Vector3(5.46, 0.16, 0.16), Vector3(0.0, 5.2, lz2), steel)
	_add_box(base, Vector3(5.5, 0.16, 4.7), Vector3(0.0, 5.34, 0.0), _mat_painted_dark)
	# cyclone barrel + conical hopper + discharge spout (spout bottom at CYCLONE_SPOUT_Y = 2.5 m)
	_add_cyl(base, 1.9, 1.9, 2.6, 28, Vector3(0.0, 6.78, 0.0), blue)
	_add_cyl(base, 2.0, 2.0, 0.18, 28, Vector3(0.0, 5.5, 0.0), yellow)
	_add_cyl(base, 2.0, 2.0, 0.18, 28, Vector3(0.0, 8.06, 0.0), yellow)
	_add_cyl(base, 1.9, 0.42, 1.9, 28, Vector3(0.0, 4.46, 0.0), blue)
	_add_cyl(base, 0.42, 0.42, 1.0, 18, Vector3(0.0, 3.0, 0.0), gun)
	_add_cyl(base, 0.52, 0.52, 0.14, 18, Vector3(0.0, 2.55, 0.0), yellow)
	# top exhaust duct
	_add_cyl(base, 0.55, 0.55, 1.7, 18, Vector3(0.0, 8.95, 0.0), gun)
	_add_cyl(base, 0.62, 0.62, 0.18, 18, Vector3(0.0, 9.86, 0.0), yellow)
	# raw-chip intake duct on the pile side (-X) with round hose port
	_add_box(base, Vector3(1.3, 1.2, 1.2), Vector3(-2.25, 6.6, 0.0), gun)
	_add_cyl(base, 0.5, 0.5, 0.5, 16, Vector3(-2.95, 6.6, 0.0), steel, Vector3(0.0, 0.0, PI * 0.5))
	# suction blower motor on the gantry deck
	_add_box(base, Vector3(1.3, 0.9, 1.1), Vector3(1.9, 5.95, 0.0), _mat_painted_dark)
	_add_cyl(base, 0.35, 0.35, 1.5, 14, Vector3(1.9, 6.9, 0.0), steel)
	_add_box(base, Vector3(1.4, 0.5, 1.0), Vector3(1.45, 6.6, 0.0), gun)
	# spout woodchip stream (visible while suction fills the carrier parked under the spout)
	_spout_chips = []
	# Crisp falling woodchip stream (MultiMesh, 64 opaque brown chip chunks, 2 draw calls):
	# falls straight from the cyclone bottom discharge spout into the open carrier bed below.
	var chip_box: BoxMesh = _box_mesh(Vector3(0.11, 0.05, 0.16))
	_spout_stream_mm = MultiMesh.new()
	_spout_stream_mm.transform_format = MultiMesh.TRANSFORM_3D
	_spout_stream_mm.mesh = chip_box
	_spout_stream_mm.instance_count = SPOUT_STREAM_N
	_spout_parts = []
	var rng_c := RandomNumberGenerator.new()
	rng_c.seed = 977123
	for ci in range(SPOUT_STREAM_N):
		var ang_c: float = rng_c.randf() * TAU
		var rr_c: float = sqrt(rng_c.randf()) * 0.26
		_spout_parts.append({
			"p": rng_c.randf(), "ox": cos(ang_c) * rr_c / 0.26, "oz": sin(ang_c) * rr_c / 0.26,
			"spd": 2.4 + rng_c.randf() * 1.1, "spin": (rng_c.randf() - 0.5) * 9.0,
			"ph": rng_c.randf() * TAU, "sc": 0.75 + rng_c.randf() * 0.6,
		})
		_spout_stream_mm.set_instance_transform(ci, Transform3D(Basis.IDENTITY, Vector3(CYCLONE_POS.x, -50.0, CYCLONE_POS.z)))
	_spout_stream_mmi = MultiMeshInstance3D.new()
	_spout_stream_mmi.name = "SpoutChipStream"
	_spout_stream_mmi.multimesh = _spout_stream_mm
	_spout_stream_mmi.material_override = _chip_mat_a
	_spout_stream_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_spout_stream_mmi.set_meta("no_shadow", true)
	_spout_stream_mmi.visible = false
	add_child(_spout_stream_mmi)
	# --- ONE single continuous smooth vacuum hose tube (ONE ArrayMesh, 1 draw call). The 60-station
	#     circular tube is rebuilt every frame from the handheld nozzle hose coupling, droops down
	#     onto the woodchip surface and drapes along the terrain to the motorized hose reel fairlead
	#     with a parallel-transport (Bishop) frame -> zero twists, zero gaps, zero loose cylinders.
	_hose_root = _node(self, "VacuumHose")
	_hose_am = ArrayMesh.new()
	_hose_mi = MeshInstance3D.new()
	_hose_mi.name = "HoseTube"
	_hose_mi.mesh = _hose_am
	_hose_mat = _painted(Color(0.05, 0.054, 0.062), 0.06, 0.72, 2.2, true, 0.75)
	_hose_mi.material_override = _hose_mat
	_hose_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_hose_mi.set_meta("no_shadow", true)
	_hose_root.add_child(_hose_mi)
	_hose_pts = []
	_hose_root.visible = false
	# intake flange collar the hose plugs into on the cyclone's -X raw-chip intake duct
	_add_cyl(base, 0.19, 0.34, 0.34, 20, Vector3(-3.22, 6.6, 0.0), yellow, Vector3(0.0, 0.0, PI * 0.5))
	_add_torus(base, 0.16, 0.245, Vector3(-3.40, 6.6, 0.0), yellow, Vector3(0.0, 0.0, PI * 0.5), 20, 10)
	# --- motorized steel hose reel (전동 호스 감개) beside the tank + rigid connector pipe to the flange
	_build_hose_reel()
	# --- overhead bridge crane (runways + bridge + trolley + festoon): hose hangs from the trolley
	_build_hose_crane(base)
	# --- direct cyclone -> belt transfer pipes (직결 배관): 1 per lane, visible only when purchased
	_build_direct_pipes()


func _build_direct_pipes() -> void:
	# Clean overhead steel transfer pipes from the cyclone barrel to each lane's intake hopper.
	# Each pipe is its own Node3D (DirectPipe1..3) and stays hidden until that lane's pipe is bought.
	_pipe_nodes = []
	var body_m: Material = _mat_painted_blue
	var ring_m: Material = _mat_painted_yellow
	var steel_m: Material = _mat_steel_bare
	var top_y: float = 7.6
	var drop_y: float = 2.35
	for li in range(CONVEYOR_LANES.size()):
		var root := Node3D.new()
		root.name = "DirectPipe%d" % (li + 1)
		add_child(root)
		var ha: Vector3 = Vector3(float(CONVEYOR_LANES[li]["x"]), 0.0, HOPPER_CENTER_Z)
		var a := Vector3(CYCLONE_POS.x, top_y, CYCLONE_POS.z)
		var c := Vector3(ha.x, top_y, ha.z)
		var mid: Vector3 = (a + c) * 0.5
		var dx: float = c.x - a.x
		var dz: float = c.z - a.z
		var run_len: float = sqrt(dx * dx + dz * dz)
		var yaw_p: float = atan2(dx, dz)
		# horizontal run (box aligned along local Z, rotated to the lane direction)
		_add_box(root, Vector3(0.56, 0.56, run_len), mid, body_m, Vector3(0.0, yaw_p, 0.0))
		# elbow at the cyclone barrel + start flange
		_add_cyl(root, 0.40, 0.40, 0.5, 18, a + Vector3(0.0, -0.25, 0.0), body_m)
		_add_cyl(root, 0.38, 0.38, 0.14, 18, a + Vector3(0.0, -0.02, 0.0), ring_m)
		# vertical drop into the hopper funnel
		var drop_h: float = top_y - drop_y
		_add_cyl(root, 0.34, 0.34, drop_h, 18, Vector3(ha.x, drop_y + drop_h * 0.5, ha.z), body_m)
		_add_cyl(root, 0.42, 0.42, 0.16, 18, Vector3(ha.x, top_y - 0.05, ha.z), ring_m)
		_add_cyl(root, 0.40, 0.40, 0.14, 18, Vector3(ha.x, drop_y + 0.05, ha.z), ring_m)
		_add_cyl(root, 0.30, 0.42, 0.35, 18, Vector3(ha.x, drop_y - 0.16, ha.z), steel_m)
		# support collars along the run
		for frac in [0.33, 0.68]:
			var cp: Vector3 = a.lerp(c, frac)
			_add_cyl(root, 0.38, 0.38, 0.12, 18, cp, ring_m, Vector3(0.0, 0.0, PI * 0.5))
		root.visible = false
		_pipe_nodes.append(root)


func _sync_pipe_visuals() -> void:
	# Show only the direct pipes that are actually purchased (and whose conveyor lane is unlocked).
	for li in range(_pipe_nodes.size()):
		var pn: Node = _pipe_nodes[li]
		if pn == null or not is_instance_valid(pn):
			continue
		var on: bool = li < pipe_unlocked.size() and bool(pipe_unlocked[li]) and li < _unlocked_lanes()
		(pn as Node3D).visible = on


func _update_direct_pipes(dt: float) -> void:
	# Direct cyclone -> belt transfer: every purchased pipe moves up to PIPE_FLOW_KG_S (300 kg/s)
	# straight from the cyclone tank buffer onto its linked lane's belt (1:1 kg via _feed_belt).
	# Round-robin order so multiple pipes share the tank evenly and conserve mass exactly.
	if dt <= 0.0 or cyclone_buf <= 0.0:
		return
	var n_lanes: int = _unlocked_lanes()
	var moved_any: bool = false
	for off in range(3):
		if cyclone_buf <= 0.0:
			break
		var li: int = (int(_pipe_turn) + off) % 3
		if li >= n_lanes or not bool(pipe_unlocked[li]):
			continue
		var want: float = PIPE_FLOW_KG_S * dt
		var take: float = minf(cyclone_buf, want)
		if take <= 0.0:
			continue
		cyclone_buf = maxf(0.0, cyclone_buf - take)
		_feed_belt(li, take)
		moved_any = true
	if moved_any:
		_pipe_turn = (int(_pipe_turn) + 1) % 3
		_mark_meta_dirty()


func _hose_floor_y(x: float, z: float) -> float:
	# Gravity-drape surface: the hose centerline rests on the real terrain / concrete slab at
	# _get_height_at + HOSE_DRAPE_CLEAR (0.14 m) — never above it, never floating in the air.
	return _get_height_at(x, z) + HOSE_DRAPE_CLEAR


func _build_hose_crane(base: Node3D) -> void:
	# Overhead bridge-crane dust collection (천장 크레인 집진 호스) replacing the old low boom arm:
	#  - vertical steel mast + dust riser pipe from the cyclone top (y = 9.9) straight up to runway A
	#    at y = 41.3 (30 m above the cyclone, directly under the feed point (20, 1.8)),
	#  - runway A (z = 1.8, passes over the cyclone) and runway B (z = 100, south) I-beams along X
	#    hung from the roof underside by slender steel hanger rods every 12 m,
	#  - a bridge girder spanning the two runways along Z riding on runway end trucks (moves along X),
	#  - a trolley on the bridge girder (moves along Z) with its hose outlet at y = CRANE_TROLLEY_OUT_Y.
	# The festoon (U-loop cable carrier) runs from the feed along runway A to the bridge, then along
	# the bridge to the trolley — rebuilt in _update_vacuum_system when the trolley moves.
	var steel: Material = _mat_steel_bare
	var yellow: Material = _mat_painted_yellow
	var gun: Material = _mat_gunmetal
	var hose_m: Material = _hose_mat
	var rail_top: float = CRANE_RAIL_Y
	var rail_len: float = CRANE_RAIL_X1 - CRANE_RAIL_X0
	var rail_cx: float = (CRANE_RAIL_X1 + CRANE_RAIL_X0) * 0.5
	# --- vertical mast + riser pipe from the cyclone top to the runway A feed box (world x 20, z 1.8)
	var mast_bot: float = 9.9
	var mast_top: float = CRANE_RISER_TOP_Y
	var mast_h: float = mast_top - mast_bot
	_add_box(base, Vector3(0.5, mast_h, 0.5), Vector3(0.0, mast_bot + mast_h * 0.5, 0.0), _beam_mat)
	# dust riser pipe clamped to the front (-X pile side) face of the mast
	var pipe_x: float = -0.42
	var pipe_h: float = CRANE_RAIL_Y - 0.75 - mast_bot + 0.4
	_add_cyl(base, 0.17, 0.17, pipe_h, 14, Vector3(pipe_x, mast_bot + pipe_h * 0.5, 0.0), hose_m)
	var clamp_y: float = mast_bot + 2.4
	while clamp_y < mast_top - 1.0:
		_add_box(base, Vector3(0.34, 0.14, 0.44), Vector3(-0.22, clamp_y, 0.0), steel)
		_add_cyl(base, 0.205, 0.205, 0.12, 12, Vector3(pipe_x, clamp_y, 0.0), yellow)
		clamp_y += 5.2
	# top flange collar where the riser enters the runway feed box
	_add_cyl(base, 0.30, 0.24, 0.34, 16, Vector3(0.0, mast_top + 0.1, 0.0), steel)
	_add_box(base, Vector3(0.9, 0.55, 0.9), Vector3(0.0, rail_top - 0.62, 0.0), gun)
	_add_box(base, Vector3(1.1, 0.22, 1.1), Vector3(0.0, rail_top - 0.95, 0.0), yellow)
	# --- two runway I-beams along X (web + top/bottom flanges) at z = 1.8 and z = 100
	for rz in [CRANE_RUNWAY_AZ, CRANE_RUNWAY_BZ]:
		_add_box(self, Vector3(rail_len, 0.65, 0.36), Vector3(rail_cx, rail_top - 0.425, rz), _beam_mat)
		_add_box(self, Vector3(rail_len, 0.10, 0.56), Vector3(rail_cx, rail_top - 0.05, rz), _beam_mat)
		_add_box(self, Vector3(rail_len, 0.10, 0.62), Vector3(rail_cx, rail_top - 0.80, rz), _beam_mat)
		# slender hanger rods from the runway up to the roof underside (y = 51.9), every 12 m
		var hx: float = CRANE_RAIL_X0 + 4.0
		while hx <= CRANE_RAIL_X1 - 2.0:
			var rod_bot: float = rail_top - 0.05
			var rod_top: float = 51.9
			for dz_r in [-0.2, 0.2]:
				_add_box(self, Vector3(0.07, rod_top - rod_bot, 0.07), Vector3(hx, (rod_bot + rod_top) * 0.5, rz + dz_r), steel)
			_add_box(self, Vector3(0.24, 0.10, 0.66), Vector3(hx, rod_top + 0.04, rz), gun)
			hx += 12.0
	# --- bridge girder riding on the two runways (moves along X) -> `_crane_bridge`
	_crane_bridge = Node3D.new()
	_crane_bridge.name = "OverheadCraneBridge"
	_crane_bridge.position = Vector3(_trolley_x, rail_top, 0.0)
	add_child(_crane_bridge)
	var bb: Node3D = _crane_bridge
	var span: float = CRANE_RUNWAY_BZ - CRANE_RUNWAY_AZ
	var span_cz: float = (CRANE_RUNWAY_BZ + CRANE_RUNWAY_AZ) * 0.5
	_add_box(bb, Vector3(0.50, 0.55, span + 1.1), Vector3(0.0, 0.33, span_cz), _beam_mat)
	_add_box(bb, Vector3(0.86, 0.10, span + 1.1), Vector3(0.0, 0.63, span_cz), _beam_mat)
	_add_box(bb, Vector3(0.74, 0.12, span + 0.6), Vector3(0.0, 0.05, span_cz), yellow)
	for ez in [CRANE_RUNWAY_AZ, CRANE_RUNWAY_BZ]:
		_add_box(bb, Vector3(1.0, 0.30, 1.5), Vector3(0.0, 0.16, ez), gun)
		for wx in [-0.36, 0.36]:
			_add_cyl(bb, 0.13, 0.13, 0.12, 14, Vector3(wx, -0.03, ez), steel, Vector3(0.0, 0.0, PI * 0.5))
		_add_box(bb, Vector3(1.1, 0.14, 0.22), Vector3(0.0, 0.30, ez - 0.65), yellow)
		_add_box(bb, Vector3(1.1, 0.14, 0.22), Vector3(0.0, 0.30, ez + 0.65), yellow)
	# --- trolley hanging on the bridge girder (moves along Z) -> `_crane_trolley`
	_crane_trolley = Node3D.new()
	_crane_trolley.name = "OverheadCraneTrolley"
	_crane_trolley.position = Vector3(_trolley_x, rail_top, _trolley_z)
	add_child(_crane_trolley)
	var tr: Node3D = _crane_trolley
	for sx in [-0.36, 0.36]:
		_add_box(tr, Vector3(0.09, 1.05, 1.0), Vector3(sx, 0.10, 0.0), yellow)
		_add_cyl(tr, 0.10, 0.10, 0.08, 12, Vector3(sx * 0.9, 0.56, 0.34), gun, Vector3(0.0, 0.0, PI * 0.5))
		_add_cyl(tr, 0.10, 0.10, 0.08, 12, Vector3(sx * 0.9, 0.56, -0.34), gun, Vector3(0.0, 0.0, PI * 0.5))
	_add_box(tr, Vector3(0.86, 0.22, 1.04), Vector3(0.0, -0.28, 0.0), gun)
	_add_box(tr, Vector3(0.60, 0.46, 0.72), Vector3(0.0, -0.56, 0.0), _mat_painted_blue)
	_add_cyl(tr, 0.17, 0.17, 0.50, 14, Vector3(0.0, -0.62, 0.0), steel, Vector3(PI * 0.5, 0.0, 0.0))
	_add_cyl(tr, 0.19, 0.19, 0.44, 16, Vector3(0.0, CRANE_TROLLEY_OUT_Y - rail_top + 0.24, 0.0), steel)
	_add_cyl(tr, 0.23, 0.23, 0.10, 16, Vector3(0.0, CRANE_TROLLEY_OUT_Y - rail_top + 0.08, 0.0), yellow)
	_add_sphere(tr, 0.08, Vector3(0.0, 0.28, 0.42), _emissive(Color(1.0, 0.62, 0.08), Color(1.0, 0.5, 0.05), 2.0), 10)
	# --- festoon (U-loop cable carrier) mesh: rebuilt when the bridge/trolley moves
	_festoon_am = ArrayMesh.new()
	_festoon_mi = MeshInstance3D.new()
	_festoon_mi.name = "OverheadFestoon"
	_festoon_mi.mesh = _festoon_am
	_festoon_mi.material_override = _hose_mat
	_festoon_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_festoon_mi.set_meta("no_shadow", true)
	add_child(_festoon_mi)
	_festoon_mi.visible = false
	_festoon_pts = []
	_festoon_dirty = true


func _hose_trolley_outlet_world() -> Vector3:
	return Vector3(_trolley_x, CRANE_TROLLEY_OUT_Y, _trolley_z)


func _festoon_polyline() -> Array:
	# U-loop festoon route: feed on runway A (above the cyclone riser) -> along runway A south face
	# to the bridge end -> over to the bridge girder -> along the bridge to the trolley -> down into
	# the trolley hose outlet. Two runs of catenary-like U loops (sag CRANE_FESTOON_SAG).
	var pts: Array = []
	var bx: float = _trolley_x
	var tz: float = _trolley_z
	var y_run: float = CRANE_RAIL_Y - 0.42
	var z_run: float = CRANE_RUNWAY_AZ + 0.44
	var p_feed := Vector3(CRANE_FEED_X, y_run, z_run)
	pts.append(p_feed)
	# 1) runway run: from CRANE_FEED_X to bx
	var dx: float = bx - CRANE_FEED_X
	var len1: float = absf(dx)
	if len1 > 0.4:
		var n_l1: int = clampi(int(round(len1 / 3.2)), 1, 32)
		var pitch1: float = len1 / float(n_l1)
		var steps1: int = maxi(2, int(ceil(len1 / (pitch1 / 9.0))))
		for i in range(1, steps1 + 1):
			var s: float = float(i) / float(steps1) * len1
			var u: float = fmod(s, pitch1) / pitch1
			var sag: float = CRANE_FESTOON_SAG * (1.0 - cos(TAU * u)) * 0.5
			pts.append(Vector3(CRANE_FEED_X + signf(dx) * s, y_run - sag, z_run))
	else:
		pts.append(Vector3(bx, y_run, z_run))
	# 2) jog from the runway end to the bridge girder west side
	var y_br: float = CRANE_RAIL_Y + 0.20
	var x_br: float = bx - 0.46
	var z_b0: float = CRANE_RUNWAY_AZ + 1.05
	pts.append(Vector3(bx, y_run, z_run + 0.35))
	pts.append(Vector3(x_br, y_br, z_b0 - 0.45))
	pts.append(Vector3(x_br, y_br, z_b0))
	# 3) bridge run: from z_b0 to tz
	var dz: float = tz - z_b0
	var len2: float = absf(dz)
	if len2 > 0.4:
		var n_l2: int = clampi(int(round(len2 / 3.2)), 1, 36)
		var pitch2: float = len2 / float(n_l2)
		var steps2: int = maxi(2, int(ceil(len2 / (pitch2 / 9.0))))
		for i in range(1, steps2 + 1):
			var s2: float = float(i) / float(steps2) * len2
			var u2: float = fmod(s2, pitch2) / pitch2
			var sag2: float = CRANE_FESTOON_SAG * (1.0 - cos(TAU * u2)) * 0.5
			pts.append(Vector3(x_br, y_br - sag2, z_b0 + signf(dz) * s2))
	else:
		pts.append(Vector3(x_br, y_br, tz))
	# 4) into the trolley outlet
	pts.append(Vector3(bx - 0.30, y_br - 0.30, tz))
	pts.append(Vector3(bx, CRANE_TROLLEY_OUT_Y + 0.15, tz))
	pts.append(Vector3(bx, CRANE_TROLLEY_OUT_Y, tz))
	return pts


func _build_hose_reel() -> void:
	# Motorized steel hose reel (전동 호스 감개) on the flat concrete right beside the cyclone tank:
	# heavy steel A-frame stand, flanged drum with a coiled dark rubber hose, electric drive box, hose
	# guide tray + pile-side fairlead feed exit, and a rigid steel connector pipe that rises from the
	# +X drum hub straight into the cyclone's raw-chip intake flange. In _update_vacuum_system the
	# drum spins (reel_angle += delta_len / drum_radius) and the coiled hose radius shrinks/grows as
	# the hose unspools / winds back in.
	var steel: Material = _mat_steel_bare
	var yellow: Material = _mat_painted_yellow
	var dark: Material = _mat_painted_dark
	var gun: Material = _mat_gunmetal
	var blue: Material = _mat_painted_blue
	var hose_m: Material = _hose_mat
	_hose_reel_root = _node(self, "HoseReel", HOSE_REEL_POS)
	var base: Node3D = _hose_reel_root
	var ah: float = HOSE_REEL_AXLE_H
	# --- heavy steel A-frame stand: two frames either side of the drum (legs spread along Z)
	for sx in [-1.0, 1.0]:
		var fx: float = sx * 0.72
		for sz in [-1.0, 1.0]:
			var leg: MeshInstance3D = _add_box(base, Vector3(0.18, 1.84, 0.15), Vector3(fx, 0.775, sz * 0.49), steel, Vector3(-sz * 0.564, 0.0, 0.0))
			leg.name = "ReelLeg"
			leg.set_meta("reel_leg", true)
			_add_box(base, Vector3(0.36, 0.09, 0.36), Vector3(fx, 0.045, sz * 0.98), dark)
			_add_box(base, Vector3(0.22, 0.10, 0.22), Vector3(fx, 0.12, sz * 0.94), yellow)
		_add_box(base, Vector3(0.16, 0.14, 1.74), Vector3(fx, 0.62, 0.0), steel)
		_add_box(base, Vector3(0.14, 0.12, 1.02), Vector3(fx, 1.06, 0.0), steel)
		# pillow-block bearing + retaining brackets at the apex
		_add_cyl(base, 0.17, 0.17, 0.20, 18, Vector3(fx, ah, 0.0), gun, Vector3(0.0, 0.0, PI * 0.5))
		for bz in [-0.14, 0.14]:
			_add_box(base, Vector3(0.10, 0.30, 0.08), Vector3(fx + sx * 0.14, ah, bz), dark)
	# --- horizontal axle along X
	_add_cyl(base, 0.085, 0.085, 2.0, 16, Vector3(0.0, ah, 0.0), steel, Vector3(0.0, 0.0, PI * 0.5))
	# --- rotating drum: bare core + two flanged side discs (steel with safety-yellow rim + radial ribs)
	_hose_reel_drum = _node(base, "ReelDrum", Vector3(0.0, ah, 0.0))
	var drum: Node3D = _hose_reel_drum
	_add_cyl(drum, HOSE_REEL_CORE_R, HOSE_REEL_CORE_R, HOSE_REEL_WIDTH, 24, Vector3.ZERO, dark, Vector3(0.0, 0.0, PI * 0.5))
	for sx2 in [-1.0, 1.0]:
		_add_cyl(drum, HOSE_REEL_FLANGE_R, HOSE_REEL_FLANGE_R, 0.075, 40, Vector3(sx2 * 0.635, 0.0, 0.0), steel, Vector3(0.0, 0.0, PI * 0.5))
		_add_torus(drum, HOSE_REEL_FLANGE_R - 0.06, HOSE_REEL_FLANGE_R + 0.03, Vector3(sx2 * 0.635, 0.0, 0.0), yellow, Vector3(0.0, 0.0, PI * 0.5), 36, 8)
		_add_cyl(drum, 0.24, 0.24, 0.11, 18, Vector3(sx2 * 0.70, 0.0, 0.0), gun, Vector3(0.0, 0.0, PI * 0.5))
		for bi in range(8):
			var ba: float = TAU * float(bi) / 8.0 + 0.39
			_add_cyl(drum, 0.045, 0.045, 0.06, 8, Vector3(sx2 * 0.70, cos(ba) * 0.86, sin(ba) * 0.86), dark, Vector3(0.0, 0.0, PI * 0.5))
		for ri in range(4):
			var ra: float = TAU * (float(ri) + 0.5) / 4.0 + 0.39
			_add_box(drum, Vector3(0.05, 0.70, 0.11), Vector3(sx2 * 0.69, cos(ra) * 0.64, sin(ra) * 0.64), dark, Vector3(ra, 0.0, 0.0))
	# --- coiled dark rubber hose wrapping the drum core (radius shrinks / grows dynamically)
	var coil_mesh := CylinderMesh.new()
	coil_mesh.top_radius = 1.0
	coil_mesh.bottom_radius = 1.0
	coil_mesh.height = 1.0
	coil_mesh.radial_segments = 32
	coil_mesh.rings = 1
	_hose_reel_coil_mi = MeshInstance3D.new()
	_hose_reel_coil_mi.name = "ReelHoseCoil"
	_hose_reel_coil_mi.mesh = coil_mesh
	_hose_reel_coil_mi.material_override = hose_m
	_hose_reel_coil_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_hose_reel_coil_mi.set_meta("no_shadow", true)
	_hose_reel_coil_mi.rotation = Vector3(0.0, 0.0, PI * 0.5)
	_hose_reel_coil_mi.scale = Vector3(_reel_coil_radius, HOSE_REEL_WIDTH - 0.02, _reel_coil_radius)
	drum.add_child(_hose_reel_coil_mi)
	# --- electric motor drive box on the +X frame (gearbox + ribbed blue motor + yellow control panel)
	_add_box(base, Vector3(0.42, 0.56, 0.66), Vector3(0.95, ah, -0.52), dark)
	_add_cyl(base, 0.21, 0.21, 0.52, 18, Vector3(0.95, ah, -1.02), blue, Vector3(PI * 0.5, 0.0, 0.0))
	for fi in range(5):
		_add_box(base, Vector3(0.50, 0.045, 0.04), Vector3(0.95, ah - 0.16 + float(fi) * 0.08, -1.02), gun)
	_add_box(base, Vector3(0.46, 0.14, 0.03), Vector3(0.95, ah + 0.16, -0.86), yellow)
	_add_box(base, Vector3(0.30, 0.22, 0.30), Vector3(0.95, ah + 0.42, -0.52), gun)
	_add_box(base, Vector3(0.34, 0.05, 0.34), Vector3(0.95, ah + 0.55, -0.52), yellow)
	# --- hose guide tray from under the drum to the pile-side fairlead feed exit
	_add_box(base, Vector3(1.34, 0.07, 0.60), Vector3(-0.52, 0.625, 0.0), gun, Vector3(0.0, 0.0, 0.06))
	for sz2 in [-1.0, 1.0]:
		_add_box(base, Vector3(1.34, 0.13, 0.06), Vector3(-0.52, 0.69, sz2 * 0.30), yellow, Vector3(0.0, 0.0, 0.06))
	# fairlead: support arms + guide roller at the feed exit (pile side)
	var ex_loc: Vector3 = HOSE_REEL_EXIT - HOSE_REEL_POS
	for sz3 in [-1.0, 1.0]:
		_add_box(base, Vector3(0.12, 0.10, 0.34), Vector3(ex_loc.x, ex_loc.y, sz3 * 0.26), steel)
		_add_box(base, Vector3(0.12, 0.36, 0.06), Vector3(ex_loc.x, ex_loc.y + 0.02, sz3 * 0.40), yellow)
		_add_box(base, Vector3(0.86, 0.10, 0.06), Vector3(ex_loc.x + 0.50, ex_loc.y - 0.04, sz3 * 0.36), gun, Vector3(0.0, 0.0, -0.16))
	_add_cyl(base, 0.11, 0.11, 0.36, 16, Vector3(ex_loc.x, ex_loc.y + 0.17, 0.0), steel, Vector3(PI * 0.5, 0.0, 0.0))
	# --- rigid steel connector pipe: +X drum hub -> straight up into the cyclone raw-chip intake flange
	var hub_w: Vector3 = HOSE_REEL_POS + Vector3(1.04, ah, 0.0)
	var top_w: Vector3 = Vector3(CYCLONE_POS.x - 3.38, 6.6, CYCLONE_POS.z)
	var pipe_h: float = hub_w.distance_to(top_w)
	var pipe_mid: Vector3 = (hub_w + top_w) * 0.5 - HOSE_REEL_POS
	var tilt_z: float = -atan2(top_w.x - hub_w.x, top_w.y - hub_w.y)
	_add_cyl(base, 0.17, 0.17, pipe_h, 20, pipe_mid, steel, Vector3(0.0, 0.0, tilt_z))
	_add_cyl(base, 0.25, 0.25, 0.30, 20, Vector3(0.98, ah, 0.0), gun, Vector3(0.0, 0.0, PI * 0.5))
	_add_cyl(base, 0.215, 0.215, 0.07, 20, hub_w.lerp(top_w, 0.33) - HOSE_REEL_POS, gun, Vector3(0.0, 0.0, tilt_z))
	_add_cyl(base, 0.215, 0.215, 0.07, 20, hub_w.lerp(top_w, 0.68) - HOSE_REEL_POS, gun, Vector3(0.0, 0.0, tilt_z))
	_add_sphere(base, 0.215, top_w - HOSE_REEL_POS, gun, 14)
	_add_cyl(base, 0.185, 0.185, 0.34, 18, top_w - HOSE_REEL_POS + Vector3(0.10, 0.0, 0.0), steel, Vector3(0.0, 0.0, PI * 0.5))


func _build_worker_avatar() -> void:
	# Third-person 3D industrial worker (`내 캐릭터 3D 작업자`): clean zero-rust hi-vis safety orange
	# vest with silver reflective stripes, yellow hard hat, dark charcoal work pants & steel-toe
	# boots, skin-toned head/neck and gloved arms holding the vacuum unit when 공기 흡입기 is equipped.
	# Lives on render layer 2 ONLY (`cctv_only`): every CCTV camera (cull_mask 2) sees the player
	# walking the 44 m woodchip mountain with the hose, while the first-person player camera
	# (cull_mask 1) never sees inside the avatar's own head or chest.
	var orange: Material = _painted(Color(0.96, 0.33, 0.04), 0.02, 0.52, 3.0, true, 0.6)
	var refl: Material = _painted(Color(0.88, 0.90, 0.86), 0.28, 0.26, 3.0, true, 0.5)
	var hat_y: Material = _painted(Color(0.96, 0.78, 0.08), 0.06, 0.30, 3.0, true, 0.5)
	var pants: Material = _painted(Color(0.085, 0.095, 0.115), 0.02, 0.80, 3.0, true, 0.6)
	var shirt: Material = _painted(Color(0.14, 0.17, 0.22), 0.02, 0.78, 3.0, true, 0.6)
	var skin: Material = _painted(Color(0.80, 0.57, 0.44), 0.0, 0.62, 3.0, true, 0.45)
	var glove: Material = _painted(Color(0.10, 0.11, 0.12), 0.0, 0.72, 3.0, true, 0.6)
	var boot: Material = _painted(Color(0.045, 0.045, 0.05), 0.02, 0.74, 3.0, true, 0.6)
	var toe: Material = _painted(Color(0.62, 0.65, 0.70), 0.72, 0.30, 3.0, true, 0.5)
	var dark: Material = _mat_painted_dark
	var darksteel: Material = _mat_steel_bare
	worker_avatar = _node(self, "WorkerAvatar")
	worker_avatar.set_meta("cctv_only", true)
	var root: Node3D = worker_avatar
	# --- pelvis + hi-vis safety orange vest torso with silver reflective stripes
	_add_box(root, Vector3(0.60, 0.30, 0.38), Vector3(0.0, 1.63, 0.0), pants)
	_add_box(root, Vector3(0.74, 0.90, 0.44), Vector3(0.0, 2.17, 0.0), orange)
	_add_box(root, Vector3(0.05, 0.88, 0.03), Vector3(0.0, 2.17, -0.222), shirt)
	_add_box(root, Vector3(0.05, 0.88, 0.03), Vector3(0.0, 2.17, 0.222), shirt)
	for sy in [1.95, 2.42]:
		_add_box(root, Vector3(0.755, 0.085, 0.455), Vector3(0.0, sy, 0.0), refl)
	for sx in [-0.20, 0.20]:
		_add_box(root, Vector3(0.095, 0.88, 0.455), Vector3(sx, 2.17, 0.0), refl)
	# --- neck + head + yellow hard hat
	_add_cyl(root, 0.105, 0.115, 0.16, 12, Vector3(0.0, 2.68, 0.0), skin)
	_add_sphere(root, 0.205, Vector3(0.0, 2.86, 0.0), skin, 14)
	var dome: MeshInstance3D = _add_sphere(root, 0.245, Vector3(0.0, 2.955, 0.0), hat_y, 16)
	dome.scale = Vector3(1.0, 0.74, 1.02)
	_add_cyl(root, 0.305, 0.31, 0.038, 20, Vector3(0.0, 2.935, 0.0), hat_y)
	_add_box(root, Vector3(0.30, 0.038, 0.20), Vector3(0.0, 2.93, -0.235), hat_y)
	_add_box(root, Vector3(0.07, 0.06, 0.36), Vector3(0.0, 3.14, 0.0), hat_y)
	# --- legs (pivot at the hip so they swing while walking) + steel-toe boots
	_wa_leg_l = _node(root, "WaLegL", Vector3(-0.20, 1.50, 0.0))
	_wa_leg_r = _node(root, "WaLegR", Vector3(0.20, 1.50, 0.0))
	for lg in [_wa_leg_l, _wa_leg_r]:
		var legn: Node3D = lg
		_add_box(legn, Vector3(0.30, 0.46, 0.32), Vector3(0.0, -0.22, 0.0), pants)
		_add_box(legn, Vector3(0.26, 0.66, 0.27), Vector3(0.0, -0.76, 0.0), pants)
		_add_box(legn, Vector3(0.27, 0.20, 0.29), Vector3(0.0, -0.52, -0.02), dark)
		_add_box(legn, Vector3(0.29, 0.20, 0.48), Vector3(0.0, -1.40, -0.07), boot)
		_add_box(legn, Vector3(0.29, 0.12, 0.16), Vector3(0.0, -1.44, -0.27), toe)
		_add_box(legn, Vector3(0.33, 0.055, 0.54), Vector3(0.0, -1.475, -0.07), boot)
	# --- arms: shoulder pivot -> elbow pivot -> forearm + gloved work hand (hi-vis short sleeve + skin)
	_wa_arm_l = _node(root, "WaArmL", Vector3(-0.47, 2.56, 0.0))
	_wa_arm_r = _node(root, "WaArmR", Vector3(0.47, 2.56, 0.0))
	var arm_defs: Array = [[_wa_arm_l, -1.0], [_wa_arm_r, 1.0]]
	for ad in arm_defs:
		var armn: Node3D = ad[0]
		var sgn: float = float(ad[1])
		_add_sphere(armn, 0.155, Vector3(0.0, -0.02, 0.0), orange, 10)
		_add_box(armn, Vector3(0.225, 0.32, 0.24), Vector3(0.0, -0.18, 0.0), orange)
		_add_box(armn, Vector3(0.17, 0.26, 0.18), Vector3(0.0, -0.44, 0.0), skin)
		var fore: Node3D = _node(armn, "Forearm", Vector3(0.0, -0.56, 0.0))
		_add_box(fore, Vector3(0.155, 0.42, 0.165), Vector3(0.0, -0.21, 0.0), skin)
		_add_box(fore, Vector3(0.20, 0.07, 0.215), Vector3(0.0, -0.42, 0.0), dark)
		_add_box(fore, Vector3(0.185, 0.20, 0.22), Vector3(0.0, -0.55, -0.02), glove)
		if sgn < 0.0:
			_wa_fore_l = fore
		else:
			_wa_fore_r = fore
	# --- handheld vacuum canister prop held in front when 공기 흡입기 (Air Vacuum) is equipped
	_wa_tool = _node(root, "WaVacUnit", Vector3(0.30, 2.04, -0.80))
	var vc: Node3D = _wa_tool
	_add_box(vc, Vector3(0.34, 0.30, 0.50), Vector3(0.0, 0.0, 0.05), dark)
	_add_cyl(vc, 0.145, 0.145, 0.46, 16, Vector3(0.0, 0.0, 0.05), dark, Vector3(PI * 0.5, 0.0, 0.0))
	_add_cyl(vc, 0.155, 0.155, 0.07, 16, Vector3(0.0, 0.0, 0.10), hat_y, Vector3(PI * 0.5, 0.0, 0.0))
	_add_cyl(vc, 0.085, 0.10, 0.42, 12, Vector3(0.0, -0.04, -0.42), darksteel, Vector3(PI * 0.5, 0.0, 0.0))
	_add_cyl(vc, 0.125, 0.075, 0.16, 14, Vector3(0.0, -0.04, -0.68), darksteel, Vector3(PI * 0.5, 0.0, 0.0))
	_wa_tool.visible = false


func _update_worker_avatar(dt: float, moving: bool, ground_y: float) -> void:
	if worker_avatar == null:
		return
	# position & heading follow the player exactly: (player.x, ground height, player.z) + yaw
	worker_avatar.position = Vector3(player_pos.x, ground_y, player_pos.z)
	worker_avatar.rotation.y = yaw
	if moving:
		_wa_walk_phase = fmod(_wa_walk_phase + dt * 8.4, TAU)
	var sw: float = sin(_wa_walk_phase) * (0.52 if moving else 0.0)
	if _wa_leg_l != null:
		_wa_leg_l.rotation.x = sw
	if _wa_leg_r != null:
		_wa_leg_r.rotation.x = -sw
	var vac_eq: bool = _manual_weapon_index() == 2 and not won
	if _wa_arm_l != null and _wa_arm_r != null and _wa_fore_l != null and _wa_fore_r != null:
		if vac_eq:
			# both gloved hands hold the vacuum canister and hose in front of the chest
			_wa_arm_l.rotation = Vector3(0.72, 0.0, 0.62)
			_wa_fore_l.rotation = Vector3(0.62, 0.0, -0.15)
			_wa_arm_r.rotation = Vector3(0.52, 0.0, -0.16)
			_wa_fore_r.rotation = Vector3(0.95, 0.0, 0.10)
		else:
			# relaxed arms swinging opposite the legs
			_wa_arm_l.rotation = Vector3(0.16 + sw * 0.45, 0.0, 0.08)
			_wa_fore_l.rotation = Vector3(0.32, 0.0, 0.0)
			_wa_arm_r.rotation = Vector3(0.16 - sw * 0.45, 0.0, -0.08)
			_wa_fore_r.rotation = Vector3(0.32, 0.0, 0.0)
	if _wa_tool != null:
		_wa_tool.visible = vac_eq


func _vac_hand_anchor_world() -> Vector3:
	# World-space position of the handheld vacuum unit's hose coupling: the viewmodel canister's
	# hose-outlet collar (tool-space HOSE_HAND_LOCAL) mapped through the viewmodel tool pivot and the
	# player camera (the viewmodel viewport shares the player camera's FOV/pose, so the world point
	# lands exactly on the visible coupling on screen).
	if vm_tool_pivot != null and cam != null:
		var tr: Transform3D = cam.global_transform * vm_tool_pivot.transform
		return tr * HOSE_HAND_LOCAL
	var cam_fwd: Vector3 = Vector3(-sin(yaw), 0.0, -cos(yaw))
	var cam_right: Vector3 = Vector3(cos(yaw), 0.0, -sin(yaw))
	return player_pos + cam_fwd * 1.15 + cam_right * 0.38 + Vector3(0.0, -0.42, 0.0)


func _hose_terrain_max(x: float, z: float, rad: float) -> float:
	# Highest terrain under the hose cross-section: the centre + 8 ring samples at the hose radius
	# + 4 diagonal samples at 0.7 radius. The hose centerline must stay >= this + radius + gap.
	var t: float = _get_height_at(x, z)
	for k in range(8):
		var ang: float = TAU * float(k) / 8.0
		t = maxf(t, _get_height_at(x + cos(ang) * rad, z + sin(ang) * rad))
	var d7: float = rad * 0.7 * 0.70710678
	for k2 in range(4):
		var sx: float = d7 if (k2 == 0 or k2 == 3) else -d7
		var sz: float = d7 if (k2 == 0 or k2 == 1) else -d7
		t = maxf(t, _get_height_at(x + sx, z + sz))
	return t


func _hose_floor_at(p: Vector3, rad: float, hand: Vector3) -> float:
	# Lower bound for a hose station centerline: resting EXACTLY on the chips/slab with only the real
	# hose radius (+ 2 cm contact gap) of clearance — never floating high, never penetrating.
	var terr: float = _hose_terrain_max(p.x, p.z, rad)
	var fl: float = terr + rad + HOSE_PILE_CLEAR
	if terr < 0.05:
		# flat concrete apron: keep clear of carriers (>= 4.05 m) except right around the worker
		var dh: float = Vector2(p.x - hand.x, p.z - hand.z).length()
		fl = maxf(fl, HOSE_APRON_MIN_Y * clampf((dh - 2.2) / 1.8, 0.0, 1.0))
	return fl


func _cr_vec(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, t: float) -> Vector3:
	var t2: float = t * t
	var t3: float = t2 * t
	return 0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3)


func _hose_curve_points(a: Vector3, b: Vector3, n: int) -> Array:
	# OVERHEAD CRANE DROP HOSE (trolley outlet `b` -> hand nozzle coupling `a`).
	# The hose hangs straight down from the trolley at the player's shoulder side (right + behind by
	# yaw), lands ON the woodchip surface / concrete slab just behind-right of the worker, turns
	# through a soft U (radius HOSE_U_RADIUS) resting on the surface, and rises into the rear of the
	# nozzle coupling — never in front of the camera at any yaw.
	#   * contact: construction bottom = local max terrain + hose radius + 2 cm (tight, zero poking)
	#   * smooth: the U is a true arc + Catmull-Rom rise, refined by a few light Laplacian passes
	#     with a floor re-clamp after every pass (no sharp V-kink above HOSE_KINK_MAX_DEG)
	#   * stations: 60 rings concentrated on the lower 3.4 m (0.2 m apart, smooth U) and spaced on
	#     the straight vertical drop above
	#   * arc length capped at HOSE_MAX_LEN (100 m); if longer the free end stops short.
	if not (is_finite(a.x) and is_finite(a.y) and is_finite(a.z)):
		a = Vector3(player_pos.x, player_pos.y, player_pos.z)
	if not (is_finite(b.x) and is_finite(b.y) and is_finite(b.z)):
		b = _hose_trolley_outlet_world()
	if n < 2:
		return [a, b]
	var cam_right := Vector3(cos(yaw), 0.0, -sin(yaw))
	var cam_back := Vector3(sin(yaw), 0.0, cos(yaw))
	var dense: Array = []
	# --- landing geometry: C = (b.x, floor, b.z); u = horizontal unit vector from C toward the hand
	var rad_land: float = 0.095
	var to_hand := Vector2(a.x - b.x, a.z - b.z)
	var hdist: float = to_hand.length()
	var u2: Vector2 = to_hand / maxf(0.001, hdist)
	# squeeze the U radius if the hand is unusually close to the drop line (never > half the distance)
	var r_u: float = minf(HOSE_U_RADIUS, maxf(0.22, hdist * 0.46))
	# resting height of the U = the HIGHEST surface under its 2r footprint (+ radius + 2 cm) so the hose
	# lies ON the highest point of the chips/slab it crosses and bridges small dips (never pokes through)
	var land_y: float = _hose_floor_at(Vector3(b.x, 0.0, b.z), rad_land, a)
	# the rise end of the U must stay below the hand coupling
	if land_y + r_u > a.y - 0.12:
		land_y = maxf(0.05, a.y - 0.12 - r_u)
	if hdist > 1.9:
		# FAR HAND (player beyond the crane rail limits -> the trolley cannot follow): the hose hangs from
		# the trolley in a sagging curve that arrives at the coupling, no ground contact (no U, no kink)
		var l_c: float = clampf(0.30 * (b.y - a.y), 3.0, 14.0)
		var ctl := Vector3(b.x, a.y + l_c, b.z)
		var n_b: int = 34
		for i_b in range(n_b + 1):
			var tb: float = float(i_b) / float(n_b)
			dense.append(b.lerp(ctl, tb).lerp(ctl.lerp(a, tb), tb))
	else:
		# --- 1) near-vertical drop from the trolley outlet down to the top of the U
		var y_top_u: float = land_y + r_u
		var drop_h: float = maxf(0.0, b.y - y_top_u)
		var n_v: int = maxi(2, int(ceil(drop_h / 0.25)))
		for i in range(n_v + 1):
			var tv: float = float(i) / float(n_v)
			dense.append(Vector3(b.x, b.y - drop_h * tv, b.z))
		# --- 2) U arc (180 deg): from (b.x, land_y + r_u) down to the surface at C + u*r_u and back up
		var n_u: int = 26
		for i in range(1, n_u + 1):
			var th: float = PI * float(i) / float(n_u)
			var adv: float = r_u * (1.0 - cos(th))
			var py: float = y_top_u - r_u * sin(th)
			dense.append(Vector3(b.x + u2.x * adv, py, b.z + u2.y * adv))
		# --- 3) rise from the U end into the nozzle rear coupling (Catmull-Rom, leading point on the arc)
		var e_end := Vector3(b.x + u2.x * (2.0 * r_u), y_top_u, b.z + u2.y * (2.0 * r_u))
		var th_lead: float = PI * 0.80
		var e_lead := Vector3(b.x + u2.x * r_u * (1.0 - cos(th_lead)), y_top_u - r_u * sin(th_lead), b.z + u2.y * r_u * (1.0 - cos(th_lead)))
		# rise from the U end: nearly straight up, arriving at the coupling from BELOW/BEHIND (no hook)
		var p_mid := a + cam_back * 0.11 + Vector3(0.0, -0.44, 0.0)
		var p_pre := a + cam_back * 0.045 + Vector3(0.0, -0.13, 0.0)
		var ctrl: Array = [e_lead, e_end, p_mid, p_pre, a, a + (a - p_pre)]
		for iv in range(3):
			var q0: Vector3 = ctrl[iv]
			var q1: Vector3 = ctrl[iv + 1]
			var q2: Vector3 = ctrl[iv + 2]
			var q3: Vector3 = ctrl[iv + 3]
			for s_i in range(1, 11):
				var tt: float = float(s_i) / 10.0
				dense.append(_cr_vec(q0, q1, q2, q3, tt))
	dense[dense.size() - 1] = a
	# --- 4) lower bound (floor) per dense station: local max terrain + local hose radius + 2 cm
	var m: int = dense.size()
	var floors := PackedFloat32Array()
	floors.resize(m)
	var rads := PackedFloat32Array()
	rads.resize(m)
	for i in range(m):
		var pi: Vector3 = dense[i]
		var rad_i: float = lerpf(HOSE_R_TANK, HOSE_R_HAND, clampf(float(i) / float(m - 1), 0.0, 1.0))
		rads[i] = rad_i
		floors[i] = _hose_floor_at(pi, rad_i, a)
	floors[0] = -1.0e9
	floors[m - 1] = -1.0e9
	# --- 5) obstacle relaxation (Y only): contact stations pinned ON the surface stay fixed while their
	#        free neighbours smooth out -> C1 curve that rests on the chips/slab without any V corner
	for _pass in range(4):
		for i in range(1, m - 1):
			var p0: Vector3 = dense[i - 1]
			var p1: Vector3 = dense[i]
			var p2: Vector3 = dense[i + 1]
			var sy: float = (p0.y + 2.0 * p1.y + p2.y) * 0.25
			dense[i] = Vector3(p1.x, maxf(sy, floors[i]), p1.z)
	dense[0] = b
	dense[m - 1] = a
	# --- 6) real arc length (+ truncate at HOSE_MAX_LEN measured from the trolley outlet)
	var cum: Array = [0.0]
	var full_len: float = 0.0
	for i in range(1, m):
		full_len += (dense[i] as Vector3).distance_to(dense[i - 1])
		cum.append(full_len)
	_hose_path_full_len = full_len
	var pts_src: Array = dense
	if full_len > HOSE_MAX_LEN + 0.0001:
		var kept: Array = []
		for i in range(0, m):
			if float(cum[i]) <= HOSE_MAX_LEN + 0.0001:
				kept.append(dense[i])
			else:
				if not kept.is_empty():
					var c0: float = float(cum[i - 1])
					var c1: float = float(cum[i])
					var tt0: float = 0.0
					if c1 > c0:
						tt0 = clampf((HOSE_MAX_LEN - c0) / (c1 - c0), 0.0, 1.0)
					kept.append((dense[i - 1] as Vector3).lerp(dense[i] as Vector3, tt0))
				break
		if kept.size() < 2:
			kept = [dense[0], dense[1]]
		pts_src = kept
	# --- 7) resample into exactly `n` stations: dense (0.2 m) on the lower HOSE_LOW_SPAN metres
	#        (the U + the rise into the nozzle), evenly spaced on the straight vertical drop above
	var scum: Array = [0.0]
	var slen: float = 0.0
	for i in range(1, pts_src.size()):
		slen += (pts_src[i] as Vector3).distance_to(pts_src[i - 1])
		scum.append(slen)
	var targets: Array = []
	# when the U is squeezed (hand close to the drop line) shorten the dense span with it so the
	# station spacing stays <= ~0.09 m -> per-station bend stays under HOSE_KINK_MAX_DEG
	var low_span: float = minf(minf(HOSE_LOW_SPAN, 2.0 * r_u + 1.9), slen * 0.6)
	var n_low: int = 30
	if slen < 4.0:
		low_span = slen
		n_low = n
	var n_up: int = n - n_low + 1
	for k in range(n):
		if k < n_up:
			targets.append((slen - low_span) * float(k) / float(maxi(1, n_up - 1)))
		else:
			targets.append(slen - low_span + low_span * float(k - (n_up - 1)) / float(maxi(1, n_low - 1)))
	var out: Array = []
	var seg: int = 0
	for k in range(n):
		var target: float = float(targets[k])
		while seg < pts_src.size() - 2 and float(scum[seg + 1]) < target:
			seg += 1
		var s0: float = float(scum[seg])
		var s1: float = float(scum[seg + 1])
		var tt2: float = 0.0
		if s1 > s0:
			tt2 = clampf((target - s0) / (s1 - s0), 0.0, 1.0)
		out.append((pts_src[seg] as Vector3).lerp(pts_src[seg + 1] as Vector3, tt2))
	out[0] = pts_src[0]
	out[n - 1] = pts_src[pts_src.size() - 1]
	# --- 8) final contact clamp on the resampled stations (chord sag guard) + very light re-smoothing
	var ofloor := PackedFloat32Array()
	ofloor.resize(n)
	for k in range(n):
		var pk: Vector3 = out[k]
		var rk: float = lerpf(HOSE_R_TANK, HOSE_R_HAND, float(k) / float(n - 1))
		ofloor[k] = _hose_floor_at(pk, rk, a)
	for k in range(1, n - 1):
		var q_d: Vector3 = out[k]
		out[k] = Vector3(q_d.x, maxf(q_d.y, ofloor[k]), q_d.z)
	# --- 9) obstacle relaxation on the lower span (U + rise): contact stations stay pinned on the
	#        surface, free neighbours smooth out -> no sharp V corner at the landing or the rise
	for _pass3 in range(12):
		for k in range(maxi(1, n_up - 3), n - 1):
			var r_a: Vector3 = out[k - 1]
			var r_b: Vector3 = out[k]
			var r_c: Vector3 = out[k + 1]
			var sm3: Vector3 = (r_a + 2.0 * r_b + r_c) * 0.25
			var fl_k: float = _hose_floor_at(Vector3(sm3.x, 0.0, sm3.z), lerpf(HOSE_R_TANK, HOSE_R_HAND, float(k) / float(n - 1)), a)
			ofloor[k] = fl_k
			out[k] = Vector3(sm3.x, maxf(sm3.y, fl_k), sm3.z)
	for k in range(1, n - 1):
		var q_e: Vector3 = out[k]
		out[k] = Vector3(q_e.x, maxf(q_e.y, ofloor[k]), q_e.z)
	out[0] = pts_src[0]
	out[n - 1] = pts_src[pts_src.size() - 1]
	return out


func _rebuild_tube_mesh(am: ArrayMesh, pts: Array, r0: float, r1: float, ribs: bool) -> void:
	# ONE continuous smooth circular tube ArrayMesh (rings x HOSE_RADIAL sides, 1 draw call).
	# Parallel-transport (Bishop) frame along the tangent -> zero twists, zero gaps.
	var rings: int = pts.size()
	if rings < 2 or am == null:
		return
	for i_chk in range(rings):
		var pp_chk: Vector3 = pts[i_chk]
		if not (is_finite(pp_chk.x) and is_finite(pp_chk.y) and is_finite(pp_chk.z)):
			return
	var sides: int = HOSE_RADIAL
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var idx := PackedInt32Array()
	verts.resize(rings * sides)
	norms.resize(rings * sides)
	uvs.resize(rings * sides)
	idx.resize((rings - 1) * sides * 6)
	var tans: Array = []
	for i in range(rings):
		var tg: Vector3
		if i == 0:
			tg = (pts[1] as Vector3) - (pts[0] as Vector3)
		elif i == rings - 1:
			tg = (pts[i] as Vector3) - (pts[i - 1] as Vector3)
		else:
			tg = (pts[i + 1] as Vector3) - (pts[i - 1] as Vector3)
		if tg.length() < 0.00001:
			tg = Vector3(0.0, 0.0, -1.0)
		tans.append(tg.normalized())
	var nrm: Vector3 = Vector3.UP.cross(tans[0] as Vector3)
	if nrm.length() < 0.01:
		nrm = Vector3.RIGHT.cross(tans[0] as Vector3)
	nrm = nrm.normalized()
	var arc: float = 0.0
	for i in range(rings):
		var p: Vector3 = pts[i]
		var tg2: Vector3 = tans[i]
		if i > 0:
			arc += p.distance_to(pts[i - 1])
			var proj: Vector3 = nrm - tg2 * nrm.dot(tg2)
			if proj.length() > 0.0001:
				nrm = proj.normalized()
			else:
				var alt: Vector3 = Vector3.UP.cross(tg2)
				if alt.length() < 0.01:
					alt = Vector3.RIGHT.cross(tg2)
				nrm = alt.normalized()
		var bn: Vector3 = tg2.cross(nrm).normalized()
		var t_rad: float = float(i) / float(rings - 1)
		var rad: float = lerpf(r0, r1, t_rad)
		if ribs:
			rad *= 1.0 + 0.055 * sin(float(i) * 2.4)   # subtle corrugation ribs baked into the single mesh
		for s_i in range(sides):
			var ang: float = TAU * float(s_i) / float(sides)
			var dir: Vector3 = nrm * cos(ang) + bn * sin(ang)
			var vi: int = i * sides + s_i
			verts[vi] = p + dir * rad
			norms[vi] = dir
			uvs[vi] = Vector2(float(s_i) / float(sides), arc * 0.65)
	var k: int = 0
	for i in range(rings - 1):
		for s_i in range(sides):
			var s_next: int = (s_i + 1) % sides
			var a_i: int = i * sides + s_i
			var b_i: int = i * sides + s_next
			var c_i: int = (i + 1) * sides + s_i
			var d_i: int = (i + 1) * sides + s_next
			idx[k] = a_i
			idx[k + 1] = b_i
			idx[k + 2] = c_i
			idx[k + 3] = b_i
			idx[k + 4] = d_i
			idx[k + 5] = c_i
			k += 6
	var arr: Array = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_INDEX] = idx
	am.clear_surfaces()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)


func _rebuild_hose_tube(pts: Array) -> void:
	_rebuild_tube_mesh(_hose_am, pts, HOSE_R_TANK, HOSE_R_HAND, true)


func _rebuild_festoon() -> void:
	if _festoon_am == null:
		return
	_festoon_pts = _festoon_polyline()
	_rebuild_tube_mesh(_festoon_am, _festoon_pts, 0.13, 0.13, false)
	_festoon_dirty = false
	_festoon_bx = _trolley_x
	_festoon_bz = _trolley_z


func _update_hose_reel() -> void:
	# Motorized hose reel winds / unwinds with the deployed hose length: walking farther away feeds
	# hose off the drum (drum spins forward: reel_angle += delta_len / drum_radius, coiled hose radius
	# shrinks) and walking closer winds it back in (drum spins backwards, coil grows thicker).
	var used: float = clampf(_hose_len, 0.0, HOSE_MAX_LEN)
	if not _reel_active:
		_reel_active = true
		_reel_prev_len = used
	var delta_len: float = used - _reel_prev_len
	if absf(delta_len) > 0.000001:
		var drum_r: float = maxf(HOSE_REEL_CORE_R, _reel_coil_radius)
		_reel_angle += delta_len / drum_r
		_reel_prev_len = used
	# constant-volume hose pack on the drum: remaining coiled length -> coil outer radius
	var coil_len: float = clampf(HOSE_MAX_LEN - used, 0.0, HOSE_MAX_LEN)
	var r2: float = HOSE_REEL_CORE_R * HOSE_REEL_CORE_R + coil_len * HOSE_REEL_COIL_D * HOSE_REEL_COIL_D / (4.0 * HOSE_REEL_WIDTH * HOSE_REEL_PACK)
	_reel_coil_radius = clampf(sqrt(maxf(0.0, r2)), HOSE_REEL_CORE_R, HOSE_REEL_FULL_R)
	if _hose_reel_drum != null:
		_hose_reel_drum.rotation.x = _reel_angle
	if _hose_reel_coil_mi != null:
		_hose_reel_coil_mi.scale = Vector3(_reel_coil_radius, HOSE_REEL_WIDTH - 0.02, _reel_coil_radius)


func _update_vacuum_system(dt: float) -> void:
	if _hose_warn_cd > 0.0:
		_hose_warn_cd -= dt
	if _spout_pour_t > 0.0:
		_spout_pour_t = maxf(0.0, _spout_pour_t - dt)
	var vac_on: bool = _manual_weapon_index() == 2 and not won
	if _hose_root != null:
		_hose_root.visible = vac_on
	if _festoon_mi != null:
		_festoon_mi.visible = vac_on
	if not vac_on:
		_vac_sucking = false
		_reel_active = false
		_spout_pour_t = 0.0
		if _spout_stream_mmi != null:
			_spout_stream_mmi.visible = false
		return
	# overhead crane trolley follows the player's XZ + shoulder offset (RIGHT + BEHIND by yaw) so the
	# drop hose always falls behind/beside the shoulder — NEVER in front of the camera at any yaw.
	var cam_right_c := Vector3(cos(yaw), 0.0, -sin(yaw))
	var cam_back_c := Vector3(sin(yaw), 0.0, cos(yaw))
	var tx_t: float = clampf(player_pos.x + cam_right_c.x * CRANE_TROLLEY_OFF_R + cam_back_c.x * CRANE_TROLLEY_OFF_B, CRANE_RAIL_X0 + 1.0, CRANE_RAIL_X1 - 1.0)
	var tz_t: float = clampf(player_pos.z + cam_right_c.z * CRANE_TROLLEY_OFF_R + cam_back_c.z * CRANE_TROLLEY_OFF_B, CRANE_RUNWAY_AZ + 1.25, CRANE_RUNWAY_BZ - 1.25)
	# camera guard: if the rail clamp pulled the trolley's drop line too close to the player (e.g.
	# standing at the north end of runway A facing diagonally), slide it sideways along the bridge
	# until the drop line is >= 1.35 m from the camera, so the hose can never hang in front of the
	# view at any yaw.
	var off_x2: float = tx_t - player_pos.x
	var off_z2: float = tz_t - player_pos.z
	var off_l2: float = sqrt(off_x2 * off_x2 + off_z2 * off_z2)
	if off_l2 < 1.35:
		var rem_x: float = sqrt(maxf(0.0, 1.35 * 1.35 - off_z2 * off_z2))
		var sxg: float = -1.0 if off_x2 < -0.05 else 1.0
		if absf(off_x2) <= 0.05 and absf(cam_right_c.x) > 0.1:
			sxg = signf(cam_right_c.x)
		tx_t = clampf(player_pos.x + sxg * maxf(absf(off_x2), rem_x), CRANE_RAIL_X0 + 1.0, CRANE_RAIL_X1 - 1.0)
	var kf: float = 1.0 - exp(-CRANE_TROLLEY_FOLLOW * dt)
	_trolley_x = lerpf(_trolley_x, tx_t, kf)
	_trolley_z = lerpf(_trolley_z, tz_t, kf)
	if _crane_bridge != null and is_instance_valid(_crane_bridge):
		_crane_bridge.position.x = _trolley_x
	if _crane_trolley != null and is_instance_valid(_crane_trolley):
		_crane_trolley.position.x = _trolley_x
		_crane_trolley.position.z = _trolley_z
	if _festoon_dirty or absf(_festoon_bx - _trolley_x) > 0.03 or absf(_festoon_bz - _trolley_z) > 0.03:
		_rebuild_festoon()
	# start: hose coupling behind the player's handheld vacuum nozzle (viewmodel -> world space)
	# end:   the overhead crane trolley outlet (y = 41.2, right/behind the shoulder)
	var a: Vector3 = _vac_hand_anchor_world()
	var b: Vector3 = _hose_trolley_outlet_world()
	_hose_anchor_a = a
	_hose_anchor_b = b
	# rebuild the drop curve / tube only when the hand anchor or trolley outlet moved (> 1.5 cm);
	# while standing still this keeps the frame budget free for the 60 fps target
	if _hose_pts.size() != HOSE_STATIONS or a.distance_squared_to(_hose_last_a) > 0.000225 or b.distance_squared_to(_hose_last_b) > 0.000225:
		_hose_last_a = a
		_hose_last_b = b
		_hose_pts = _hose_curve_points(a, b, HOSE_STATIONS)
		var full_len: float = _hose_path_full_len
		_hose_over = full_len > HOSE_MAX_LEN + 0.0001
		_hose_len = minf(full_len, HOSE_MAX_LEN)
		if _hose_over and _hose_warn_cd <= 0.0:
			_hose_warn_cd = 2.2
			_show_toast(_t("⚠️ 호스 길이 초과! (최대 %.0fm)" % HOSE_MAX_LEN, "⚠️ Hose length exceeded! (max %.0fm)" % HOSE_MAX_LEN), "")
		if _hose_am != null:
			_rebuild_hose_tube(_hose_pts)
		# motorized reel: drum rotation + coiled hose radius follow the deployed length
		_update_hose_reel()
	# --- spout drop stream: crisp opaque woodchip chunks falling from the cyclone bottom discharge
	#     spout into the parked carrier's open bed while the tank discharges into it (stops right
	#     after the transfer).
	var parked_under: bool = false
	if container_idx >= 2:
		parked_under = _carrier_at_cyclone() >= 0
	var suction_on: bool = (hold_dig or auto_on) and not _autonomous_dig_blocked() and not _hose_over
	_vac_sucking = (parked_under and suction_on) or _vac_transfer_amt > 0.0
	if _vac_transfer_amt > 0.03:
		_spout_pour_t = SPOUT_POUR_TIME
	var pouring: bool = _spout_pour_t > 0.0 or (parked_under and cyclone_buf > 0.01)
	if _spout_stream_mmi != null:
		_spout_stream_mmi.visible = pouring
		if pouring:
			var fall_len: float = 1.42
			if parked_under:
				var ci_u: int = _carrier_at_cyclone()
				if ci_u >= 0 and ci_u < shuttles.size():
					var sc_car: float = _carrier_scale()
					fall_len = clampf(CYCLONE_SPOUT_Y - 0.95 - 0.45 * sc_car, 0.8, 1.7)
			_spout_stream_pos.resize(_spout_parts.size())
			for ci in range(_spout_parts.size()):
				var pt: Dictionary = _spout_parts[ci]
				pt["p"] = fmod(float(pt["p"]) + dt * float(pt["spd"]) / maxf(0.5, fall_len), 1.0)
				var u: float = float(pt["p"])
				# cone: tight at the spout mouth, spreading slightly as it falls into the bed
				var spread: float = 0.16 + 0.30 * u
				var cx_s: float = CYCLONE_POS.x + float(pt["ox"]) * spread
				var cz_s: float = CYCLONE_POS.z + float(pt["oz"]) * spread
				var cy_s: float = CYCLONE_SPOUT_Y - 0.05 - u * fall_len
				var ang_a: float = float(pt["ph"]) + float(pt["spin"]) * model_t
				var ang_b: float = float(pt["ph"]) * 1.7 + float(pt["spin"]) * 0.6 * model_t
				var bs := Basis.from_euler(Vector3(ang_a, ang_b, ang_a * 0.7))
				var sc_p: float = float(pt["sc"]) * (1.0 - 0.25 * u)
				_spout_stream_pos[ci] = Vector3(cx_s, cy_s, cz_s)
				_spout_stream_mm.set_instance_transform(ci, Transform3D(bs.scaled(Vector3(sc_p, sc_p, sc_p)), Vector3(cx_s, cy_s, cz_s)))


func _update_machine_belt_visuals(mi: int, dt: float, belt_speed: float) -> void:
	# Per-lane conveyor visuals for machine `mi` (0/1/2): rubber belt UV scroll, trough idler rollers &
	# head/tail pulley drums, and the sculpted woodchip ridge segments riding the lane's OWN packet stream.
	# Direction proof (local mesh space): cn.look_at(exit) puts local -Z at the EXIT, so PlaneMesh UV
	# v = 0 at exit and v = 1 at intake. The shader computes UV' = UV * uv1_scale + uv1_offset, so a
	# growing uv1_offset.y moves every texel toward smaller v -> local -Z -> EXIT (intake -> truck).
	# The V-trough wings are PlaneMesh strips too (same UV sense), and rollers spin so their top surface
	# travels toward local -Z as well: belt rubber, chevrons, ridges, packets and rollers all move UP.
	if mi < 0 or mi >= conv_machines.size() or mi >= lanes.size():
		return
	var m: Dictionary = conv_machines[mi]
	var blen: float = float(m["length"])
	var surf: StandardMaterial3D = m["surface_mat"]
	var wing: StandardMaterial3D = m["wing_mat"]
	var rollers: Array = m["rollers"]
	var ln: Dictionary = lanes[mi]
	# --- 1) rubber belt scroll + spinning rollers / pulley drums (main incline + 90° head transfer chute)
	var hc: Dictionary = m.get("head_chute", {})
	if dt > 0.0 and belt_speed > 0.0:
		var off_v: Vector3 = surf.uv1_offset
		off_v.y += dt * belt_speed * 3.8
		surf.uv1_offset = off_v
		if wing != null:
			wing.uv1_offset = off_v
		var lin_speed: float = belt_speed * 0.40 * blen
		for rr in rollers:
			var rn: MeshInstance3D = rr["node"]
			rn.rotation.y += (lin_speed / maxf(0.02, float(rr["radius"]))) * dt
		# the short 90° head feeder belt scrolls & spins the same forward direction (intake -> snout -> bed)
		if not hc.is_empty():
			var csurf: StandardMaterial3D = hc["surface_mat"]
			var cwing: StandardMaterial3D = hc["wing_mat"]
			var coff: Vector3 = csurf.uv1_offset
			coff.y += dt * belt_speed * 3.8
			csurf.uv1_offset = coff
			if cwing != null:
				cwing.uv1_offset = coff
			var clin_speed: float = belt_speed * 0.40 * float(hc["length"])
			for rr2 in hc["rollers"]:
				var rn2: MeshInstance3D = rr2["node"]
				rn2.rotation.y += (clin_speed / maxf(0.02, float(rr2["radius"]))) * dt
	if not hc.is_empty():
		var cridge: MeshInstance3D = hc["ridge"]
		cridge.visible = belt_speed > 0.03
	# --- 2) woodchip ridge spans from THIS lane's pending tail + moving packets (kg-proportional length)
	var spans: Array = []
	for bp in ln["packets"]:
		var u: float = float(bp["u"])
		var h: float = _belt_span_half(float(bp["amt"]))
		spans.append(Vector3(maxf(0.0, u - h), minf(1.0, u + h), float(bp["amt"])))
	if float(ln["pending"]) > 0.0:
		var pend: float = float(ln["pending"])
		var plen: float = clampf(_belt_span_half(pend) * 1.4, 0.025, 0.28)
		spans.append(Vector3(0.0, plen, pend))
	spans.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.x < b.x)
	var merged: Array = []
	for s in spans:
		if merged.is_empty() or s.x > merged[merged.size() - 1].y + 0.025:
			merged.append(s)
		else:
			var mv: Vector3 = merged[merged.size() - 1]
			if s.y > mv.y:
				mv.y = s.y
			mv.z = float(mv.z) + float(s.z)
			merged[merged.size() - 1] = mv
	var segs: Array = m["segs"]
	var ridges: Array = m["ridges"]
	var lumps_arr: Array = m["lumps"]
	var keys: Array = m["keys"]
	var count: int = mini(MAX_BELT_SEGS, merged.size())
	for i in range(MAX_BELT_SEGS):
		var wrap: Node3D = segs[i]
		if i < count:
			var s2: Vector3 = merged[i]
			var seg_len: float = maxf(0.12, (float(s2.y) - float(s2.x)) * blen)
			var mid_u: float = (float(s2.x) + float(s2.y)) * 0.5
			var amt: float = float(s2.z)
			var h_scale: float = clampf(0.62 + 0.14 * sqrt(maxf(0.0, amt) / 400.0), 0.62, 1.20)
			var ridge: MeshInstance3D = ridges[i]
			var key: String = "%.1f_%.1f" % [seg_len, h_scale]
			if str(keys[i]) != key:
				keys[i] = key
				ridge.mesh = _build_ridge_mesh(snappedf(seg_len, 0.2), MOUND_W * (0.94 + 0.06 * h_scale), MOUND_H * h_scale)
			wrap.visible = true
			# local -Z points at the EXIT (u = 1), +Z is the intake (u = 0)
			wrap.position = Vector3(0.0, 0.186, blen * 0.5 - mid_u * blen)
			# scattered bumpy 3D chip lumps riding on top of the active ridge
			var lumps: Array = lumps_arr[i]
			for lp in lumps:
				var t: float = clampf(float(lp["t"]), 0.08, 0.92)
				var ux: float = clampf(float(lp["ux"]), -0.7, 0.7)
				var lprof: float = pow(maxf(0.0001, sin(t * PI)), 0.42)
				var ws: float = 0.80 + 0.20 * lprof
				var cprof: float = pow(maxf(0.0, cos(ux * PI * 0.5)), 0.72)
				var ln_m: MeshInstance3D = lp["node"]
				ln_m.position = Vector3(ux * 0.5 * MOUND_W * ws, MOUND_H * h_scale * lprof * cprof * 0.94 + 0.02, (t - 0.5) * seg_len)
		else:
			wrap.visible = false


# ---------------------------------------------------------------------------
#  PHOTOREAL 12-STAGE FX PIPELINE
#  4) AO grounding blobs | 5) HDRI sky energy | 7) SSR + ReflectionProbe + puddles
#  9) GPUParticles3D dust motes / chip bursts / chute puffs
#  11) Velocity-driven screen-space motion blur | 12) Procedural filmic LUT grade
# ---------------------------------------------------------------------------
func _make_radial_tex(inner: Color, outer: Color, size: int) -> GradientTexture2D:
	var g := Gradient.new()
	g.colors = PackedColorArray([inner, outer])
	g.offsets = PackedFloat32Array([0.0, 1.0])
	g.add_point(0.5, Color(inner.r, inner.g, inner.b, inner.a * 0.42))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = size
	t.height = size
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	return t


func _make_gradient(stops: Array) -> GradientTexture1D:
	var g := Gradient.new()
	var last_i: int = stops.size() - 1
	g.colors = PackedColorArray([stops[0][1], stops[last_i][1]])
	g.offsets = PackedFloat32Array([float(stops[0][0]), float(stops[last_i][0])])
	for i in range(1, last_i):
		g.add_point(float(stops[i][0]), stops[i][1])
	var t := GradientTexture1D.new()
	t.gradient = g
	return t


func _setup_fx_assets() -> void:
	_blob_tex = _make_radial_tex(Color(1.0, 1.0, 1.0, 1.0), Color(1.0, 1.0, 1.0, 0.0), 128)
	_soft_dot_tex = _make_radial_tex(Color(1.0, 1.0, 1.0, 1.0), Color(1.0, 1.0, 1.0, 0.0), 64)
	# NOTE: black oil-slick puddle discs were completely removed — the concrete slab is
	# kept crisp with the real CC0 concrete scan (no dark ovals on the floor).


func _blob_material(alpha: float) -> StandardMaterial3D:
	var key: String = "%.2f" % alpha
	if _blob_mats.has(key):
		return _blob_mats[key] as StandardMaterial3D
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = _blob_tex
	m.albedo_color = Color(0.0, 0.0, 0.0, alpha)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.render_priority = 1
	m.disable_receive_shadows = true
	_blob_mats[key] = m
	return m


func _add_blob(size: Vector2, pos: Vector3, alpha: float, rot_y: float = 0.0) -> MeshInstance3D:
	var mi := _add_blob_child(self, size, pos, alpha)
	mi.rotation.y = rot_y
	return mi


func _add_blob_child(parent: Node3D, size: Vector2, pos: Vector3, alpha: float) -> MeshInstance3D:
	var pm := PlaneMesh.new()
	pm.size = size
	var mi := MeshInstance3D.new()
	mi.name = "AOBlob"
	mi.mesh = pm
	mi.material_override = _blob_material(alpha)
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _setup_photoreal_fx() -> void:
	_setup_reflection_probe()
	_build_grounding_ao()
	_setup_gpu_particles()
	_setup_motion_blur()


func _setup_reflection_probe() -> void:
	# 5) + 7) ReflectionProbe baked once inside the warehouse (fast FPS)
	_refl_probe = ReflectionProbe.new()
	_refl_probe.name = "WarehouseReflectionProbe"
	_refl_probe.size = Vector3(W_X1 - W_X0, W_H, W_Z1 - W_Z0)
	_refl_probe.position = Vector3((W_X0 + W_X1) * 0.5, W_H * 0.5, (W_Z0 + W_Z1) * 0.5)
	_refl_probe.origin_offset = Vector3(0.0, -22.0, 6.0)
	_refl_probe.update_mode = ReflectionProbe.UPDATE_ONCE
	_refl_probe.interior = false
	_refl_probe.enable_shadows = true
	_refl_probe.box_projection = true
	_refl_probe.intensity = 1.0
	_refl_probe.max_distance = 160.0
	_refl_probe.ambient_mode = ReflectionProbe.AMBIENT_ENVIRONMENT
	add_child(_refl_probe)


func _build_grounding_ao() -> void:
	# 4) big soft contact-AO halo under the 27 m wide woodchip pile (grounds it on the slab; 152 x 100 m
	# ellipse footprint centred on PILE_CENTER (-6, 53.7) -> x -82..70, z 3.7..103.7, inside the floor)
	_add_blob(Vector2(152.0, 100.0), Vector3(PILE_CENTER.x, 0.019, PILE_CENTER.y), 0.36)


func _make_dust_mote_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = _soft_dot_tex
	m.albedo_color = Color(0.95, 0.88, 0.76, 1.0)
	m.disable_receive_shadows = true
	return m


func _build_chip_chunk_mesh(variant: int) -> ArrayMesh:
	# Irregular angular wood splinter: 4 tapered polygonal cross-sections along local X
	# (~0.15 m long x 0.032 m thick x 0.072 m wide) with flat-shaded facets, so it reads as a solid
	# opaque woodchip chunk tumbling through the air (never a flat billboard card).
	var rng := Rng32.new(9173 + variant * 131)
	var stations: Array = [
		{"x": -0.074, "w": 0.58 + rng.next() * 0.18, "t": 0.55 + rng.next() * 0.35, "tw": (rng.next() - 0.5) * 0.5},
		{"x": -0.018, "w": 0.95 + rng.next() * 0.12, "t": 0.9 + rng.next() * 0.25, "tw": (rng.next() - 0.5) * 0.35},
		{"x": 0.038, "w": 0.86 + rng.next() * 0.16, "t": 0.75 + rng.next() * 0.3, "tw": (rng.next() - 0.5) * 0.35},
		{"x": 0.076, "w": 0.42 + rng.next() * 0.22, "t": 0.42 + rng.next() * 0.3, "tw": (rng.next() - 0.5) * 0.5},
	]
	var ring_dirs: Array = [
		Vector2(0.0, 1.0), Vector2(0.82, 0.55), Vector2(0.62, -0.75), Vector2(-0.62, -0.75), Vector2(-0.82, 0.55),
	]
	var rings: Array = []
	for st in stations:
		var w: float = 0.036 * float(st["w"])
		var t: float = 0.016 * float(st["t"])
		var tw: float = float(st["tw"])
		var ctw: float = cos(tw)
		var stw: float = sin(tw)
		var ring: Array = []
		for rd in ring_dirs:
			var d: Vector2 = rd
			var z0: float = d.x * w * (0.9 + rng.next() * 0.2)
			var y0: float = d.y * t * (0.85 + rng.next() * 0.3)
			ring.append(Vector3(float(st["x"]), y0 * ctw - z0 * stw, y0 * stw + z0 * ctw))
		rings.append(ring)
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var ctr_all := Vector3.ZERO
	var vcount: int = 0
	for rr0 in rings:
		for v0 in rr0:
			ctr_all += v0
			vcount += 1
	ctr_all /= float(maxi(1, vcount))
	var add_tri := func(a: Vector3, b: Vector3, c: Vector3) -> void:
		var n: Vector3 = (b - a).cross(c - a)
		if n.length_squared() < 1e-12:
			return
		n = n.normalized()
		var fc: Vector3 = (a + b + c) / 3.0 - ctr_all
		if n.dot(fc) < 0.0:
			var tmp: Vector3 = b
			b = c
			c = tmp
			n = -n
		verts.append(a)
		verts.append(b)
		verts.append(c)
		norms.append(n)
		norms.append(n)
		norms.append(n)
	for si in range(rings.size() - 1):
		var ra: Array = rings[si]
		var rb: Array = rings[si + 1]
		var n_v: int = ra.size()
		for vi in range(n_v):
			var a0: Vector3 = ra[vi]
			var a1: Vector3 = ra[(vi + 1) % n_v]
			var b0: Vector3 = rb[vi]
			var b1: Vector3 = rb[(vi + 1) % n_v]
			add_tri.call(a0, b0, a1)
			add_tri.call(a1, b0, b1)
	for cap_i in [0, rings.size() - 1]:
		var rr: Array = rings[cap_i]
		var ctr := Vector3(0.0, 0.0, 0.0)
		for v in rr:
			ctr += v
		ctr /= float(rr.size())
		ctr.y = ctr_all.y * 0.0
		var nv: int = rr.size()
		for vi in range(nv):
			add_tri.call(ctr, rr[vi], rr[(vi + 1) % nv])
	var arr: Array = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return am


func _make_puff_material() -> StandardMaterial3D:
	# Subtle earthy warm wood-dust tan puffs — NO backlight glow (was blinding white) and NO
	# proximity fade erasure at the floor seam. Low alpha only, fading smoothly to 0.
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = _soft_dot_tex
	m.albedo_color = Color(0.46, 0.37, 0.28, 1.0)
	m.roughness = 1.0
	m.metallic = 0.0
	m.backlight_enabled = false
	m.proximity_fade_enabled = false
	m.disable_receive_shadows = true
	return m


func _make_flake_material() -> StandardMaterial3D:
	# TRUE opaque 3D woodchip chunk material: real CC0 WoodChips002 albedo + NormalGL + roughness,
	# TRANSPARENCY_DISABLED (no billboard sprite, no alpha fade — chunks shrink via scale_curve).
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
	m.albedo_texture = _woodchip_albedo
	m.albedo_color = Color(0.84, 0.78, 0.70, 1.0)
	m.roughness = 1.0
	m.roughness_texture = _woodchip_rough
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.metallic = 0.0
	m.metallic_specular = 0.3
	m.normal_enabled = true
	m.normal_texture = _woodchip_normal
	m.normal_scale = 1.35
	m.uv1_triplanar = true
	m.uv1_triplanar_sharpness = 8.0
	m.uv1_scale = Vector3(7.5, 7.5, 7.5)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m


func _make_slump_flake_material() -> StandardMaterial3D:
	# Opaque 3D woodchip chunks tumbling down an active slump slope (slope-slide GPUParticles3D pool)
	var m := _make_flake_material()
	m.albedo_color = Color(0.74, 0.63, 0.50, 1.0)
	m.roughness = 1.0
	return m


func _make_puff_node(nm: String, amount: int, lifetime: float, box: Vector3, pos: Vector3, dir: Vector3, spread: float, vel_min: float, vel_max: float, gravity: Vector3, sc_min: float, sc_max: float, tint: Color, alpha: float, one_shot: bool) -> GPUParticles3D:
	var ppm := ParticleProcessMaterial.new()
	ppm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	ppm.emission_box_extents = box
	ppm.direction = dir
	ppm.spread = spread
	ppm.initial_velocity_min = vel_min
	ppm.initial_velocity_max = vel_max
	ppm.gravity = gravity
	ppm.damping_min = 0.8
	ppm.damping_max = 2.0
	ppm.angle_min = -180.0
	ppm.angle_max = 180.0
	ppm.angular_velocity_min = -35.0
	ppm.angular_velocity_max = 35.0
	ppm.scale_min = sc_min
	ppm.scale_max = sc_max
	ppm.color_ramp = _make_gradient([[0.0, Color(tint.r, tint.g, tint.b, 0.0)], [0.12, Color(tint.r, tint.g, tint.b, alpha)], [0.55, Color(tint.r, tint.g, tint.b, alpha * 0.62)], [1.0, Color(tint.r, tint.g, tint.b, 0.0)]])
	var g := GPUParticles3D.new()
	g.name = nm
	g.amount = amount
	g.lifetime = lifetime
	g.one_shot = one_shot
	g.explosiveness = 0.9 if one_shot else 0.0
	g.randomness = 0.85
	g.fixed_fps = 30
	g.interpolate = true
	g.local_coords = false
	g.emitting = false
	g.process_material = ppm
	g.draw_pass_1 = _puff_quad
	g.position = pos
	g.visibility_aabb = AABB(Vector3(-18.0, -20.0, -18.0), Vector3(36.0, 34.0, 36.0))
	add_child(g)
	return g


func _setup_gpu_particles() -> void:
	# ---- 9a) Floating golden dust motes drifting across the warehouse air
	var mote_quad := QuadMesh.new()
	mote_quad.size = Vector2(0.06, 0.06)
	mote_quad.material = _make_dust_mote_material()
	var ppm := ParticleProcessMaterial.new()
	ppm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	ppm.emission_box_extents = Vector3(24.0, 9.0, 24.0)
	ppm.direction = Vector3(0.4, 0.15, 0.3)
	ppm.spread = 80.0
	ppm.initial_velocity_min = 0.06
	ppm.initial_velocity_max = 0.4
	ppm.gravity = Vector3(0.015, 0.01, 0.0)
	ppm.turbulence_enabled = true
	ppm.turbulence_noise_strength = 0.7
	ppm.turbulence_noise_scale = 2.6
	ppm.turbulence_noise_speed = Vector3(0.05, 0.035, 0.045)
	ppm.turbulence_influence_min = 0.03
	ppm.turbulence_influence_max = 0.13
	ppm.scale_min = 0.6
	ppm.scale_max = 1.9
	ppm.color_ramp = _make_gradient([[0.0, Color(0.95, 0.88, 0.72, 0.0)], [0.16, Color(0.95, 0.88, 0.72, 0.34)], [0.7, Color(0.95, 0.90, 0.78, 0.24)], [1.0, Color(0.95, 0.86, 0.70, 0.0)]])
	_gpu_motes = GPUParticles3D.new()
	_gpu_motes.name = "DustMotes"
	_gpu_motes.amount = 150
	_gpu_motes.lifetime = 16.0
	_gpu_motes.preprocess = 16.0
	_gpu_motes.randomness = 0.9
	_gpu_motes.fixed_fps = 30
	_gpu_motes.interpolate = true
	_gpu_motes.local_coords = false
	_gpu_motes.visibility_aabb = AABB(Vector3(-64.0, -44.0, -64.0), Vector3(128.0, 96.0, 128.0))
	_gpu_motes.process_material = ppm
	_gpu_motes.draw_pass_1 = mote_quad
	_gpu_motes.position = Vector3(player_pos.x, player_pos.y + 6.5, player_pos.z)
	add_child(_gpu_motes)

	# ---- Floor boundary collider: solid concrete slab (top face at y = 0.0) so digging & sliding
	#      woodchip chunks bounce and scatter on the floor instead of vanishing through it.
	_chip_col_box = GPUParticlesCollisionBox3D.new()
	_chip_col_box.name = "ChipFloorCollisionBox"
	_chip_col_box.size = Vector3(196.0, 1.0, W_Z1 - W_Z0)
	_chip_col_box.position = Vector3(2.0, -0.5, (W_Z0 + W_Z1) * 0.5)
	add_child(_chip_col_box)

	# ---- Opaque 3D woodchip chunk meshes + end-of-life shrink curve (scale -> 0 instead of alpha fade)
	_chip_scale_curve = CurveTexture.new()
	var sc_curve := Curve.new()
	sc_curve.add_point(Vector2(0.0, 1.0))
	sc_curve.add_point(Vector2(0.70, 1.0))
	sc_curve.add_point(Vector2(0.92, 0.45))
	sc_curve.add_point(Vector2(1.0, 0.0))
	_chip_scale_curve.curve = sc_curve
	var flake_mat: StandardMaterial3D = _make_flake_material()
	_chip_mesh_variants = []
	for vi in range(3):
		var cmesh: ArrayMesh = _build_chip_chunk_mesh(vi)
		cmesh.surface_set_material(0, flake_mat)
		_chip_mesh_variants.append(cmesh)
	_chip_mesh_slump = _build_chip_chunk_mesh(3)
	_chip_mesh_slump.surface_set_material(0, _make_slump_flake_material())

	# ---- 9b) dig impact bursts: TRUE opaque 3D woodchip chunks + small subtle sawdust puffs
	_gpu_dig_pool = []
	for i in range(4):
		var fppm := ParticleProcessMaterial.new()
		fppm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
		fppm.emission_sphere_radius = 0.22
		fppm.direction = Vector3(0.0, 1.0, 0.0)
		fppm.spread = 78.0
		fppm.initial_velocity_min = 1.6
		fppm.initial_velocity_max = 5.8
		fppm.gravity = Vector3(0.0, -13.5, 0.0)
		fppm.damping_min = 0.5
		fppm.damping_max = 1.6
		fppm.angle_min = -180.0
		fppm.angle_max = 180.0
		fppm.angular_velocity_min = -520.0
		fppm.angular_velocity_max = 520.0
		fppm.scale_min = 0.6
		fppm.scale_max = 1.55
		fppm.scale_curve = _chip_scale_curve
		fppm.collision_mode = ParticleProcessMaterial.COLLISION_RIGID
		fppm.collision_friction = 0.65
		fppm.collision_bounce = 0.22
		fppm.collision_use_scale = true
		var fg := GPUParticles3D.new()
		fg.name = "DigChipBurst%d" % i
		fg.amount = 30
		fg.lifetime = 1.05
		fg.one_shot = true
		fg.explosiveness = 0.94
		fg.randomness = 0.6
		fg.fixed_fps = 30
		fg.interpolate = true
		fg.local_coords = false
		fg.emitting = false
		fg.collision_base_size = 0.05
		fg.visibility_aabb = AABB(Vector3(-9.0, -9.0, -9.0), Vector3(18.0, 16.0, 18.0))
		fg.process_material = fppm
		fg.draw_pass_1 = _chip_mesh_variants[i % _chip_mesh_variants.size()]
		# vary the emitter tilt so each burst tumbles around a different 3D axis
		fg.rotation = Vector3(0.22 * float(i - 1), 0.8 * float(i), 0.17 * float(i) * float(i))
		add_child(fg)
		_gpu_dig_pool.append(fg)

	_puff_quad = QuadMesh.new()
	_puff_quad.size = Vector2(0.2, 0.2)
	_puff_quad.material = _make_puff_material()
	_gpu_dig_dust_pool = []
	for i in range(4):
		var dg := _make_puff_node("DigDustPuff%d" % i, 11, 1.0, Vector3(0.3, 0.18, 0.3), Vector3.ZERO, Vector3(0.0, 1.0, 0.0), 55.0, 0.35, 1.5, Vector3(0.0, 0.25, 0.0), 0.45, 1.05, Color(1.0, 1.0, 1.0), 0.26, true)
		_gpu_dig_dust_pool.append(dg)

	# ---- 9c) subtle falling wood-dust puff at the enlarged intake hopper (continuous)
	_gpu_hopper_puff = _make_puff_node("HopperDustPuff", 26, 1.8, Vector3(1.2, 0.30, 1.1), Vector3(BELT_INTAKE.x, 0.85 + 0.6, HOPPER_CENTER_Z - 0.2), Vector3(0.0, 1.0, 0.0), 34.0, 0.25, 1.05, Vector3(0.0, 0.18, 0.0), 0.5, 1.35, Color(1.0, 1.0, 1.0), 0.20, false)

	# ---- 9d) truck loading bed dust puffs when woodchips pour from each lane's own conveyor head
	_gpu_lane_puffs = []
	for li in range(3):
		var lhc: Dictionary = conv_machines[li].get("head_chute", {})
		var lm_exit: Vector3 = lhc["end_pos"] if not lhc.is_empty() else conv_machines[li]["exit"]
		var bd_p: Dictionary = _bed_dims_for_tier(truck_idx)
		var sc_p: float = float(_cur_truck()["scale"])
		var sp_z: float = _lane_road_z(li)
		var sy0: float = (float(bd_p["base"]) + 0.4) * sc_p + 0.4
		var lp := _make_puff_node("LaneDustPuff%d" % li, 20, 1.25, Vector3(0.85, 0.2, 0.5 * float(bd_p["w"]) * sc_p), Vector3(lm_exit.x, sy0, sp_z), Vector3(0.0, -0.35, 0.0), 26.0, 0.3, 1.1, Vector3(0.0, -1.6, 0.0), 0.5, 1.4, Color(1.0, 1.0, 1.0), 0.18, false)
		_gpu_lane_puffs.append(lp)

	# ---- 9e) slope-slide woodchip tumbling pool (opaque 3D chunks + floor collision)
	_gpu_slump_pool = []
	for i in range(6):
		var sppm := ParticleProcessMaterial.new()
		sppm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		sppm.emission_box_extents = Vector3(0.55, 0.08, 0.55)
		sppm.direction = Vector3(1.0, -1.0, 0.0)
		sppm.spread = 30.0
		sppm.initial_velocity_min = 1.0
		sppm.initial_velocity_max = 2.6
		sppm.gravity = Vector3(0.0, -8.5, 0.0)
		sppm.damping_min = 0.3
		sppm.damping_max = 0.9
		sppm.angle_min = -180.0
		sppm.angle_max = 180.0
		sppm.angular_velocity_min = -320.0
		sppm.angular_velocity_max = 320.0
		sppm.scale_min = 0.55
		sppm.scale_max = 1.35
		sppm.scale_curve = _chip_scale_curve
		sppm.collision_mode = ParticleProcessMaterial.COLLISION_RIGID
		sppm.collision_friction = 0.65
		sppm.collision_bounce = 0.22
		sppm.collision_use_scale = true
		var sg := GPUParticles3D.new()
		sg.name = "SlumpSlideChips%d" % i
		sg.amount = 26
		sg.lifetime = 1.45
		sg.one_shot = true
		sg.explosiveness = 0.55
		sg.randomness = 0.75
		sg.fixed_fps = 30
		sg.interpolate = true
		sg.local_coords = false
		sg.emitting = false
		sg.collision_base_size = 0.05
		sg.visibility_aabb = AABB(Vector3(-12.0, -12.0, -12.0), Vector3(24.0, 24.0, 24.0))
		sg.process_material = sppm
		sg.draw_pass_1 = _chip_mesh_slump
		sg.rotation = Vector3(0.18 * float(i - 2), 0.65 * float(i), 0.14 * float(i))
		add_child(sg)
		_gpu_slump_pool.append(sg)
	_gpu_slump_dust_pool = []
	for i in range(4):
		var sd := _make_puff_node("SlumpDustPuff%d" % i, 9, 0.85, Vector3(0.5, 0.12, 0.5), Vector3.ZERO, Vector3(1.0, 0.2, 0.0), 38.0, 0.25, 0.9, Vector3(0.0, 0.05, 0.0), 0.42, 1.0, Color(1.0, 1.0, 1.0), 0.22, true)
		_gpu_slump_dust_pool.append(sd)


func _fire_gpu_dig_burst(x: float, y: float, z: float, _fiery: bool) -> void:
	if _gpu_burst_cd > 0.0:
		return
	_gpu_burst_cd = 0.07
	if _gpu_dig_pool.size() > 0:
		var g: GPUParticles3D = _gpu_dig_pool[_gpu_dig_idx % _gpu_dig_pool.size()]
		g.position = Vector3(x, y + 0.08, z)
		g.emitting = true
		g.restart()
	if _gpu_dig_dust_pool.size() > 0:
		var d: GPUParticles3D = _gpu_dig_dust_pool[_gpu_dig_idx % _gpu_dig_dust_pool.size()]
		d.position = Vector3(x, y + 0.14, z)
		d.emitting = true
		d.restart()
	_gpu_dig_idx += 1


func _set_lane_puff(li: int, on: bool) -> void:
	if li < 0 or li >= _gpu_lane_puffs.size():
		return
	var p: GPUParticles3D = _gpu_lane_puffs[li]
	if p.emitting != on:
		p.emitting = on


func _emit_slump_fx(pos: Vector3, downhill: Vector3, strength: float) -> void:
	# Pooled one-shot slope-slide burst: brown woodchip chunks + a light sawdust puff tumbling
	# down the actual downhill grid direction. Rate-limited by the 0.18 s cooldown.
	if _slump_fx_cd > 0.0 or _gpu_slump_pool.is_empty():
		return
	_slump_fx_cd = 0.18
	_slump_fx_count += 1
	var dir: Vector3 = downhill.normalized()
	if dir.length() < 0.001:
		dir = Vector3(1.0, -1.0, 0.0).normalized()
	var g: GPUParticles3D = _gpu_slump_pool[_gpu_slump_idx % _gpu_slump_pool.size()]
	g.position = pos
	var ppm: ParticleProcessMaterial = g.process_material as ParticleProcessMaterial
	if ppm != null:
		ppm.direction = dir
		ppm.initial_velocity_min = 0.9 + 0.6 * strength
		ppm.initial_velocity_max = 1.8 + 1.8 * strength
	g.emitting = true
	g.restart()
	if not _gpu_slump_dust_pool.is_empty():
		var d: GPUParticles3D = _gpu_slump_dust_pool[_gpu_slump_idx % _gpu_slump_dust_pool.size()]
		d.position = pos + Vector3(0.0, 0.10, 0.0)
		var dppm: ParticleProcessMaterial = d.process_material as ParticleProcessMaterial
		if dppm != null:
			dppm.direction = (dir + Vector3(0.0, 0.35, 0.0)).normalized()
		d.emitting = true
		d.restart()
	_gpu_slump_idx += 1


func _update_atmosphere_fx(dt: float) -> void:
	if _gpu_burst_cd > 0.0:
		_gpu_burst_cd = maxf(0.0, _gpu_burst_cd - dt)
	if _slump_fx_cd > 0.0:
		_slump_fx_cd = maxf(0.0, _slump_fx_cd - dt)
	if _gpu_motes != null:
		_gpu_motes.position = Vector3(player_pos.x, player_pos.y + 6.5, player_pos.z)
	if _gpu_hopper_puff != null:
		var hb_pouring: bool = false
		for hi in _active_hopper_machines():
			if float(lanes[hi]["pending"]) > 0.0 or (lanes[hi]["packets"] as Array).size() > 0 or float(lanes[hi]["kick"]) > 0.05:
				hb_pouring = true
		if haul_bot_remaining > 0.0:
			hb_pouring = true
		if _gpu_hopper_puff.emitting != hb_pouring:
			_gpu_hopper_puff.emitting = hb_pouring


func _setup_motion_blur() -> void:
	# 11) lightweight screen-space motion blur: CanvasLayer 1 sits above the 3D world + viewmodel
	# (layer 0) but below the HUD (layer 2), so UI and a standing view stay razor sharp.
	_mb_layer = CanvasLayer.new()
	_mb_layer.name = "MotionBlurLayer"
	_mb_layer.layer = 1
	add_child(_mb_layer)
	_mb_rect = ColorRect.new()
	_mb_rect.name = "MotionBlurRect"
	_mb_rect.color = Color(1.0, 1.0, 1.0, 1.0)
	_mb_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mb_rect.material = ShaderMaterial.new()
	_mb_layer.add_child(_mb_rect)
	_mb_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_mb_mat = _mb_rect.material as ShaderMaterial
	_mb_mat.shader = load("res://scripts/motion_blur.gdshader")
	_mb_mat.set_shader_parameter("strength", 0.0)
	_mb_mat.set_shader_parameter("dir", Vector2.ZERO)
	_mb_mat.set_shader_parameter("radial", 0.0)
	_mb_mat.set_shader_parameter("aspect", 1.777778)
	_prev_yaw = yaw
	_prev_pitch = pitch


func _update_motion_blur(dt: float, moving: bool) -> void:
	if _mb_mat == null:
		return
	var safe_dt: float = maxf(dt, 0.0005)
	var dyaw: float = yaw - _prev_yaw
	var dpitch: float = pitch - _prev_pitch
	_prev_yaw = yaw
	_prev_pitch = pitch
	var ang: Vector2 = Vector2(dyaw, -dpitch) / safe_dt
	var turn_mag: float = ang.length()
	var target: float = 0.0
	var t_dir: Vector2 = Vector2.ZERO
	var t_radial: float = 0.0
	# 1) camera turn blur (only on fast flicks, 0 when still)
	if turn_mag > 0.5:
		var ts: float = clampf((turn_mag - 0.5) / 8.5, 0.0, 1.0) * 0.5
		target = maxf(target, ts)
		t_radial = maxf(t_radial, 0.45)
		t_dir += ang / maxf(turn_mag, 0.001) * clampf(turn_mag / 9.0, 0.25, 1.0)
	# 2) bulldozer dash burst (radial speed blur) + light walking sway
	if charge_timer > 0.0:
		target = maxf(target, 0.95)
		t_radial = 1.0
	elif moving:
		target = maxf(target, 0.15)
		t_radial = maxf(t_radial, 0.32)
	# 3) dig-swing directional pulse
	var sw: float = sin(clampf(swing_anim, 0.0, 1.0) * PI)
	if swing_anim > 0.02:
		target = maxf(target, sw * 0.3)
		t_dir += Vector2(1.0, 0.3) * (sw * 0.75)
	_mb_strength += (target - _mb_strength) * (1.0 - exp(-(20.0 if target > _mb_strength else 8.0) * safe_dt))
	if _mb_strength < 0.004 and target <= 0.0:
		_mb_strength = 0.0
	if t_dir.length() > 0.001:
		t_dir = t_dir.normalized() * minf(1.6, t_dir.length())
		_mb_dir = _mb_dir.lerp(t_dir, 1.0 - exp(-16.0 * safe_dt))
	else:
		_mb_dir = _mb_dir.lerp(Vector2.ZERO, 1.0 - exp(-9.0 * safe_dt))
	var rad_target: float = t_radial if target > 0.0 else 0.0
	_mb_radial += (rad_target - _mb_radial) * (1.0 - exp(-14.0 * safe_dt))
	var vsz: Vector2 = get_viewport().get_visible_rect().size
	var asp: float = vsz.x / maxf(vsz.y, 1.0)
	_mb_mat.set_shader_parameter("strength", _mb_strength)
	_mb_mat.set_shader_parameter("dir", _mb_dir)
	_mb_mat.set_shader_parameter("radial", _mb_radial)
	_mb_mat.set_shader_parameter("aspect", asp)


func _build_grade_lut(lut_size: int) -> ImageTexture3D:
	# 12) procedural 32^3 filmic color-correction LUT (warm amber highlights, cool industrial shadows)
	var images: Array[Image] = []
	var last: float = float(lut_size - 1)
	for bi in range(lut_size):
		var img := Image.create_empty(lut_size, lut_size, false, Image.FORMAT_RGBA8)
		for gi in range(lut_size):
			for ri in range(lut_size):
				img.set_pixel(ri, gi, _grade_lut_color(Color(float(ri) / last, float(gi) / last, float(bi) / last)))
		images.append(img)
	var tex := ImageTexture3D.new()
	tex.create(Image.FORMAT_RGBA8, lut_size, lut_size, lut_size, false, images)
	return tex


func _grade_lut_color(c: Color) -> Color:
	var l: float = clampf(c.r * 0.2126 + c.g * 0.7152 + c.b * 0.0722, 0.0, 1.0)
	var hi: float = smoothstep(0.52, 1.0, l)
	var sh: float = 1.0 - smoothstep(0.0, 0.42, l)
	# warm-neutral highlights, cool steel-blue shadows (reduced colour cast)
	var r: float = c.r + hi * 0.02 - sh * 0.012
	var g: float = c.g + hi * 0.012 + sh * 0.003
	var b: float = c.b - hi * 0.012 + sh * 0.022
	# gentle filmic S-curve (slightly lifted blacks, softly rolled highlights) around a 0.5 pivot
	r = (r - 0.5) * 1.032 + 0.5 + 0.004
	g = (g - 0.5) * 1.032 + 0.5 + 0.004
	b = (b - 0.5) * 1.032 + 0.5 + 0.006
	return Color(clampf(r, 0.0, 1.0), clampf(g, 0.0, 1.0), clampf(b, 0.0, 1.0), 1.0)
