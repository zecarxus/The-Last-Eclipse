extends Node3D
## RenderProbe r2 - isolated 3D rendering diagnostic for Godot 4.4.1
## (Compatibility renderer, Android ARM64).
##
## PURPOSE
## Decide whether a flat-grey 3D view comes from the Android renderer/export
## configuration or from the actual game scene.
##
## HOW IT WORKS
## Stages 0-8 are small synthetic scenes. Each stage adds exactly ONE rendering
## feature to the previous one, so the first stage that breaks on the device
## names the feature that breaks. Stage 9 loads the REAL res://scenes/main.tscn,
## unmodified, inside this probe and offers reversible runtime toggles.
##
## The clear colour is forced to hot magenta so "the engine drew nothing"
## (magenta, or the engine's grey) can be told apart from "the scene painted
## something grey". A thin red/green/blue strip is drawn with the 2D canvas at
## the left edge: if you can see the strip, this probe is running and 2D works.
##
## HONESTY RULES
## - Every number on screen is measured at runtime. Nothing is pre-filled.
## - OK / BAD marks are entered by the person looking at the device.
## - "SHOULD SEE" text is an expectation, not a result.
## - No existing project file is modified. The only file written is
##   the report at REPORT_PATH.

const CLEAR_PROBE := Color(1.0, 0.0, 1.0)
const REAL_SCENE_PATH := "res://scenes/main.tscn"
const REPORT_PATH := "user://render_probe_report.txt"
const PROBE_CAMERA_POSITION := Vector3(0.0, 3.5, 10.0)
const PROBE_CAMERA_TARGET := Vector3(0.0, 1.0, -2.0)
const STAGE_WINDING := 8
const STAGE_REAL := 9
const BALL_VERDICT_SECONDS := 2.5
const BALL_FALL_THRESHOLD_Y := -1.0
const PATCH_CENTERS := [-10.5, -3.5, 3.5, 10.5]
const PATCH_NAMES := [
	"1 RED    project order, cull ON",
	"2 GREEN  reversed order",
	"3 BLUE   project order, cull OFF",
	"4 YELLOW project order, backface_collision ON"
]

const STAGES: Array = [
	{
		"title": "0 / 9  RASTER - unshaded, no environment, no light",
		"see": "HOT-MAGENTA background. Black/white checker floor. Red, green, blue cubes left to right. An orange cube spinning on the left. A red/green/blue strip along the left screen edge (2D). No lights, sky or fog are involved. The readout line 'framebuffer ...' lists measured pixel colours: #FF00FF = the probe's clear colour reached the screen; #4D4D4D = Godot's default clear grey.",
		"fail": "Strip visible but only magenta in 3D: the 3D pass draws no geometry (camera, viewport, driver or export). Strip visible, 3D area GREY instead of magenta: the clear-colour override is not applied on this device; judge by whether the shapes appear. No strip at all: this probe is not what is on screen. Cubes but no floor: face-culling problem in the floor mesh."
	},
	{
		"title": "1 / 9  LIT - adds DirectionalLight3D (still no WorldEnvironment)",
		"see": "Same shapes, now shaded. Faces toward the sun are lit; faces away should be dark because there is no ambient light yet (exact darkness not verified). Magenta background.",
		"fail": "Everything black or missing although stage 0 worked: the lit shader path fails on this GPU/driver."
	},
	{
		"title": "2 / 9  ENV COLOUR - adds WorldEnvironment, solid sky-blue background, ambient colour",
		"see": "Solid SKY-BLUE background (no magenta). Faces away from the sun are now readable thanks to ambient light.",
		"fail": "Still magenta: the WorldEnvironment background is not being applied. Geometry vanished: the environment/ambient path breaks rendering."
	},
	{
		"title": "3 / 9  SKY - background switches to ProceduralSkyMaterial (default bright colours)",
		"see": "Blue gradient sky with a lighter horizon band. Geometry unchanged.",
		"fail": "Magenta, grey or black where the sky should be (while stage 2 was fine): the sky path fails on this device. The game uses BG_SKY."
	},
	{
		"title": "4 / 9  FOG - adds fog using the exact values from main.gd",
		"see": "Tall white pillars recede into the distance and fade toward dark blue. Near objects are unchanged.",
		"fail": "Whole image turns uniformly dark or grey compared with stage 3: fog is mis-rendered on this device. (Fog is documented as supported by the Compatibility renderer.)"
	},
	{
		"title": "5 / 9  TONEMAP - adds Filmic tonemapping as in main.gd",
		"see": "Slightly more contrast / less saturation than stage 4. Everything remains clearly visible.",
		"fail": "Image becomes washed out, black or flat grey compared with stage 4: the tonemap path is suspect. (Tonemapping is documented as supported by the Compatibility renderer.)"
	},
	{
		"title": "6 / 9  SHADOWS - adds directional-light shadows",
		"see": "Cubes and pillars cast shadows on the floor. Nothing else changes.",
		"fail": "Blank, black or grey screen, flicker or a crash only now: the directional shadow pass fails on this GPU."
	},
	{
		"title": "7 / 9  PROJECT-EXACT ENVIRONMENT - main.gd sky, fog, ambient, sun, tonemap, shadows on BRIGHT test geometry",
		"see": "Dark night-blue sky, bright test objects visible but dim and bluish, distant pillars fading to navy. Values were compared line by line with main.gd _build_environment().",
		"fail": "If THIS looks fine but the real game is grey, the renderer is fine and the fault is in the game scene. If this alone is grey/black, the game's environment values are the problem."
	},
	{
		"title": "8 / 9  WINDING + COLLISION - four terrain patches, same bumpy 6x6 grid",
		"see": "Left to right: RED post = project vertex order, cull ON. GREEN = reversed order. BLUE = project order, cull OFF. YELLOW = project order, backface_collision ON. Sky background, no fog. A white ball drops on each. Expected with the current material settings: RED and YELLOW patches are invisible (back-face culled); GREEN and BLUE are visible. Expected ball results IF one-sided collision is right: RED falls, GREEN holds, BLUE falls (visual culling does not change collision), YELLOW holds (backface_collision is enabled). The YELLOW ball can look like it is floating because its collision surface is present while its visual surface is culled.",
		"fail": "These are expectations under a hypothesis, not results. If RED is visible, or all four look alike, the winding hypothesis is wrong. If the RED ball holds, the one-sided-collision hypothesis is wrong."
	},
	{
		"title": "9 / 9  REAL GAME inside the probe (res://scenes/main.tscn, unmodified)",
		"see": "The actual game under a magenta clear colour. The probe's own camera, sun and environment are removed first; the readout counts cameras/environments/suns in the tree (source reading predicts 1/1/1). MAGENTA = nothing drawn in 3D / environment not applied. GREY = something in the scene paints grey. Flip ONE toggle at a time.",
		"fail": "A toggle that makes the world appear identifies the culprit. Player Y far below terrain Y = fell through the ground. Android Back pauses the game (its own handler); the game's Restart reloads THIS probe, not the game."
	}
]

