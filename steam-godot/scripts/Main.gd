extends Node3D

# One Billion Sand Grains: The Lost Clip — Godot 4.3 Forward+ Steam Build
const TOTAL_GRAINS: float = 1_000_000_000.0
const M_SIZE: float = 68.0
const M_SEG: int = 96
const PIT_POS := Vector3(63.0, 0.0, 16.0)
const PIT_SIZE: float = 22.0
const PIT_DEPTH: float = 6.0
const INTAKE_POS := Vector3(29.0, 0.85, 16.0)
const EXIT_POS := Vector3(53.0, 9.6, 16.0)

const CONTAINERS := [
	{"name": "바케스", "en": "Bucket", "cap": 500, "cost": 0},
	{"name": "구루마", "en": "Wheelbarrow", "cap": 10000, "cost": 35},
	{"name": "미니 캐리어", "en": "Mini Carrier", "cap": 1000000, "cost": 180},
]
const TOOLS := [
	{"name": "핀셋", "en": "Tweezers", "g": 1, "rad": 0.55, "dep": 0.012, "reach": 3.8, "cost": 0},
	{"name": "숟가락", "en": "Spoon", "g": 10, "rad": 0.72, "dep": 0.025, "reach": 4.2, "cost": 8},
	{"name": "모종삽", "en": "Trowel", "g": 50, "rad": 0.95, "dep": 0.045, "reach": 4.6, "cost": 22},
	{"name": "그냥 삽", "en": "Shovel", "g": 100, "rad": 1.25, "dep": 0.075, "reach": 5.0, "cost": 55},
	{"name": "대형 각삽", "en": "Flat Spade", "g": 500, "rad": 1.75, "dep": 0.13, "reach": 5.6, "cost": 140},
	{"name": "공기 송풍기", "en": "Air Blower", "g": 3000, "rad": 2.4, "dep": 0.22, "reach": 6.8, "cost": 320},
	{"name": "미니 굴삭기", "en": "Mini Excavator", "g": 25000, "rad": 3.4, "dep": 0.42, "reach": 8.0, "cost": 680},
]

var grains_removed: float = 0.0
var pit_arrived: float = 0.0
var carried_sand: float = 0.0
var poured_total: float = 0.0
var money: int = 0
var container_idx: int = 0
var tool_idx: int = 0
var lang_en: bool = false

var heights := PackedFloat32Array()
var sand_mesh_inst: MeshInstance3D
var sand_mat: StandardMaterial3D
var dump_fill: MeshInstance3D
var dump_cone: MeshInstance3D
var player: CharacterBody3D
var cam: Camera3D
var yaw: float = 0.0
var pitch: float = 0.12
var dig_cd: float = 0.0

var hud_label: Label
var carry_label: Label
var hint_label: Label
var belt_packets: Array = []
var conv_node: Node3D
var belt_len: float = 25.0

func _ready() -> void:
	_setup_environment()
	_setup_lights()
	_setup_warehouse()
	_setup_pit()
	_setup_conveyor_and_cctv()
	_setup_sand_mountain()
	_setup_player()
	_setup_hud()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _setup_environment() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var smat := PanoramaSkyMaterial.new()
	smat.panorama = load("res://textures/site-sky.jpg")
	sky.sky_material = smat
	env.sky = sky
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.12
	env.ssao_enabled = true
	env.ssao_radius = 1.8
	env.ssao_intensity = 2.2
	env.sdfgi_enabled = true
	env.sdfgi_use_occlusion = true
	env.glow_enabled = true
	env.glow_intensity = 0.25
	env.fog_enabled = true
	env.fog_density = 0.0022
	env.fog_light_color = Color(0.68, 0.74, 0.80)
	we.environment = env
	add_child(we)

func _setup_lights() -> void:
	var sun := DirectionalLight3D.new()
	sun.light_color = Color(1.0, 0.94, 0.84)
	sun.light_energy = 2.1
	sun.shadow_enabled = true
	sun.rotation_degrees = Vector3(-42, 38, 0)
	add_child(sun)

func _make_box(sz: Vector3, pos: Vector3, mat: Material, parent: Node = self) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi

