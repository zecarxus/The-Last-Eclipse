extends Node
# RenderSafety — on-device rendering insurance for the forest slice.
#
# Why this exists: the Samsung Galaxy A04s RenderProbe run marked the procedural
# sky stage BAD, and the Compatibility renderer on low-end Android GPUs is
# fragile with sky / fog / shadows / filmic tonemapping. This node lets the
# owner change those features at runtime WITHOUT rebuilding the APK, shows a
# small diagnostic read-out so a screenshot tells us what is happening, keeps
# exactly one player camera active, and rescues the player if they ever fall
# out of the world.
#
# main.gd creates it (host + player are assigned before add_child).
# Set SHOW_DEBUG_OVERLAY to false once the build is confirmed good.

const SHOW_DEBUG_OVERLAY := true
const PROFILE_NAMES: Array[String] = ["SAFE", "+FOG", "+SKY", "+SHADOWS", "FULL", "DIAG"]
const SAFE_BACKGROUND := Color(0.03, 0.05, 0.11)
const DIAG_BACKGROUND := Color(1.0, 0.0, 1.0)
const RESCUE_Y := -25.0

var host: Node3D
var player: CharacterBody3D

var _profile: int = 0
var _environment: Environment
var _sun: DirectionalLight3D
var _orig_background_mode: int = Environment.BG_COLOR
var _orig_background_color: Color = Color.BLACK
var _orig_sky: Sky
var _orig_fog_enabled: bool = false
var _orig_tonemap: int = Environment.TONE_MAPPER_LINEAR
var _orig_sun_shadow: bool = false

var _layer: CanvasLayer
var _label: Label
var _button: Button
var _refresh_clock: float = 0.0
var _spawn_point: Vector3 = Vector3(0.0, 2.0, 5.0)
var _rescue_count: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_find_render_nodes()
	if player:
		_spawn_point = player.global_position
	_build_ui()
	# Low-end Android GPUs get the conservative profile first; desktop gets the
	# full look. Tap "R" on screen (or press F2) to step through the others.
	var mobile := OS.has_feature("android") or OS.has_feature("ios")
	set_profile(0 if mobile else 4)
	_refresh_label()

func _find_render_nodes() -> void:
	if host == null:
		return
	for child in host.get_children():
		if child is WorldEnvironment and _environment == null:
			_environment = (child as WorldEnvironment).environment
		elif child is DirectionalLight3D and _sun == null:
			_sun = child as DirectionalLight3D
	if _environment:
		_orig_background_mode = _environment.background_mode
		_orig_background_color = _environment.background_color
		_orig_sky = _environment.sky
		_orig_fog_enabled = _environment.fog_enabled
		_orig_tonemap = _environment.tonemap_mode
	if _sun:
		_orig_sun_shadow = _sun.shadow_enabled
	if _environment == null:
		push_warning("RenderSafety: no WorldEnvironment found under the host.")

func _build_ui() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 20
	add_child(_layer)

	_button = Button.new()
	_button.text = "R"
	_button.tooltip_text = "Cycle render profile (F2)"
	_button.focus_mode = Control.FOCUS_NONE
	_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_button.offset_left = -156.0
	_button.offset_right = -92.0
	_button.offset_top = 16.0
	_button.offset_bottom = 72.0
	_button.add_theme_font_size_override("font_size", 20)
	_button.pressed.connect(cycle_profile)
	_layer.add_child(_button)

	if SHOW_DEBUG_OVERLAY:
		_label = Label.new()
		_label.position = Vector2(20.0, 132.0)
		_label.add_theme_font_size_override("font_size", 13)
		_label.add_theme_color_override("font_color", Color(0.85, 0.95, 0.85))
		var backing := StyleBoxFlat.new()
		backing.bg_color = Color(0.0, 0.0, 0.0, 0.55)
		backing.content_margin_left = 6.0
		backing.content_margin_right = 6.0
		backing.content_margin_top = 3.0
		backing.content_margin_bottom = 3.0
		_label.add_theme_stylebox_override("normal", backing)
		_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_layer.add_child(_label)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F2:
		cycle_profile()

func cycle_profile() -> void:
	set_profile((_profile + 1) % PROFILE_NAMES.size())

func set_profile(index: int) -> void:
	_profile = clampi(index, 0, PROFILE_NAMES.size() - 1)
	var use_sky := _profile in [2, 3, 4]
	var use_fog := _profile in [1, 2, 3, 4]
	var use_shadows := _profile in [3, 4]
	var use_filmic := _profile == 4
	if _environment:
		if _profile == 5:
			_environment.background_mode = Environment.BG_COLOR
			_environment.background_color = DIAG_BACKGROUND
		elif use_sky and _orig_sky != null:
			_environment.background_mode = Environment.BG_SKY
			_environment.sky = _orig_sky
		else:
			_environment.background_mode = Environment.BG_COLOR
			_environment.background_color = SAFE_BACKGROUND
		_environment.fog_enabled = use_fog and _orig_fog_enabled
		_environment.tonemap_mode = _orig_tonemap if use_filmic else Environment.TONE_MAPPER_LINEAR
	if _sun:
		_sun.shadow_enabled = use_shadows and _orig_sun_shadow
	print("RenderSafety profile: ", PROFILE_NAMES[_profile])
	_refresh_label()

func _process(delta: float) -> void:
	_refresh_clock += delta
	if _refresh_clock < 0.25:
		return
	_refresh_clock = 0.0
	_ensure_player_camera()
	_refresh_label()

func _physics_process(_delta: float) -> void:
	if player == null or not is_instance_valid(player) or get_tree().paused:
		return
	if player.global_position.y < RESCUE_Y:
		_rescue_count += 1
		player.velocity = Vector3.ZERO
		player.global_position = _spawn_point
		push_warning("RenderSafety: player fell out of the world; returned to spawn (#%d)." % _rescue_count)

func _ensure_player_camera() -> void:
	# Exactly one camera should drive the viewport: the player's.
	if player == null or not is_instance_valid(player):
		return
	var player_camera := player.get_node_or_null("CameraPivot/Camera3D") as Camera3D
	if player_camera == null:
		return
	var active := get_viewport().get_camera_3d()
	if active != player_camera and player_camera.is_inside_tree():
		player_camera.make_current()
		push_warning("RenderSafety: re-activated the player camera.")

func _refresh_label() -> void:
	if _label == null:
		return
	var camera := get_viewport().get_camera_3d()
	var camera_text := "NONE (this is why the screen is grey)"
	if camera:
		camera_text = "ok  y=%.1f" % camera.global_position.y
	var player_text := "none"
	if player and is_instance_valid(player):
		var ground := 0.0
		if host and host.has_method("_terrain_height"):
			ground = float(host.call("_terrain_height", player.global_position.x, player.global_position.z))
		player_text = "y=%.2f ground=%.2f floor=%s rescues=%d" % [player.global_position.y, ground, str(player.is_on_floor()), _rescue_count]
	_label.text = "RENDER %s  (R / F2 = next)\nFPS %d  draws %d  objects %d\ncamera: %s\nplayer: %s" % [
		PROFILE_NAMES[_profile],
		int(Engine.get_frames_per_second()),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
		camera_text,
		player_text
	]