# [flag key, button label, default]. Defaults reproduce the game as shipped,
# except the clear colour (magenta, so engine-clear is distinguishable).
const REAL_TOGGLES: Array = [
	["magenta", "Clear magenta", true],
	["fog", "Fog", true],
	["tonemap", "Filmic", true],
	["sky", "Sky", true],
	["shadows", "Shadows", true],
	["cull", "Terrain backface cull", true],
	["bright", "Brighten", false],
	["freeze", "Freeze player", false]
]

var stage: int = 0
var camera: Camera3D
var stage_root: Node3D
var real_holder: Node3D
var real_scene: Node = null
var real_error: String = ""
var real_mesh_count: int = 0
var real_flags: Dictionary = {}
var real_originals: Dictionary = {}
var real_buttons: Dictionary = {}
var real_terrain_mats: Array[BaseMaterial3D] = []
var real_cull_originals: Array[int] = []
var spinner: MeshInstance3D = null
var balls: Array[RigidBody3D] = []
var ball_verdicts: Array[String] = []
var ball_min_y: Array[float] = []
var results: Dictionary = {}
var project_clear: Color = Color(0.3, 0.3, 0.3)
var system_info_text: String = ""
var last_readout: String = ""
var toast_text: String = ""
var toast_until_msec: int = 0
var stage_started_msec: int = 0
var elapsed: float = 0.0
var readout_clock: float = 0.0
var pixel_clock: float = 99.0
var pixel_line: String = ""
var frames: int = 0

var top_panel: PanelContainer
var title_label: Label
var see_label: Label
var readout_label: Label
var toggle_row: HFlowContainer

func _ready() -> void:
	# Keep running (and keep the UI responsive) even if the game pauses the tree.
	process_mode = Node.PROCESS_MODE_ALWAYS
	var configured: Variant = ProjectSettings.get_setting("rendering/environment/defaults/default_clear_color", Color(0.3, 0.3, 0.3))
	if configured is Color:
		project_clear = configured
	RenderingServer.set_default_clear_color(CLEAR_PROBE)

	camera = Camera3D.new()
	camera.name = "ProbeCamera"
	camera.fov = 70.0
	camera.near = 0.05
	camera.far = 400.0
	camera.transform = Transform3D(Basis.looking_at(PROBE_CAMERA_TARGET - PROBE_CAMERA_POSITION, Vector3.UP), PROBE_CAMERA_POSITION)

	real_holder = Node3D.new()
	real_holder.name = "RealGameHolder"
	add_child(real_holder)

	_build_ui()
	system_info_text = _collect_system_info()
	print("[RenderProbe r2] ---- system info ----")
	for info_line in system_info_text.split("\n"):
		print(info_line)
	_set_stage(0)

func _exit_tree() -> void:
	# Never leave the magenta override behind (e.g. when the game's Restart reloads this scene).
	RenderingServer.set_default_clear_color(project_clear)
	if is_instance_valid(camera) and camera.get_parent() == null:
		camera.queue_free()

func _process(delta: float) -> void:
	frames += 1
	elapsed += delta
	if spinner != null and is_instance_valid(spinner):
		spinner.rotate_y(delta * 1.6)
		spinner.rotate_x(delta * 0.7)
	if stage == STAGE_WINDING:
		_update_ball_verdicts()
	pixel_clock += delta
	if pixel_clock >= 1.5:
		pixel_clock = 0.0
		pixel_line = _sample_framebuffer()
	readout_clock += delta
	if readout_clock >= 0.5:
		readout_clock = 0.0
		_refresh_readout()

# ---------------------------------------------------------------- UI

func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.0, 0.0, 0.0, 0.80)
	style.content_margin_left = 14.0
	style.content_margin_right = 14.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 8.0
	return style

func _make_label(font_size: int, color: Color, wrap: bool) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if wrap:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label

func _make_button(label_text: String, min_width: float, handler: Callable) -> Button:
	var button := Button.new()
	button.text = label_text
	button.custom_minimum_size = Vector2(min_width, 64.0)
	button.add_theme_font_size_override("font_size", 20)
	button.pressed.connect(handler)
	return button