func _setup_warehouse() -> void:
	var conc_mat := StandardMaterial3D.new()
	conc_mat.albedo_texture = load("res://textures/concrete_albedo.png")
	conc_mat.uv1_scale = Vector3(12, 12, 1)
	conc_mat.roughness = 0.92

	# Concrete floor with carved 22x22m pit hole using 4 slabs around (63,16)
	_make_box(Vector3(101, 0.4, 98), Vector3(1.5, -0.2, 0), conc_mat)      # West of pit (x: -49..52)
	_make_box(Vector3(8, 0.4, 98), Vector3(78, -0.2, 0), conc_mat)         # East of pit (x: 74..82)
	_make_box(Vector3(22, 0.4, 54), Vector3(63, -0.2, -22), conc_mat)      # North of pit (z: -49..5)
	_make_box(Vector3(22, 0.4, 22), Vector3(63, -0.2, 38), conc_mat)       # South of pit (z: 27..49)

	var wall_low := StandardMaterial3D.new()
	wall_low.albedo_color = Color(0.52, 0.54, 0.56)
	wall_low.roughness = 0.94
	var wall_up := StandardMaterial3D.new()
	wall_up.albedo_color = Color(0.28, 0.33, 0.40)
	wall_up.metallic = 0.42
	wall_up.roughness = 0.65
	var beam_mat := StandardMaterial3D.new()
	beam_mat.albedo_color = Color(0.18, 0.22, 0.28)
	beam_mat.metallic = 0.78
	beam_mat.roughness = 0.36
	var frame_mat := StandardMaterial3D.new()
	frame_mat.albedo_color = Color(0.95, 0.66, 0.08)
	frame_mat.roughness = 0.45

	# North, South, West walls
	for w in [[Vector3(96, 5.5, 0.8), Vector3(0, 2.75, -48)], [Vector3(96, 20.5, 0.8), Vector3(0, 15.75, -48)],
		[Vector3(96, 5.5, 0.8), Vector3(0, 2.75, 48)], [Vector3(96, 20.5, 0.8), Vector3(0, 15.75, 48)],
		[Vector3(0.8, 5.5, 96), Vector3(-48, 2.75, 0)], [Vector3(0.8, 20.5, 96), Vector3(-48, 15.75, 0)]]:
		_make_box(w[0], w[1], wall_low if w[0].y < 10 else wall_up)

	# East wall split around conveyor portal at z=16 (width 8.4m, height 10.8m)
	_make_box(Vector3(0.8, 26, 59.8), Vector3(48, 13, -18.1), wall_up)
	_make_box(Vector3(0.8, 26, 27.8), Vector3(48, 13, 34.1), wall_up)
	_make_box(Vector3(0.8, 15.2, 8.8), Vector3(48, 18.4, 16), wall_up)
	_make_box(Vector3(1.2, 10.8, 0.65), Vector3(48, 5.4, 11.8), frame_mat)
	_make_box(Vector3(1.2, 10.8, 0.65), Vector3(48, 5.4, 20.2), frame_mat)
	_make_box(Vector3(1.2, 0.75, 9.1), Vector3(48, 10.8, 16), frame_mat)

	# Ceiling + steel roof trusses + glowing high-bay LED fixtures
	var led_mat := StandardMaterial3D.new()
	led_mat.albedo_color = Color(1, 1, 1)
	led_mat.emission_enabled = true
	led_mat.emission = Color(0.95, 0.98, 1.0)
	led_mat.emission_energy_multiplier = 3.2
	_make_box(Vector3(96, 0.5, 96), Vector3(0, 26.25, 0), beam_mat)
	for z in [-32, -16, 0, 16, 32]:
		_make_box(Vector3(96, 1.0, 0.8), Vector3(0, 25.2, z), beam_mat)
		for lx in [-24, 0, 24]:
			_make_box(Vector3(5.2, 0.25, 1.4), Vector3(lx, 24.6, z), led_mat)