func _build_ui() -> void:
	# 2D reference strip: proves the probe is running and the 2D canvas works.
	var strip_layer := CanvasLayer.new()
	strip_layer.name = "Probe2DReference"
	strip_layer.layer = 99
	add_child(strip_layer)
	var strip_colors: Array[Color] = [Color(1.0, 0.0, 0.0), Color(0.0, 1.0, 0.0), Color(0.0, 0.3, 1.0)]
	for i in range(3):
		var bar := ColorRect.new()
		bar.color = strip_colors[i]
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.anchor_left = 0.0
		bar.anchor_right = 0.0
		bar.anchor_top = float(i) / 3.0
		bar.anchor_bottom = float(i + 1) / 3.0
		bar.offset_left = 0.0
		bar.offset_right = 16.0
		bar.offset_top = 0.0
		bar.offset_bottom = 0.0
		strip_layer.add_child(bar)

	var layer := CanvasLayer.new()
	layer.name = "ProbeUI"
	layer.layer = 100
	add_child(layer)

	top_panel = PanelContainer.new()
	top_panel.name = "ProbeTopPanel"
	top_panel.add_theme_stylebox_override("panel", _panel_style())
	layer.add_child(top_panel)
	top_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	var top_box := VBoxContainer.new()
	top_box.add_theme_constant_override("separation", 4)
	top_panel.add_child(top_box)
	title_label = _make_label(22, Color(1.0, 0.92, 0.3), true)
	top_box.add_child(title_label)
	see_label = _make_label(17, Color(1.0, 1.0, 1.0), true)
	see_label.custom_minimum_size = Vector2(0.0, 60.0)
	top_box.add_child(see_label)
	readout_label = _make_label(15, Color(0.6, 0.95, 1.0), true)
	top_box.add_child(readout_label)

	var bottom_panel := PanelContainer.new()
	bottom_panel.name = "ProbeBottomPanel"
	bottom_panel.add_theme_stylebox_override("panel", _panel_style())
	layer.add_child(bottom_panel)
	bottom_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var bottom_box := VBoxContainer.new()
	bottom_box.add_theme_constant_override("separation", 6)
	bottom_panel.add_child(bottom_box)

	toggle_row = HFlowContainer.new()
	toggle_row.add_theme_constant_override("h_separation", 8)
	toggle_row.add_theme_constant_override("v_separation", 6)
	toggle_row.visible = false
	bottom_box.add_child(toggle_row)
	for entry in REAL_TOGGLES:
		var key: String = entry[0]
		var button := _make_button("", 190.0, _on_real_toggle.bind(key))
		toggle_row.add_child(button)
		real_buttons[key] = button
	toggle_row.add_child(_make_button("Reset toggles", 170.0, _reset_real_flags))
	toggle_row.add_child(_make_button("Respawn player", 190.0, _respawn_real_player))

	var nav_row := HFlowContainer.new()
	nav_row.add_theme_constant_override("h_separation", 8)
	nav_row.add_theme_constant_override("v_separation", 6)
	bottom_box.add_child(nav_row)
	nav_row.add_child(_make_button("< Prev", 130.0, _prev_stage))
	nav_row.add_child(_make_button("Next >", 130.0, _next_stage))
	nav_row.add_child(_make_button("Looks OK", 140.0, _mark.bind("OK")))
	nav_row.add_child(_make_button("Looks BAD", 140.0, _mark.bind("BAD")))
	nav_row.add_child(_make_button("Copy report", 170.0, _copy_report))
	nav_row.add_child(_make_button("Hide/Show text", 190.0, _toggle_top_panel))

func _toggle_top_panel() -> void:
	top_panel.visible = not top_panel.visible

func _update_title() -> void:
	var data: Dictionary = STAGES[stage]
	var mark_text := ""
	if results.has(stage):
		mark_text = "   [marked: %s]" % str(results[stage])
	title_label.text = str(data["title"]) + mark_text
	see_label.text = "SHOULD SEE: %s\nIF WRONG: %s" % [str(data["see"]), str(data["fail"])]

func _refresh_toggle_buttons() -> void:
	for entry in REAL_TOGGLES:
		var key: String = entry[0]
		var button: Button = real_buttons[key]
		var enabled: bool = bool(real_flags.get(key, entry[2]))
		button.text = "%s: %s" % [str(entry[1]), "ON" if enabled else "OFF"]

# ---------------------------------------------------------------- stage control

func _prev_stage() -> void:
	_set_stage(stage - 1)

func _next_stage() -> void:
	_set_stage(stage + 1)

func _mark(value: String) -> void:
	results[stage] = value
	_update_title()
	print("[RenderProbe r2] user marked stage %d as %s" % [stage, value])

func _set_stage(index: int) -> void:
	stage = wrapi(index, 0, STAGES.size())
	_clear_stage()
	stage_started_msec = Time.get_ticks_msec()
	if stage == STAGE_REAL:
		_enter_real()
	else:
		_enter_synthetic(stage)
	toggle_row.visible = (stage == STAGE_REAL)
	_update_title()
	_refresh_readout()
	var data: Dictionary = STAGES[stage]
	print("[RenderProbe r2] entered stage %d: %s" % [stage, str(data["title"])])

func _clear_stage() -> void:
	spinner = null
	balls.clear()
	ball_verdicts.clear()
	ball_min_y.clear()
	if stage_root != null:
		# Remove immediately so lights/environments never overlap for a frame.
		remove_child(stage_root)
		stage_root.queue_free()
		stage_root = null
	if real_scene != null:
		get_tree().paused = false
		real_holder.remove_child(real_scene)
		real_scene.queue_free()
		real_scene = null
	real_originals.clear()
	real_terrain_mats.clear()
	real_cull_originals.clear()
	real_error = ""

func _attach_probe_camera() -> void:
	if camera.get_parent() == null:
		add_child(camera)
	camera.make_current()

func _detach_probe_camera() -> void:
	if camera.get_parent() != null:
		remove_child(camera)

# ---------------------------------------------------------------- synthetic stages 0-8

func _enter_synthetic(index: int) -> void:
	RenderingServer.set_default_clear_color(CLEAR_PROBE)
	stage_root = Node3D.new()
	stage_root.name = "StageRoot"
	add_child(stage_root)
	_attach_probe_camera()
	# Geometry only. The sun and the WorldEnvironment are added below, exactly once.
	if index == STAGE_WINDING:
		_build_winding_test()
	else:
		_build_reference_scene(index >= 1)
	if index >= 1:
		_add_sun(index == 6 or index == 7, index == 7)
	if index >= 2:
		_add_environment(index)

func _build_reference_scene(lit: bool) -> void:
	stage_root.add_child(_make_checker_floor(lit))
	_add_box(Vector3(-3.0, 0.5, 2.0), Vector3.ONE, Color(1.0, 0.0, 0.0), lit)
	_add_box(Vector3(0.0, 0.5, 2.0), Vector3.ONE, Color(0.0, 1.0, 0.0), lit)
	_add_box(Vector3(3.0, 0.5, 2.0), Vector3.ONE, Color(0.0, 0.2, 1.0), lit)
	_add_box(Vector3(0.0, 1.5, -6.0), Vector3(1.0, 3.0, 1.0), Color(1.0, 0.9, 0.0), lit)
	_add_box(Vector3(6.0, 1.0, -3.0), Vector3(2.0, 2.0, 2.0), Color(0.0, 0.9, 0.9), lit)
	spinner = _add_box(Vector3(-6.0, 2.2, -2.0), Vector3(1.4, 1.4, 1.4), Color(1.0, 0.55, 0.0), lit)
	# Far pillars exist to make fog visible in stages 4-7.
	for pillar_z in [-30.0, -60.0, -100.0, -160.0]:
		_add_box(Vector3(-9.0, 4.0, pillar_z), Vector3(1.2, 8.0, 1.2), Color(1.0, 1.0, 1.0), lit)
		_add_box(Vector3(9.0, 4.0, pillar_z), Vector3(1.2, 8.0, 1.2), Color(1.0, 1.0, 1.0), lit)

func _make_material(color: Color, lit: bool) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	if not lit:
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return material

func _add_box(at: Vector3, size: Vector3, color: Color, lit: bool) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = _make_material(color, lit)
	instance.position = at
	stage_root.add_child(instance)
	return instance

func _add_vertex(surface: SurfaceTool, point: Vector3, color: Color) -> void:
	surface.set_color(color)
	surface.set_normal(Vector3.UP)
	surface.add_vertex(point)

func _make_checker_floor(lit: bool) -> MeshInstance3D:
	# Triangles (p00,p10,p11) and (p00,p11,p01) with p00=(x0,z0) p10=(x1,z0)
	# p01=(x0,z1) p11=(x1,z1): clockwise seen from above, i.e. the FRONT face
	# in Godot (docs: "clockwise winding order for front faces"). The geometry
	# check script in the repo notes verifies this against a projection model.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tiles := 20
	var tile_size := 2.0
	var half := float(tiles) * tile_size * 0.5
	for zi in range(tiles):
		for xi in range(tiles):
			var x0 := -half + float(xi) * tile_size
			var x1 := x0 + tile_size
			var z0 := -half + float(zi) * tile_size
			var z1 := z0 + tile_size
			var tint := Color(0.92, 0.92, 0.92) if (xi + zi) % 2 == 0 else Color(0.08, 0.08, 0.10)
			var p00 := Vector3(x0, 0.0, z0)
			var p10 := Vector3(x1, 0.0, z0)
			var p01 := Vector3(x0, 0.0, z1)
			var p11 := Vector3(x1, 0.0, z1)
			_add_vertex(surface, p00, tint)
			_add_vertex(surface, p10, tint)
			_add_vertex(surface, p11, tint)
			_add_vertex(surface, p00, tint)
			_add_vertex(surface, p11, tint)
			_add_vertex(surface, p01, tint)
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.roughness = 1.0
	if not lit:
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var instance := MeshInstance3D.new()
	instance.name = "CheckerFloor"
	instance.mesh = surface.commit()
	instance.material_override = material
	return instance

func _add_sun(shadows: bool, project_values: bool) -> void:
	var sun := DirectionalLight3D.new()
	sun.name = "ProbeSun"
	sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	if project_values:
		# Copied from main.gd _build_environment().
		sun.light_energy = 0.38
		sun.light_color = Color(0.48, 0.59, 0.92)
	else:
		sun.light_energy = 1.2
	sun.shadow_enabled = shadows
	stage_root.add_child(sun)