func _setup_pit() -> void:
	var dark_wall := StandardMaterial3D.new()
	dark_wall.albedo_color = Color(0.06, 0.09, 0.14)
	dark_wall.roughness = 0.96
	var dark_floor := StandardMaterial3D.new()
	dark_floor.albedo_color = Color(0.04, 0.07, 0.12)
	dark_floor.roughness = 0.98

	_make_box(Vector3(PIT_SIZE, 0.4, PIT_SIZE), PIT_POS + Vector3(0, -PIT_DEPTH - 0.2, 0), dark_floor)
	_make_box(Vector3(PIT_SIZE, PIT_DEPTH, 0.5), PIT_POS + Vector3(0, -PIT_DEPTH / 2, -PIT_SIZE / 2), dark_wall)
	_make_box(Vector3(PIT_SIZE, PIT_DEPTH, 0.5), PIT_POS + Vector3(0, -PIT_DEPTH / 2, PIT_SIZE / 2), dark_wall)
	_make_box(Vector3(0.5, PIT_DEPTH, PIT_SIZE), PIT_POS + Vector3(-PIT_SIZE / 2, -PIT_DEPTH / 2, 0), dark_wall)
	_make_box(Vector3(0.5, PIT_DEPTH, PIT_SIZE), PIT_POS + Vector3(PIT_SIZE / 2, -PIT_DEPTH / 2, 0), dark_wall)

	var sm := StandardMaterial3D.new()
	sm.albedo_texture = load("res://textures/sand_albedo.png")
	sm.normal_enabled = true
	sm.normal_texture = load("res://textures/sand_normal.png")
	sm.roughness_texture = load("res://textures/sand_roughness.png")
	sm.uv1_scale = Vector3(8, 8, 1)

	dump_fill = _make_box(Vector3(PIT_SIZE - 0.4, 0.1, PIT_SIZE - 0.4), PIT_POS + Vector3(0, -PIT_DEPTH + 0.08, 0), sm)
	dump_fill.visible = false
	dump_cone = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.2
	cm.bottom_radius = 7.5
	cm.height = 4.8
	dump_cone.mesh = cm
	dump_cone.material_override = sm
	dump_cone.position = PIT_POS + Vector3(-2.0, -PIT_DEPTH, 0)
	dump_cone.visible = false
	add_child(dump_cone)

func _setup_conveyor_and_cctv() -> void:
	var vec := EXIT_POS - INTAKE_POS
	belt_len = vec.length()
	conv_node = Node3D.new()
	conv_node.position = (INTAKE_POS + EXIT_POS) * 0.5
	conv_node.look_at(EXIT_POS, Vector3.UP)
	add_child(conv_node)

	var steel := StandardMaterial3D.new()
	steel.albedo_color = Color(0.22, 0.27, 0.34)
	steel.metallic = 0.75
	steel.roughness = 0.35
	var rubber := StandardMaterial3D.new()
	rubber.albedo_color = Color(0.11, 0.12, 0.14)
	rubber.roughness = 0.88
	var yellow := StandardMaterial3D.new()
	yellow.albedo_color = Color(0.95, 0.70, 0.08)
	yellow.roughness = 0.45

	_make_box(Vector3(2.05, 0.32, belt_len), Vector3.ZERO, steel, conv_node)
	_make_box(Vector3(1.56, 0.06, belt_len), Vector3(0, 0.18, 0), rubber, conv_node)
	_make_box(Vector3(0.15, 0.50, belt_len), Vector3(-0.92, 0.28, 0), yellow, conv_node)
	_make_box(Vector3(0.15, 0.50, belt_len), Vector3(0.92, 0.28, 0), yellow, conv_node)

	# Hopper at intake
	_make_box(Vector3(3.2, 1.3, 3.2), Vector3(INTAKE_POS.x, 0.85, INTAKE_POS.z), yellow)

	# Upright 1440x1080 Live SubViewport CCTV Monitor facing straight -X toward player!
	var vp := SubViewport.new()
	vp.size = Vector2i(1440, 1080)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)

	var pit_cam := Camera3D.new()
	pit_cam.fov = 46.0
	pit_cam.position = Vector3(57.5, 29.0, 26.0)
	pit_cam.look_at(Vector3(62.5, -2.5, 16.0), Vector3.UP)
	vp.add_child(pit_cam)

	var cctv := Node3D.new()
	cctv.position = Vector3(INTAKE_POS.x + 0.5, 0, INTAKE_POS.z + 3.0)
	cctv.rotation = Vector3(0, -PI * 0.5, 0)
	add_child(cctv)
	_make_box(Vector3(0.32, 4.1, 0.32), Vector3(0, 2.05, 0), steel, cctv)
	_make_box(Vector3(4.80, 3.60, 0.30), Vector3(0, 3.95, 0), steel, cctv)
	var scr := MeshInstance3D.new()
	var pm := QuadMesh.new()
	pm.size = Vector2(4.42, 3.31)
	scr.mesh = pm
	var smat := StandardMaterial3D.new()
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.albedo_texture = vp.get_texture()
	scr.material_override = smat
	scr.position = Vector3(0, 3.95, 0.17)
	cctv.add_child(scr)