func _add_environment(index: int) -> void:
	var env := Environment.new()
	if index == 2:
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color(0.25, 0.60, 1.0)
	else:
		env.background_mode = Environment.BG_SKY
		var sky := Sky.new()
		var sky_material := ProceduralSkyMaterial.new()
		if index == 7:
			# Copied from main.gd _build_environment().
			sky_material.sky_top_color = Color(0.012, 0.024, 0.075)
			sky_material.sky_horizon_color = Color(0.075, 0.11, 0.22)
			sky_material.ground_bottom_color = Color(0.008, 0.014, 0.034)
			sky_material.ground_horizon_color = Color(0.038, 0.064, 0.12)
		sky.sky_material = sky_material
		env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	if index == 7:
		env.ambient_light_color = Color(0.27, 0.34, 0.54)
		env.ambient_light_energy = 0.76
	else:
		env.ambient_light_color = Color(0.85, 0.90, 1.0)
		env.ambient_light_energy = 0.6
	if index >= 4 and index <= 7:
		# Copied from main.gd _build_environment().
		env.fog_enabled = true
		env.fog_light_color = Color(0.12, 0.18, 0.31)
		env.fog_density = 0.008
		env.fog_sun_scatter = 0.08
		env.fog_aerial_perspective = 0.28
	if index >= 5 and index <= 7:
		env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var world_environment := WorldEnvironment.new()
	world_environment.name = "ProbeWorldEnvironment"
	world_environment.environment = env
	stage_root.add_child(world_environment)

func _terrain_bump(x: float, z: float) -> float:
	return 0.25 * sin(x * 1.3) * cos(z * 1.1)

func _build_winding_test() -> void:
	# Geometry only; sun + sky environment come from _enter_synthetic().
	var post_colors: Array[Color] = [Color(1.0, 0.0, 0.0), Color(0.0, 1.0, 0.0), Color(0.1, 0.3, 1.0), Color(1.0, 1.0, 0.0)]
	for i in range(PATCH_CENTERS.size()):
		var center_x: float = PATCH_CENTERS[i]
		_add_winding_patch(center_x, i)
		# Unshaded post BEHIND each patch: always visible, marks which patch is which.
		_add_box(Vector3(center_x, 2.0, -7.0), Vector3(0.5, 4.0, 0.5), post_colors[i], false)

func _add_winding_patch(center_x: float, mode: int) -> void:
	# mode 0 = project vertex order (a,b,c)(c,b,d) + generate_normals(), as main.gd.
	# mode 1 = reversed order       (a,c,b)(c,d,b) + generate_normals().
	# mode 2 = project order, material cull_mode = CULL_DISABLED.
	# mode 3 = project order, collision shape backface_collision = true.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cells := 6
	var step := 1.0
	var half := float(cells) * step * 0.5
	for zi in range(cells):
		for xi in range(cells):
			var x0 := -half + float(xi) * step
			var x1 := x0 + step
			var z0 := -half + float(zi) * step
			var z1 := z0 + step
			var a := Vector3(x0, _terrain_bump(x0, z0), z0)
			var b := Vector3(x0, _terrain_bump(x0, z1), z1)
			var c := Vector3(x1, _terrain_bump(x1, z0), z0)
			var d := Vector3(x1, _terrain_bump(x1, z1), z1)
			var order: Array[Vector3] = []
			if mode == 1:
				order = [a, c, b, c, d, b]
			else:
				order = [a, b, c, c, b, d]
			for point in order:
				surface.add_vertex(point)
	surface.generate_normals()
	var mesh := surface.commit()

	var material := StandardMaterial3D.new()
	material.albedo_color = Color(1.0, 0.55, 0.1)
	material.roughness = 1.0
	if mode == 2:
		material.cull_mode = BaseMaterial3D.CULL_DISABLED

	var body := StaticBody3D.new()
	body.name = "WindingPatchBody_%d" % mode
	body.position = Vector3(center_x, 0.0, -2.0)
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	visual.material_override = material
	body.add_child(visual)
	var collision := CollisionShape3D.new()
	var shape: ConcavePolygonShape3D = mesh.create_trimesh_shape()
	if mode == 3:
		shape.backface_collision = true
	collision.shape = shape
	body.add_child(collision)
	stage_root.add_child(body)

	var ball := RigidBody3D.new()
	ball.name = "WindingBall_%d" % mode
	var ball_shape := CollisionShape3D.new()
	var sphere_shape := SphereShape3D.new()
	sphere_shape.radius = 0.3
	ball_shape.shape = sphere_shape
	ball.add_child(ball_shape)
	var ball_mesh := SphereMesh.new()
	ball_mesh.radius = 0.3
	ball_mesh.height = 0.6
	var ball_visual := MeshInstance3D.new()
	ball_visual.mesh = ball_mesh
	ball_visual.material_override = _make_material(Color(1.0, 1.0, 1.0), false)
	ball.add_child(ball_visual)
	ball.position = Vector3(center_x, 2.5, -2.0)
	stage_root.add_child(ball)
	balls.append(ball)
	ball_verdicts.append("")
	ball_min_y.append(INF)

func _update_ball_verdicts() -> void:
	var seconds := float(Time.get_ticks_msec() - stage_started_msec) / 1000.0
	for i in range(balls.size()):
		var ball := balls[i]
		if not is_instance_valid(ball):
			continue
		var ball_y := ball.global_position.y
		ball_min_y[i] = minf(ball_min_y[i], ball_y)
		# Latched once so a ball that later rolls off a patch edge cannot flip the verdict.
		if ball_verdicts[i] == "" and seconds >= BALL_VERDICT_SECONDS:
			ball_verdicts[i] = "FELL THROUGH" if ball_y < BALL_FALL_THRESHOLD_Y else "HELD"

# ---------------------------------------------------------------- stage 9: the real game

func _enter_real() -> void:
	RenderingServer.set_default_clear_color(CLEAR_PROBE)
	var packed := load(REAL_SCENE_PATH) as PackedScene
	if packed == null:
		real_error = "Could not load %s - is it exported? Check the export preset's resource filters." % REAL_SCENE_PATH
		_attach_probe_camera()
		_reset_real_flags()
		return
	# Exactly one Camera3D may exist in the tree: remove the probe camera entirely.
	_detach_probe_camera()
	real_scene = packed.instantiate()
	real_holder.add_child(real_scene)
	real_mesh_count = real_scene.find_children("*", "MeshInstance3D", true, false).size()
	_capture_real_originals()
	_reset_real_flags()

func _find_real_environment() -> Environment:
	if real_scene == null:
		return null
	for node in real_scene.find_children("*", "WorldEnvironment", true, false):
		var world_environment := node as WorldEnvironment
		if world_environment != null and world_environment.environment != null:
			return world_environment.environment
	return null

func _find_real_sun() -> DirectionalLight3D:
	if real_scene == null:
		return null
	for node in real_scene.find_children("*", "DirectionalLight3D", true, false):
		var light := node as DirectionalLight3D
		if light != null:
			return light
	return null

func _find_real_player() -> CharacterBody3D:
	if real_scene == null:
		return null
	return real_scene.get_node_or_null("Player") as CharacterBody3D

func _find_real_terrain_materials() -> Array[BaseMaterial3D]:
	var found: Array[BaseMaterial3D] = []
	if real_scene == null:
		return found
	var forest := real_scene.get_node_or_null("ForestGround/ShapedForestTerrain") as MeshInstance3D
	if forest != null and forest.mesh != null:
		var forest_material := forest.mesh.surface_get_material(0) as BaseMaterial3D
		if forest_material != null:
			found.append(forest_material)
	var approach := real_scene.get_node_or_null("NorthernApproachRegion/ApproachTerrain/RollingGround") as MeshInstance3D
	if approach != null:
		var approach_material := approach.material_override as BaseMaterial3D
		if approach_material != null:
			found.append(approach_material)
	return found

func _capture_real_originals() -> void:
	# Snapshot every value a toggle can touch, so every toggle is exactly reversible.
	var env := _find_real_environment()
	if env != null:
		real_originals["bg_mode"] = int(env.background_mode)
		real_originals["bg_color"] = env.background_color
		real_originals["fog"] = env.fog_enabled
		real_originals["tonemap"] = int(env.tonemap_mode)
		real_originals["ambient_energy"] = env.ambient_light_energy
		real_originals["ambient_color"] = env.ambient_light_color
	var sun := _find_real_sun()
	if sun != null:
		real_originals["sun_energy"] = sun.light_energy
		real_originals["sun_shadow"] = sun.shadow_enabled
	real_terrain_mats = _find_real_terrain_materials()
	real_cull_originals.clear()
	for material in real_terrain_mats:
		real_cull_originals.append(int(material.cull_mode))
	var player := _find_real_player()
	if player != null:
		real_originals["player_physics"] = player.is_physics_processing()

func _reset_real_flags() -> void:
	real_flags.clear()
	for entry in REAL_TOGGLES:
		real_flags[str(entry[0])] = bool(entry[2])
	_refresh_toggle_buttons()
	_apply_real_flags()

func _on_real_toggle(key: String) -> void:
	real_flags[key] = not bool(real_flags.get(key, false))
	_refresh_toggle_buttons()
	_apply_real_flags()
	_refresh_readout()
	print("[RenderProbe r2] real-scene toggle %s = %s" % [key, str(real_flags[key])])

func _apply_real_flags() -> void:
	# State is DERIVED from (flags, captured originals) every time, so applying the
	# defaults always restores the shipped values. Only in-memory instances are
	# touched; the PackedScene and every file on disk are never modified.
	if real_scene == null:
		return
	RenderingServer.set_default_clear_color(CLEAR_PROBE if bool(real_flags["magenta"]) else project_clear)
	var env := _find_real_environment()
	if env != null:
		env.fog_enabled = bool(real_originals.get("fog", false)) and bool(real_flags["fog"])
		var tonemap_value: int = int(real_originals.get("tonemap", 0)) if bool(real_flags["tonemap"]) else int(Environment.TONE_MAPPER_LINEAR)
		env.set("tonemap_mode", tonemap_value)
		var background_value: int = int(real_originals.get("bg_mode", Environment.BG_SKY)) if bool(real_flags["sky"]) else int(Environment.BG_COLOR)
		env.set("background_mode", background_value)
		if bool(real_flags["sky"]):
			var original_bg_color: Color = real_originals.get("bg_color", env.background_color)
			env.background_color = original_bg_color
		else:
			env.background_color = Color(0.25, 0.60, 1.0)
		if bool(real_flags["bright"]):
			env.ambient_light_color = Color(1.0, 1.0, 1.0)
			env.ambient_light_energy = 1.5
		else:
			var original_ambient: Color = real_originals.get("ambient_color", env.ambient_light_color)
			env.ambient_light_color = original_ambient
			env.ambient_light_energy = float(real_originals.get("ambient_energy", env.ambient_light_energy))
	var sun := _find_real_sun()
	if sun != null:
		sun.shadow_enabled = bool(real_originals.get("sun_shadow", false)) and bool(real_flags["shadows"])
		if bool(real_flags["bright"]):
			sun.light_energy = 3.0
		else:
			sun.light_energy = float(real_originals.get("sun_energy", sun.light_energy))
	for i in range(real_terrain_mats.size()):
		var material := real_terrain_mats[i]
		if material == null:
			continue
		if bool(real_flags["cull"]):
			material.set("cull_mode", real_cull_originals[i])
		else:
			material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var player := _find_real_player()
	if player != null:
		var physics_original: bool = bool(real_originals.get("player_physics", true))
		player.set_physics_process(physics_original and not bool(real_flags["freeze"]))