func _setup_sand_mountain() -> void:
	sand_mat = StandardMaterial3D.new()
	sand_mat.albedo_texture = load("res://textures/sand_albedo.png")
	sand_mat.normal_enabled = true
	sand_mat.normal_texture = load("res://textures/sand_normal.png")
	sand_mat.normal_scale = 1.15
	sand_mat.roughness_texture = load("res://textures/sand_roughness.png")
	sand_mat.uv1_scale = Vector3(22, 22, 1)

	heights.resize((M_SEG + 1) * (M_SEG + 1))
	for gz in range(M_SEG + 1):
		for gx in range(M_SEG + 1):
			var x := -M_SIZE * 0.5 + (float(gx) / M_SEG) * M_SIZE
			var z := -M_SIZE * 0.5 + (float(gz) / M_SEG) * M_SIZE
			var d := Vector2(x * 0.9, (z + 2.0) * 1.05).length()
			var core := maxf(0.0, 1.0 - d / 31.5)
			var h := pow(core, 1.38) * 22.0
			if h > 0.05:
				h += (sin(x * 0.24 + z * 0.12) * 0.55 + cos(z * 0.28 - x * 0.16) * 0.45) * minf(1.0, core * 1.8)
			heights[gz * (M_SEG + 1) + gx] = -0.35 if h <= 0.04 else h

	sand_mesh_inst = MeshInstance3D.new()
	sand_mesh_inst.material_override = sand_mat
	add_child(sand_mesh_inst)
	_rebuild_sand_mesh()

func _rebuild_sand_mesh() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stride := M_SEG + 1
	for gz in range(M_SEG):
		for gx in range(M_SEG):
			var x0 := -M_SIZE * 0.5 + (float(gx) / M_SEG) * M_SIZE
			var x1 := -M_SIZE * 0.5 + (float(gx + 1) / M_SEG) * M_SIZE
			var z0 := -M_SIZE * 0.5 + (float(gz) / M_SEG) * M_SIZE
			var z1 := -M_SIZE * 0.5 + (float(gz + 1) / M_SEG) * M_SIZE
			var v00 := Vector3(x0, heights[gz * stride + gx], z0)
			var v10 := Vector3(x1, heights[gz * stride + gx + 1], z0)
			var v01 := Vector3(x0, heights[(gz + 1) * stride + gx], z1)
			var v11 := Vector3(x1, heights[(gz + 1) * stride + gx + 1], z1)
			var u0 := float(gx) / M_SEG
			var u1 := float(gx + 1) / M_SEG
			var w0 := float(gz) / M_SEG
			var w1 := float(gz + 1) / M_SEG
			st.set_uv(Vector2(u0, w0)); st.add_vertex(v00)
			st.set_uv(Vector2(u1, w0)); st.add_vertex(v10)
			st.set_uv(Vector2(u0, w1)); st.add_vertex(v01)
			st.set_uv(Vector2(u1, w0)); st.add_vertex(v10)
			st.set_uv(Vector2(u1, w1)); st.add_vertex(v11)
			st.set_uv(Vector2(u0, w1)); st.add_vertex(v01)
	st.generate_normals()
	sand_mesh_inst.mesh = st.commit()

func _get_height_at(x: float, z: float) -> float:
	if absf(x) > M_SIZE * 0.5 or absf(z) > M_SIZE * 0.5:
		return 0.0
	var fx := clampf((x + M_SIZE * 0.5) / M_SIZE * M_SEG, 0.0, float(M_SEG) - 0.001)
	var fz := clampf((z + M_SIZE * 0.5) / M_SIZE * M_SEG, 0.0, float(M_SEG) - 0.001)
	var x0 := int(fx)
	var z0 := int(fz)
	var tx := fx - x0
	var tz := fz - z0
	var stride := M_SEG + 1
	var h00 := maxf(0.0, heights[z0 * stride + x0])
	var h10 := maxf(0.0, heights[z0 * stride + x0 + 1])
	var h01 := maxf(0.0, heights[(z0 + 1) * stride + x0])
	var h11 := maxf(0.0, heights[(z0 + 1) * stride + x0 + 1])
	return lerpf(lerpf(h00, h10, tx), lerpf(h01, h11, tx), tz)