func _respawn_real_player() -> void:
	var player := _find_real_player()
	if player == null or real_scene == null:
		return
	var ground_y := 0.0
	if real_scene.has_method("_terrain_height"):
		ground_y = float(real_scene.call("_terrain_height", 0.0, 5.0))
	# Same spawn as main.gd _build_player(): terrain height + 1.0 at (0, 5).
	player.velocity = Vector3.ZERO
	player.global_position = Vector3(0.0, ground_y + 1.0, 5.0)

func _modified_toggles() -> String:
	var changed: Array[String] = []
	for entry in REAL_TOGGLES:
		var key := str(entry[0])
		if key == "magenta":
			continue
		if bool(real_flags.get(key, entry[2])) != bool(entry[2]):
			changed.append(key)
	if changed.is_empty():
		return "none (game as shipped; only the clear colour is probe-controlled)"
	return ", ".join(changed)

# ---------------------------------------------------------------- readouts and report

func _v3(value: Vector3) -> String:
	return "(%.1f, %.1f, %.1f)" % [value.x, value.y, value.z]

func _collect_system_info() -> String:
	var lines: Array[String] = []
	var version := Engine.get_version_info()
	lines.append("Godot: %s" % str(version.get("string", "?")))
	if Engine.has_method("get_architecture_name"):
		lines.append("architecture: %s" % str(Engine.call("get_architecture_name")))
	lines.append("OS: %s | model: %s | feature android=%s arm64=%s | debug build=%s" % [OS.get_name(), OS.get_model_name(), str(OS.has_feature("android")), str(OS.has_feature("arm64")), str(OS.is_debug_build())])
	lines.append("project rendering_method=%s | .mobile override=%s | etc2/astc import=%s" % [str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "?")), str(ProjectSettings.get_setting("rendering/renderer/rendering_method.mobile", "(none)")), str(ProjectSettings.get_setting("rendering/textures/vram_compression/import_etc2_astc", "(unset)"))])
	# Dynamic, guarded calls: if a method is missing in this build the probe reports it
	# instead of failing to load. (Not every method below could be confirmed against the
	# 4.4 class reference; see README "Verification record".)
	lines.append("ACTIVE rendering method: %s" % _server_text("get_current_rendering_method"))
	lines.append("ACTIVE rendering driver: %s" % _server_text("get_current_rendering_driver_name"))
	lines.append("RenderingDevice: %s (null is expected under OpenGL/Compatibility)" % _server_text("get_rendering_device"))
	lines.append("GPU: %s | vendor: %s | API: %s" % [_server_text("get_video_adapter_name"), _server_text("get_video_adapter_vendor"), _server_text("get_video_adapter_api_version")])
	lines.append("screen=%s window=%s viewport=%s content_scale=%.2f" % [str(DisplayServer.screen_get_size()), str(DisplayServer.window_get_size()), str(get_viewport().get_visible_rect().size), get_window().content_scale_factor])
	lines.append("project default_clear_color=%s (engine default is 0.3 grey)" % str(project_clear))
	lines.append("clipboard feature: %s | user data dir: %s" % [str(DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD)), OS.get_user_data_dir()])
	return "\n".join(lines)

func _server_text(method_name: String) -> String:
	if RenderingServer.has_method(method_name):
		return str(RenderingServer.call(method_name))
	return "(RenderingServer.%s not present in this build)" % method_name

func _sample_framebuffer() -> String:
	# Reads back the last rendered frame (3D + 2D UI),
	# so the grey/magenta question is answered by the device, not by eye.
	var texture := get_viewport().get_texture()
	if texture == null:
		return "framebuffer samples: viewport texture unavailable"
	var image := texture.get_image()
	if image == null or image.is_empty():
		return "framebuffer samples: get_image() returned nothing (ignore on this device)"
	var width := image.get_width()
	var height := image.get_height()
	var row := clampi(int(float(height) * 0.55), 0, height - 1)
	var parts: Array[String] = []
	var grey_count := 0
	var magenta_count := 0
	for fraction in [0.2, 0.35, 0.5, 0.65, 0.8]:
		var column := clampi(int(float(width) * float(fraction)), 0, width - 1)
		var sample := image.get_pixel(column, row)
		parts.append("#" + sample.to_html(false).to_upper())
		var red := int(round(sample.r * 255.0))
		var green := int(round(sample.g * 255.0))
		var blue := int(round(sample.b * 255.0))
		if absi(red - 77) <= 5 and absi(green - 77) <= 5 and absi(blue - 77) <= 5:
			grey_count += 1
		if red >= 230 and green <= 40 and blue >= 230:
			magenta_count += 1
	var hint := ""
	if grey_count >= 4:
		hint = "  -> matches Godot's DEFAULT clear grey #4D4D4D"
	elif magenta_count >= 4:
		hint = "  -> matches the probe's MAGENTA clear colour"
	return "framebuffer %dx%d @55%% height, x=20/35/50/65/80%%: %s%s" % [width, height, " ".join(parts), hint]