func _setup_player() -> void:
	player = CharacterBody3D.new()
	player.position = Vector3(0, 2.3, 32.5)
	add_child(player)
	cam = Camera3D.new()
	cam.fov = 66.0
	player.add_child(cam)

func _setup_hud() -> void:
	var cl := CanvasLayer.new()
	add_child(cl)
	hud_label = Label.new()
	hud_label.position = Vector2(24, 20)
	hud_label.add_theme_font_size_override("font_size", 28)
	cl.add_child(hud_label)
	carry_label = Label.new()
	carry_label.position = Vector2(24, 62)
	carry_label.add_theme_font_size_override("font_size", 22)
	cl.add_child(carry_label)
	hint_label = Label.new()
	hint_label.position = Vector2(24, 1020)
	hint_label.add_theme_font_size_override("font_size", 18)
	hint_label.text = "WASD: Move | Click/Hold: Dig | E: Pour at Hopper | ESC: Mouse"
	cl.add_child(hint_label)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= event.relative.x * 0.0028
		pitch = clampf(pitch - event.relative.y * 0.0028, -1.25, 1.25)
	elif event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
		elif event.keycode == KEY_E:
			_try_pour()

func _try_pour() -> void:
	if carried_sand <= 0:
		return
	var dist := Vector2(player.position.x - INTAKE_POS.x, player.position.z - INTAKE_POS.z).length()
	if dist > 6.5:
		return
	var amt := carried_sand
	carried_sand = 0.0
	var prev_earned := int(floor(poured_total / 1000.0))
	poured_total += amt
	var now_earned := int(floor(poured_total / 1000.0))
	money += max(0, now_earned - prev_earned)
	pit_arrived = minf(TOTAL_GRAINS, pit_arrived + amt)
	_sync_dump_pit()

func _sync_dump_pit() -> void:
	var frac := clampf(pit_arrived / TOTAL_GRAINS, 0.0, 1.0)
	if frac <= 0.0:
		dump_fill.visible = false
		dump_cone.visible = false
		return
	var fill_frac := maxf(0.0, (frac - 0.01) / 0.99)
	dump_fill.visible = frac > 0.01
	dump_fill.position.y = -PIT_DEPTH + 0.08 + fill_frac * (PIT_DEPTH - 0.08)
	var sc := maxf(0.06, pow(frac, 0.45))
	dump_cone.visible = true
	dump_cone.scale = Vector3(sc, sc * 0.9, sc)
	dump_cone.position.y = -PIT_DEPTH + 0.04 + (fill_frac * (PIT_DEPTH - 0.08) if dump_fill.visible else 0.0) + (4.8 * sc * 0.9) * 0.5

func _process(delta: float) -> void:
	var mv := Vector3.ZERO
	if Input.is_key_pressed(KEY_W): mv.z -= 1
	if Input.is_key_pressed(KEY_S): mv.z += 1
	if Input.is_key_pressed(KEY_A): mv.x -= 1
	if Input.is_key_pressed(KEY_D): mv.x += 1
	if mv.length_squared() > 0:
		mv = mv.normalized().rotated(Vector3.UP, yaw) * 9.0 * delta
		player.position.x = clampf(player.position.x + mv.x, -45.0, 45.0)
		player.position.z = clampf(player.position.z + mv.z, -45.0, 45.0)
	var target_y := _get_height_at(player.position.x, player.position.z) + 2.3
	player.position.y = lerpf(player.position.y, target_y, 1.0 - exp(-14.0 * delta))
	cam.rotation = Vector3(pitch, yaw, 0)

	dig_cd -= delta
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and dig_cd <= 0.0:
		dig_cd = 0.16
		var t: Dictionary = TOOLS[tool_idx]
		var cap: float = float(CONTAINERS[container_idx]["cap"])
		if carried_sand < cap:
			var g := float(t["g"])
			grains_removed = minf(TOTAL_GRAINS, grains_removed + g)
			carried_sand = minf(cap, carried_sand + g)

	hud_label.text = "%s grains | $%d" % [str(int(TOTAL_GRAINS - grains_removed)), money]
	carry_label.text = "%s %d / %d" % [CONTAINERS[container_idx]["en"], int(carried_sand), int(CONTAINERS[container_idx]["cap"])]