func _count_in_tree(type_name: String) -> int:
	return get_tree().root.find_children("*", type_name, true, false).size()

func _refresh_readout() -> void:
	var lines: Array[String] = []
	var viewport := get_viewport()
	var current_camera := viewport.get_camera_3d()
	var camera_text := "NONE - no current Camera3D, so the 3D pass draws nothing"
	if current_camera != null:
		camera_text = "%s at %s" % [str(current_camera.get_path()), _v3(current_camera.global_position)]
	lines.append("FPS %d | frames %d | t=%.1fs | current Camera3D: %s" % [int(Engine.get_frames_per_second()), frames, elapsed, camera_text])
	var objects: int = viewport.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_OBJECTS_IN_FRAME)
	var vertices: int = viewport.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)
	var draw_calls: int = viewport.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
	lines.append("render_info (visible pass): objects=%d vertices=%d draw_calls=%d  [0 can also mean this backend does not report it]" % [objects, vertices, draw_calls])

	if pixel_line != "":
		lines.append(pixel_line)

	if stage == STAGE_WINDING:
		for i in range(balls.size()):
			var ball := balls[i]
			if not is_instance_valid(ball):
				continue
			var verdict: String = ball_verdicts[i]
			if verdict == "":
				verdict = "settling... (verdict latches at %.1fs)" % BALL_VERDICT_SECONDS
			lines.append("ball over %s: y=%.2f min_y=%.2f -> %s" % [str(PATCH_NAMES[i]), ball.global_position.y, ball_min_y[i], verdict])
	elif stage == STAGE_REAL:
		if real_error != "":
			lines.append(real_error)
		elif real_scene != null:
			var player := _find_real_player()
			if player == null:
				lines.append("Player node NOT FOUND in the real scene")
			else:
				var player_pos := player.global_position
				var ground := NAN
				if real_scene.has_method("_terrain_height"):
					ground = float(real_scene.call("_terrain_height", player_pos.x, player_pos.z))
				lines.append("player %s | analytic terrain y there=%.2f | player.y - terrain.y=%.2f | on_floor=%s | vel.y=%.1f | physics_processing=%s" % [_v3(player_pos), ground, player_pos.y - ground, str(player.is_on_floor()), player.velocity.y, str(player.is_physics_processing())])
			lines.append("in tree: Camera3D=%d WorldEnvironment=%d DirectionalLight3D=%d (source reading predicts 1/1/1 for the game alone; more means a second camera/environment/sun exists)" % [_count_in_tree("Camera3D"), _count_in_tree("WorldEnvironment"), _count_in_tree("DirectionalLight3D")])
			var session := get_tree().root.get_node_or_null("NetworkSession")
			var session_text := "MISSING"
			if session != null:
				session_text = "present, state=%s" % str(session.get("state"))
			lines.append("autoload NetworkSession: %s | MeshInstance3D in game=%d | terrain materials found=%d" % [session_text, real_mesh_count, real_terrain_mats.size()])
			var env := _find_real_environment()
			var sun := _find_real_sun()
			var env_text := "WorldEnvironment: NOT FOUND"
			if env != null:
				env_text = "WorldEnvironment: bg_mode=%d fog=%s tonemap=%d" % [int(env.background_mode), str(env.fog_enabled), int(env.tonemap_mode)]
			var sun_text := "DirectionalLight3D: NOT FOUND"
			if sun != null:
				sun_text = "sun energy=%.2f shadow=%s" % [sun.light_energy, str(sun.shadow_enabled)]
			lines.append("%s | %s" % [env_text, sun_text])
			lines.append("toggles changed from shipped: %s" % _modified_toggles())

	if toast_text != "" and Time.get_ticks_msec() < toast_until_msec:
		lines.append(toast_text)
	last_readout = "\n".join(lines)
	readout_label.text = last_readout

func _build_report() -> String:
	var lines: Array[String] = []
	lines.append("=== RenderProbe r2 report ===")
	lines.append(system_info_text)
	lines.append("--- marks entered by the tester ---")
	for i in range(STAGES.size()):
		lines.append("stage %d: %s" % [i, str(results.get(i, "(not marked)"))])
	if stage == STAGE_REAL:
		lines.append("--- real-scene toggle state ---")
		for entry in REAL_TOGGLES:
			var key: String = entry[0]
			lines.append("%s = %s" % [key, str(real_flags.get(key, "?"))])
	lines.append("--- last readout (stage %d) ---" % stage)
	lines.append(last_readout)
	return "\n".join(lines)

func _copy_report() -> void:
	var report := _build_report()
	for report_line in report.split("\n"):
		print(report_line)
	var notes: Array[String] = []
	if DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD):
		DisplayServer.clipboard_set(report)
		# Read back what the OS clipboard now holds instead of assuming it worked.
		if DisplayServer.clipboard_get() == report:
			notes.append("clipboard: copied and read back OK")
		else:
			notes.append("clipboard: set requested but read-back differs (paste may fail; use the log or file)")
	else:
		notes.append("clipboard: not supported by this DisplayServer (use the log or file)")
	var file := FileAccess.open(REPORT_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(report)
		file.close()
		notes.append("file: written to %s" % ProjectSettings.globalize_path(REPORT_PATH))
	else:
		notes.append("file: could not open %s (%s)" % [REPORT_PATH, error_string(FileAccess.get_open_error())])
	notes.append("log: printed (adb logcat -s godot)")
	toast_text = " | ".join(notes)
	toast_until_msec = Time.get_ticks_msec() + 8000
	_refresh_readout()
