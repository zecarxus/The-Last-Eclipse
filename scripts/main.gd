extends Node3D

const PLAYER_SCRIPT := preload("res://scripts/player_controller.gd")
const MOBILE_SCRIPT := preload("res://scripts/mobile_controls.gd")
const INTERACTABLE_SCRIPT := preload("res://scripts/interactable.gd")
const REUNION_CAMP_SCRIPT := preload("res://scripts/reunion_camp.gd")
const CREW_LOADOUTS_SCRIPT := preload("res://scripts/crew_loadouts.gd")
const NORTHERN_APPROACH_SCENE := preload("res://scenes/northern_approach_preview.tscn")
const RENDER_SAFETY_SCRIPT := preload("res://scripts/render_safety.gd")

var player: ForestPlayer
var status_label: Label
var objective_label: Label
var crew_progress_label: Label
var objective_complete: bool = false
var inspected_trace_count: int = 0
var watchtower: StaticBody3D
var stairwell: StaticBody3D
var chamber_monument: Node3D
var chamber_inscription: Node3D
var chamber_exit: Node3D
var caravan_wreck: Node3D
var reunion_camp_memory: Node3D
var barbecue_memory: Node3D
var reunion_camp: Node3D
var inventory_button: Button
var inventory_overlay: Control
var inventory_panel: PanelContainer
var inventory_selector: OptionButton
var inventory_content: Label
var evidence_button: Button
var evidence_overlay: Control
var evidence_panel: PanelContainer
var evidence_content: Label
var evidence_entries: Array[String] = []
var barbecue_dialogue_overlay: Control
var barbecue_dialogue_panel: PanelContainer
var barbecue_dialogue_label: Label
var barbecue_dialogue_lines: Array[String] = []
var barbecue_dialogue_index: int = 0
var reunion_search_markers: Array[Node3D] = []
var pause_overlay: Control
var pause_button: Button
var view_mode_button: Button
var inspect_button: Button
var help_label: Label
var pause_panel: PanelContainer
var sensitivity_slider: HSlider
var sensitivity_value_label: Label
var network_panel: PanelContainer
var network_status_label: Label
var network_roster_label: Label
var network_name_input: LineEdit
var network_address_input: LineEdit
var network_port_input: SpinBox
var network_chat_log: Label
var network_chat_input: LineEdit
var wind_clock: float = 0.0
var forest_trail_segments: Array[Vector4] = []
var wind_sway_nodes: Array[Node3D] = []
var ambient_mote_nodes: Array[Node3D] = []
var remote_players: Dictionary = {}
var network_send_clock: float = 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_input_actions()
	_build_environment()
	_cache_atmosphere_nodes()
	_build_player()
	_load_settings()
	_build_hud()
	get_viewport().size_changed.connect(_layout_hud)
	_layout_hud()
	_build_render_safety()
	player.interactable_inspected.connect(_on_interactable_inspected)
	print("The Last Eclipse — Forest Exploration Slice loaded.")


func _build_render_safety() -> void:
	# Runtime render profiles, diagnostic read-out and fall-through rescue.
	var safety := Node.new()
	safety.name = "RenderSafety"
	safety.set_script(RENDER_SAFETY_SCRIPT)
	safety.set("host", self)
	safety.set("player", player)
	add_child(safety)

func _cache_atmosphere_nodes() -> void:
	# These groups are static after scene construction. Cache them once rather
	# than querying the SceneTree every frame on the target mobile hardware.
	wind_sway_nodes.clear()
	ambient_mote_nodes.clear()
	for node in get_tree().get_nodes_in_group("wind_sway"):
		if node is Node3D:
			wind_sway_nodes.append(node)
	for node in get_tree().get_nodes_in_group("ambient_motes"):
		if node is Node3D:
			ambient_mote_nodes.append(node)

func _process(delta: float) -> void:
	# The main scene processes while paused so the pause UI remains responsive;
	# freeze environmental motion as well to avoid movement behind the menu.
	if get_tree().paused:
		return
	wind_clock += delta
	for tree_visual in wind_sway_nodes:
		if not is_instance_valid(tree_visual):
			continue
		var phase := float(tree_visual.get_meta("wind_phase", 0.0))
		var strength := float(tree_visual.get_meta("wind_strength", 0.012))
		tree_visual.rotation.z = sin(wind_clock * 0.72 + phase) * strength
		tree_visual.rotation.x = cos(wind_clock * 0.53 + phase) * strength * 0.45
	_update_remote_player_smoothing(delta)
	if NetworkSession.state == NetworkSession.SessionState.HOSTING or NetworkSession.state == NetworkSession.SessionState.CLIENT:
		network_send_clock += delta
		if network_send_clock >= 0.08:
			network_send_clock = 0.0
			NetworkSession.send_player_transform(player.global_position, player.rotation.y)
	for mote in ambient_mote_nodes:
		if not is_instance_valid(mote):
			continue
		var phase := float(mote.get_meta("mote_phase", 0.0))
		var drift := float(mote.get_meta("mote_drift", 0.12))
		var home: Vector3 = mote.get_meta("mote_home", mote.position)
		mote.position = home + Vector3(sin(wind_clock * 0.24 + phase) * drift, sin(wind_clock * 0.42 + phase) * 0.12, cos(wind_clock * 0.19 + phase) * drift)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		_toggle_pause()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_I:
		_toggle_inventory_panel()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_J:
		_toggle_evidence_panel()
		get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	# Android's system Back action should open the in-game pause menu rather
	# than immediately backgrounding/exiting the exploration slice.
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_toggle_pause()

func _ensure_input_actions() -> void:
	var actions := {
		"move_left": KEY_A,
		"move_right": KEY_D,
		"move_forward": KEY_W,
		"move_back": KEY_S
	}
	for action_name in actions:
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		_add_key_binding_once(action_name, actions[action_name])
	for pair in [[ "move_left", KEY_LEFT ], [ "move_right", KEY_RIGHT ], [ "move_forward", KEY_UP ], [ "move_back", KEY_DOWN ]]:
		_add_key_binding_once(pair[0], pair[1])

func _add_key_binding_once(action_name: StringName, keycode: int) -> void:
	# InputMap survives scene reloads. Avoid accumulating duplicate bindings
	# whenever the forest slice is restarted from its pause menu.
	for existing_event in InputMap.action_get_events(action_name):
		if existing_event is InputEventKey and existing_event.physical_keycode == keycode:
			return
	var key_event := InputEventKey.new()
	key_event.physical_keycode = keycode
	InputMap.action_add_event(action_name, key_event)

func _build_environment() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.12, 0.18, 0.31)
	environment.fog_density = 0.008
	environment.fog_sun_scatter = 0.08
	environment.fog_aerial_perspective = 0.28
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.012, 0.024, 0.075)
	sky_material.sky_horizon_color = Color(0.075, 0.11, 0.22)
	sky_material.ground_bottom_color = Color(0.008, 0.014, 0.034)
	sky_material.ground_horizon_color = Color(0.038, 0.064, 0.12)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.27, 0.34, 0.54)
	environment.ambient_light_energy = 0.76
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 0.38
	sun.light_color = Color(0.48, 0.59, 0.92)
	sun.shadow_enabled = true
	add_child(sun)

	var ground := StaticBody3D.new()
	ground.name = "ForestGround"
	var ground_mesh := MeshInstance3D.new()
	ground_mesh.name = "ShapedForestTerrain"
	var ground_material := StandardMaterial3D.new()
	ground_material.albedo_color = Color(0.075, 0.105, 0.09)
	ground_material.roughness = 1.0
	# Keep terrain visible even if a generated triangle has reversed winding.
	ground_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	ground_mesh.mesh = _create_forest_terrain_mesh(ground_material)
	ground.add_child(ground_mesh)
	var ground_collision := CollisionShape3D.new()
	ground_collision.name = "TerrainCollision"
	var terrain_shape := ground_mesh.mesh.create_trimesh_shape() as ConcavePolygonShape3D
	terrain_shape.backface_collision = true
	ground_collision.shape = terrain_shape
	ground.add_child(ground_collision)
	add_child(ground)
	_build_forest_trails()
	_build_forest_stream()
	_build_stream_crossing()
	_build_ground_accents()

	_build_tree_line()
	_build_forest_understory()
	_build_atmosphere_details()
	_build_reunion_camp()
	_build_reunion_search()
	watchtower = _build_landmark(Vector3(0, _terrain_height(0.0, -12.0), -12.0), "Old Watchtower", Color(0.34, 0.32, 0.27))
	stairwell = _build_stairwell(Vector3(4.5, _terrain_height(4.5, -16.0), -16.0))
	_build_clue(Vector3(4, _terrain_height(4.0, -5.0), -5), "Broken Survey Marker", "A brass survey marker. Its map is scratched out, except for one word: EDRATH.")
	_build_clue(Vector3(-7, _terrain_height(-7.0, -15.0), -15), "Unfamiliar Footprints", "Six sets of footprints lead toward the trees. None appear to lead back.")
	_build_underground_chamber()
	_build_caravan_wreck(Vector3(-5.5, _terrain_height(-5.5, -28.0), -28.0))
	_integrate_northern_approach()


func _integrate_northern_approach() -> void:
	# The forest ends at Z +45. The approach road begins at local Z -58;
	# offsetting its region root by +100 aligns the roadhead with the forest's
	# southern trail while keeping the new terrain beyond the forest boundary.
	var approach := NORTHERN_APPROACH_SCENE.instantiate() as Node3D
	if approach == null:
		push_error("Could not instantiate the northern approach region.")
		return
	approach.name = "NorthernApproachRegion"
	approach.set_meta("embedded_region", true)
	approach.position = Vector3(0.0, 0.0, 100.0)
	add_child(approach)

func _build_reunion_camp() -> void:
	var camp := Node3D.new()
	camp.name = "ReunionCamp"
	camp.set_script(REUNION_CAMP_SCRIPT)
	camp.position = Vector3(0, _terrain_height(0.0, 0.6), 0.6)
	add_child(camp)
	reunion_camp_memory = camp.get_node_or_null("CampfireRest")
	barbecue_memory = camp.get_node_or_null("CrewBarbecue")
	reunion_camp = camp


func _build_reunion_search() -> void:
	# The five crew members begin separated after the crash. Each marker is a
	# simple, optional discovery point; finding one reveals that crew member at camp.
	var search_points: Array[Vector3] = [
		Vector3(-13.0, 0.0, -4.0),
		Vector3(14.0, 0.0, -9.0),
		Vector3(-18.0, 0.0, -20.0),
		Vector3(16.0, 0.0, -27.0),
		Vector3(1.0, 0.0, -35.0)
	]
	for index in range(search_points.size()):
		var marker := Node3D.new()
		marker.name = "SeparatedCrew_%02d" % (index + 1)
		marker.position = Vector3(search_points[index].x, _terrain_height(search_points[index].x, search_points[index].z), search_points[index].z)
		marker.set_script(INTERACTABLE_SCRIPT)
		marker.set("display_name", "A Crew Member")
		marker.set("description", "A familiar voice answers from beyond the trees. One of the others made it down safely and can find the way back to camp.")
		marker.set_meta("companion_index", index)
		marker.add_to_group("interactables")
		var beacon := MeshInstance3D.new()
		var beacon_mesh := SphereMesh.new()
		beacon_mesh.radius = 0.18
		beacon_mesh.height = 0.36
		var beacon_material := StandardMaterial3D.new()
		beacon_material.albedo_color = Color(0.35, 0.62, 0.78)
		beacon_material.emission_enabled = true
		beacon_material.emission = Color(0.12, 0.32, 0.48)
		beacon_mesh.material = beacon_material
		beacon.mesh = beacon_mesh
		beacon.position.y = 0.55
		marker.add_child(beacon)
		var marker_label := Label3D.new()
		marker_label.name = "MarkerLabel"
		marker_label.text = "?"
		marker_label.position.y = 1.05
		marker_label.font_size = 32
		marker_label.modulate = Color(0.62, 0.82, 0.9)
		marker.add_child(marker_label)
		add_child(marker)
		reunion_search_markers.append(marker)

func _terrain_height(x: float, z: float) -> float:
	var ridge_distance := Vector2(x, z).distance_squared_to(Vector2(0.0, -13.0))
	var western_shelf_distance := Vector2(x, z).distance_squared_to(Vector2(-19.0, -20.0))
	var camp_bowl_distance := Vector2(x, z).distance_squared_to(Vector2(0.0, 1.0))
	var stream_center_x := -24.0 + sin((z + 18.0) * 0.12) * 3.0
	var stream_offset := x - stream_center_x
	var ridge := 0.72 * exp(-ridge_distance / 240.0)
	var western_shelf := 0.20 * exp(-western_shelf_distance / 180.0)
	var camp_bowl := -0.10 * exp(-camp_bowl_distance / 95.0)
	var stream_cut := -0.24 * exp(-(stream_offset * stream_offset) / 3.2)
	return ridge + western_shelf + camp_bowl + stream_cut

func _create_forest_terrain_mesh(material: StandardMaterial3D) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(material)
	var divisions := 40
	var half_extent := 45.0
	var step := (half_extent * 2.0) / float(divisions)
	for z_index in range(divisions):
		for x_index in range(divisions):
			var x0 := -half_extent + float(x_index) * step
			var x1 := x0 + step
			var z0 := -half_extent + float(z_index) * step
			var z1 := z0 + step
			var a := Vector3(x0, _terrain_height(x0, z0), z0)
			var b := Vector3(x0, _terrain_height(x0, z1), z1)
			var c := Vector3(x1, _terrain_height(x1, z0), z0)
			var d := Vector3(x1, _terrain_height(x1, z1), z1)
			# Clockwise from above: front-facing terrain with upward generated normals.
			surface.add_vertex(a)
			surface.add_vertex(c)
			surface.add_vertex(b)
			surface.add_vertex(c)
			surface.add_vertex(d)
			surface.add_vertex(b)
	surface.generate_normals()
	return surface.commit()

func _build_forest_stream() -> void:
	var stream_root := Node3D.new()
	stream_root.name = "WesternForestStream"
	add_child(stream_root)
	var water_material := StandardMaterial3D.new()
	water_material.albedo_color = Color(0.045, 0.12, 0.17, 0.82)
	water_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water_material.roughness = 0.28
	water_material.metallic = 0.08
	var banks_material := StandardMaterial3D.new()
	banks_material.albedo_color = Color(0.075, 0.095, 0.082)
	banks_material.roughness = 1.0
	for segment_index in range(12):
		var z0 := 3.0 - float(segment_index) * 3.5
		var z1 := z0 - 3.5
		var x0 := -24.0 + sin((z0 + 18.0) * 0.12) * 3.0
		var x1 := -24.0 + sin((z1 + 18.0) * 0.12) * 3.0
		var start := Vector2(x0, z0)
		var finish := Vector2(x1, z1)
		var delta := finish - start
		var length := delta.length()
		var mid_x := (x0 + x1) * 0.5
		var mid_z := (z0 + z1) * 0.5
		var water := MeshInstance3D.new()
		water.name = "StreamWater_%02d" % segment_index
		var water_mesh := BoxMesh.new()
		water_mesh.size = Vector3(0.92, 0.035, length + 0.12)
		water_mesh.material = water_material
		water.mesh = water_mesh
		water.position = Vector3(mid_x, _terrain_height(mid_x, mid_z) + 0.10, mid_z)
		water.rotation.y = atan2(delta.x, delta.y)
		stream_root.add_child(water)
		# Two raised shoulders frame the narrow water ribbon. Their positions
		# sample the terrain independently so the banks sit on the channel edges.
		var bank_normal := Vector2(delta.y, -delta.x).normalized()
		for bank_side in [-1.0, 1.0]:
			var bank_offset: Vector2 = bank_normal * bank_side * 0.86
			var bank_x: float = mid_x + bank_offset.x
			var bank_z: float = mid_z + bank_offset.y
			var bank := MeshInstance3D.new()
			bank.name = "StreamBank_%02d_%s" % [segment_index, "L" if bank_side < 0.0 else "R"]
			var bank_mesh := BoxMesh.new()
			bank_mesh.size = Vector3(0.68, 0.075, length + 0.22)
			bank_mesh.material = banks_material
			bank.mesh = bank_mesh
			bank.position = Vector3(bank_x, _terrain_height(bank_x, bank_z) + 0.025, bank_z)
			bank.rotation.y = atan2(delta.x, delta.y)
			stream_root.add_child(bank)


func _build_stream_crossing() -> void:
	# A low, walkable stone-and-timber bridge gives the western search route
	# a physical crossing instead of leaving the stream as disconnected scenery.
	var stream_center_x := -24.0 + sin((-20.0 + 18.0) * 0.12) * 3.0
	var bridge_y := _terrain_height(stream_center_x, -20.0) + 0.10
	var bridge := StaticBody3D.new()
	bridge.name = "OldStoneStreamBridge"
	bridge.position = Vector3(stream_center_x, bridge_y, -20.0)
	add_child(bridge)

	var stone_material := StandardMaterial3D.new()
	stone_material.albedo_color = Color(0.105, 0.12, 0.13)
	stone_material.roughness = 0.96
	var timber_material := StandardMaterial3D.new()
	timber_material.albedo_color = Color(0.16, 0.115, 0.075)
	timber_material.roughness = 0.92
	var deck_mesh := BoxMesh.new()
	deck_mesh.size = Vector3(10.4, 0.24, 2.45)
	deck_mesh.material = stone_material
	var deck := MeshInstance3D.new()
	deck.name = "BridgeDeck"
	deck.mesh = deck_mesh
	bridge.add_child(deck)
	var deck_collision := CollisionShape3D.new()
	deck_collision.name = "BridgeWalkableCollision"
	var deck_shape := BoxShape3D.new()
	deck_shape.size = deck_mesh.size
	deck_collision.shape = deck_shape
	bridge.add_child(deck_collision)

	# A single MultiMesh adds separated worn pavers over the solid collision
	# deck, keeping the bridge readable without seven separate draw calls.
	var paver_mesh := BoxMesh.new()
	paver_mesh.size = Vector3(1.42, 0.08, 2.22)
	var paver_material := StandardMaterial3D.new()
	paver_material.albedo_color = Color(0.22, 0.235, 0.24)
	paver_material.roughness = 1.0
	paver_material.vertex_color_use_as_albedo = true
	paver_mesh.material = paver_material
	var pavers := MultiMesh.new()
	pavers.transform_format = MultiMesh.TRANSFORM_3D
	pavers.use_colors = true
	pavers.mesh = paver_mesh
	pavers.instance_count = 7
	for paver_index in range(7):
		var paver_x := -4.44 + float(paver_index) * 1.48
		pavers.set_instance_transform(paver_index, Transform3D(Basis.IDENTITY, Vector3(paver_x, 0.18, 0.0)))
		var shade := 0.88 + float((paver_index * 3) % 5) * 0.045
		pavers.set_instance_color(paver_index, Color(shade, shade, shade * 1.02, 1.0))
	var paver_visual := MultiMeshInstance3D.new()
	paver_visual.name = "BridgeStonePavers"
	paver_visual.multimesh = pavers
	bridge.add_child(paver_visual)

	var rail_mesh := BoxMesh.new()
	rail_mesh.size = Vector3(10.1, 0.13, 0.16)
	rail_mesh.material = timber_material
	for side in [-1.0, 1.0]:
		var rail := MeshInstance3D.new()
		rail.name = "BridgeRail_%s" % ("West" if side < 0.0 else "East")
		rail.mesh = rail_mesh
		rail.position = Vector3(0.0, 0.72, side * 1.08)
		bridge.add_child(rail)
		var rail_collision := CollisionShape3D.new()
		rail_collision.name = "BridgeRailCollision_%s" % ("West" if side < 0.0 else "East")
		var rail_shape := BoxShape3D.new()
		rail_shape.size = rail_mesh.size
		rail_collision.shape = rail_shape
		rail_collision.position = rail.position
		bridge.add_child(rail_collision)

	var post_mesh := BoxMesh.new()
	post_mesh.size = Vector3(0.18, 0.78, 0.18)
	post_mesh.material = timber_material
	for post_x in [-4.65, -1.55, 1.55, 4.65]:
		for side in [-1.0, 1.0]:
			var post := MeshInstance3D.new()
			post.name = "BridgePost_%s_%s" % [str(post_x), "W" if side < 0.0 else "E"]
			post.mesh = post_mesh
			post.position = Vector3(post_x, 0.38, side * 1.08)
			bridge.add_child(post)

	var pier_mesh := BoxMesh.new()
	pier_mesh.size = Vector3(0.72, 0.82, 1.95)
	pier_mesh.material = stone_material
	for pier_x in [-3.2, 3.2]:
		var pier := MeshInstance3D.new()
		pier.name = "BridgeSupport_%s" % str(pier_x)
		pier.mesh = pier_mesh
		pier.position = Vector3(pier_x, -0.49, 0.0)
		bridge.add_child(pier)

	# Warm, low-cost marker lanterns make the crossing readable in the
	# moonlit forest without adding real-time point lights.
	var lantern_post_mesh := CylinderMesh.new()
	lantern_post_mesh.top_radius = 0.055
	lantern_post_mesh.bottom_radius = 0.085
	lantern_post_mesh.height = 1.25
	lantern_post_mesh.radial_segments = 6
	lantern_post_mesh.material = timber_material
	var lantern_glow_mesh := SphereMesh.new()
	lantern_glow_mesh.radius = 0.13
	lantern_glow_mesh.height = 0.26
	lantern_glow_mesh.radial_segments = 8
	lantern_glow_mesh.rings = 4
	var lantern_glow_material := StandardMaterial3D.new()
	lantern_glow_material.albedo_color = Color(0.72, 0.43, 0.18)
	lantern_glow_material.emission_enabled = true
	lantern_glow_material.emission = Color(0.9, 0.34, 0.08) * 0.65
	lantern_glow_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lantern_glow_mesh.material = lantern_glow_material
	for end_x in [-4.55, 4.55]:
		for side in [-1.0, 1.0]:
			var lantern_post := MeshInstance3D.new()
			lantern_post.name = "BridgeLanternPost_%s_%s" % [str(end_x), "W" if side < 0.0 else "E"]
			lantern_post.mesh = lantern_post_mesh
			lantern_post.position = Vector3(end_x, 0.64, side * 1.42)
			bridge.add_child(lantern_post)
			var lantern_glow := MeshInstance3D.new()
			lantern_glow.name = "BridgeLanternGlow_%s_%s" % [str(end_x), "W" if side < 0.0 else "E"]
			lantern_glow.mesh = lantern_glow_mesh
			lantern_glow.position = Vector3(end_x, 1.36, side * 1.42)
			bridge.add_child(lantern_glow)


func _build_ground_accents() -> void:
	# A single MultiMesh keeps the small ground stones to one mesh instance,
	# adding foreground scale cues without dozens of separate draw calls.
	var stone_mesh := SphereMesh.new()
	stone_mesh.radius = 0.5
	stone_mesh.height = 1.0
	stone_mesh.radial_segments = 7
	stone_mesh.rings = 4
	var stone_material := StandardMaterial3D.new()
	stone_material.albedo_color = Color(0.105, 0.13, 0.19)
	stone_material.roughness = 1.0
	stone_mesh.material = stone_material

	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = stone_mesh
	multimesh.instance_count = 54

	var rng := RandomNumberGenerator.new()
	rng.seed = 61309
	var placed := 0
	var attempts := 0
	while placed < multimesh.instance_count and attempts < 240:
		attempts += 1
		var x := rng.randf_range(-34.0, 34.0)
		var z := rng.randf_range(-34.0, 5.0)
		var point := Vector2(x, z)
		# Keep the spawn clearing, main approach and known clue locations clear.
		if point.length() < 7.0:
			continue
		if absf(x) < 2.8 and z < -3.0 and z > -23.0:
			continue
		if point.distance_to(Vector2(4.0, -5.0)) < 2.4:
			continue
		if point.distance_to(Vector2(-7.0, -15.0)) < 2.4:
			continue
		if _is_near_forest_route(point, 1.9):
			continue
		var scale := Vector3(rng.randf_range(0.18, 0.42), rng.randf_range(0.035, 0.075), rng.randf_range(0.14, 0.34))
		var rotation := Vector3(rng.randf_range(-0.12, 0.12), rng.randf_range(0.0, TAU), rng.randf_range(-0.12, 0.12))
		var basis := Basis.from_euler(rotation).scaled(scale)
		multimesh.set_instance_transform(placed, Transform3D(basis, Vector3(x, _terrain_height(x, z) + scale.y * 0.45, z)))
		var shade := rng.randf_range(0.82, 1.12)
		multimesh.set_instance_color(placed, Color(shade, shade, shade * rng.randf_range(1.0, 1.12), 1.0))
		placed += 1

	multimesh.instance_count = placed
	var accents := MultiMeshInstance3D.new()
	accents.name = "GroundStoneAccents"
	accents.multimesh = multimesh
	add_child(accents)

func _build_atmosphere_details() -> void:
	# Small emissive motes provide a quiet sense of depth without costly
	# per-particle lights or a heavy post-processing effect on mobile.
	var mote_materials: Array[StandardMaterial3D] = []
	for tint in [Color(0.30, 0.48, 0.92), Color(0.72, 0.55, 0.34)]:
		var material := StandardMaterial3D.new()
		material.albedo_color = tint
		material.emission_enabled = true
		material.emission = tint * 0.42
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mote_materials.append(material)

	var rng := RandomNumberGenerator.new()
	rng.seed = 90217
	for i in range(18):
		var mote := MeshInstance3D.new()
		mote.name = "AmbientMote"
		var mesh := SphereMesh.new()
		mesh.radius = rng.randf_range(0.018, 0.032)
		mesh.height = mesh.radius * 2.0
		mesh.radial_segments = 6
		mesh.rings = 4
		mesh.material = mote_materials[i % mote_materials.size()]
		mote.mesh = mesh
		var mote_x := rng.randf_range(-17.0, 17.0)
		var mote_z := rng.randf_range(-27.0, 5.0)
		var home := Vector3(mote_x, _terrain_height(mote_x, mote_z) + rng.randf_range(0.35, 2.8), mote_z)
		mote.position = home
		mote.set_meta("mote_home", home)
		mote.set_meta("mote_phase", rng.randf_range(0.0, TAU))
		mote.set_meta("mote_drift", rng.randf_range(0.08, 0.28))
		mote.add_to_group("ambient_motes")
		add_child(mote)

	# A single low-energy warm light gives the watchtower approach a calm
	# visual anchor against the cool forest palette. It is not an interactable.
	var waylight := OmniLight3D.new()
	waylight.name = "DistantWaylight"
	waylight.position = Vector3(1.8, _terrain_height(1.8, -10.2) + 1.15, -10.2)
	waylight.light_color = Color(0.82, 0.57, 0.34)
	waylight.light_energy = 0.32
	waylight.omni_range = 5.5
	waylight.shadow_enabled = false
	add_child(waylight)

func _build_forest_trails() -> void:
	# Authored route ribbons establish a readable old-road spine and short
	# discovery spurs. Each route span is split into short pieces so the surface
	# follows the same height field as the terrain instead of bridging ridges.
	forest_trail_segments.clear()
	var routes: Array = [
		[Vector2(0.0, 2.0), Vector2(0.8, -3.0), Vector2(-1.2, -7.0), Vector2(-2.0, -10.0), Vector2(-2.7, -15.0), Vector2(-4.2, -21.0), Vector2(-5.5, -28.0), Vector2(-4.0, -38.0)],
		[Vector2(0.4, -1.5), Vector2(2.4, -3.2), Vector2(4.0, -5.0), Vector2(8.0, -6.8), Vector2(14.0, -9.0)],
		[Vector2(-1.5, -9.0), Vector2(-4.5, -12.8), Vector2(-7.0, -15.0), Vector2(-12.0, -17.0), Vector2(-18.0, -20.0)],
		[Vector2(-1.0, -20.0), Vector2(6.0, -23.5), Vector2(11.0, -25.0), Vector2(16.0, -27.0)],
		[Vector2(-2.0, -30.0), Vector2(-0.5, -33.0), Vector2(1.0, -35.0)],
		[Vector2(0.0, 1.0), Vector2(-5.0, -1.5), Vector2(-9.0, -2.5), Vector2(-13.0, -4.0)],
		# Western trace route now reaches a deliberate crossing over the stream.
		[Vector2(-18.0, -20.0), Vector2(-20.5, -20.0), Vector2(-24.7, -20.0), Vector2(-29.0, -20.0), Vector2(-33.0, -17.0)],
		# Separate southbound route toward the forest's eventual Edrath-side exit.
		[Vector2(0.0, 2.0), Vector2(1.2, 7.0), Vector2(3.4, 13.0), Vector2(4.8, 20.0), Vector2(3.6, 27.0), Vector2(1.5, 34.0), Vector2(0.0, 41.0)]
	]
	var trail_root := Node3D.new()
	trail_root.name = "AuthoredForestTrails"
	add_child(trail_root)

	var road_material := StandardMaterial3D.new()
	road_material.albedo_color = Color(0.105, 0.105, 0.105)
	road_material.roughness = 1.0
	var side_material := StandardMaterial3D.new()
	side_material.albedo_color = Color(0.082, 0.105, 0.092)
	side_material.roughness = 1.0

	for route_index in range(routes.size()):
		var route: Array = routes[route_index]
		var route_width := 2.45 if route_index == 0 else (2.0 if route_index >= 6 else 1.55)
		for point_index in range(route.size() - 1):
			var start: Vector2 = route[point_index]
			var finish: Vector2 = route[point_index + 1]
			var delta := finish - start
			var segment_length := delta.length()
			if segment_length < 0.1:
				continue
			# Keep the full authored span for efficient tree/prop clearance tests.
			forest_trail_segments.append(Vector4(start.x, start.y, finish.x, finish.y))
			var pieces := maxi(1, int(ceil(segment_length / 1.5)))
			for piece_index in range(pieces):
				var t0 := float(piece_index) / float(pieces)
				var t1 := float(piece_index + 1) / float(pieces)
				var piece_start := start.lerp(finish, t0)
				var piece_finish := start.lerp(finish, t1)
				var piece_delta := piece_finish - piece_start
				var piece_length := piece_delta.length()
				var midpoint := (piece_start + piece_finish) * 0.5
				var segment := MeshInstance3D.new()
				segment.name = "Trail_%02d_%02d_%02d" % [route_index, point_index, piece_index]
				var strip := BoxMesh.new()
				strip.size = Vector3(route_width, 0.045, piece_length + 0.10)
				strip.material = road_material if route_index == 0 else side_material
				segment.mesh = strip
				segment.position = Vector3(midpoint.x, _terrain_height(midpoint.x, midpoint.y) + 0.045, midpoint.y)
				segment.rotation.y = atan2(piece_delta.x, piece_delta.y)
				trail_root.add_child(segment)

func _is_near_forest_route(point: Vector2, clearance: float) -> bool:
	for segment in forest_trail_segments:
		var start := Vector2(segment.x, segment.y)
		var finish := Vector2(segment.z, segment.w)
		var delta := finish - start
		var length_squared := delta.length_squared()
		if length_squared <= 0.0001:
			continue
		var t := clampf((point - start).dot(delta) / length_squared, 0.0, 1.0)
		var closest := start + delta * t
		if point.distance_to(closest) < clearance:
			return true
	return false


func _build_tree_line() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 41027
	var placed := 0
	var attempts := 0
	while placed < 42 and attempts < 420:
		attempts += 1
		var x := rng.randf_range(-38.0, 38.0)
		var z := rng.randf_range(-38.0, 38.0)
		var point := Vector2(x, z)
		if point.length() < 8.0:
			continue
		if _is_near_forest_route(point, 3.2):
			continue
		var story_anchors: Array[Vector2] = [
			Vector2(4.0, -5.0), Vector2(-7.0, -15.0), Vector2(0.0, -12.0),
			Vector2(4.5, -16.0), Vector2(-5.5, -28.0), Vector2(-13.0, -4.0),
			Vector2(14.0, -9.0), Vector2(-18.0, -20.0), Vector2(16.0, -27.0),
			Vector2(1.0, -35.0)
		]
		var blocks_anchor := false
		for anchor in story_anchors:
			if point.distance_to(anchor) < 3.0:
				blocks_anchor = true
				break
		if blocks_anchor:
			continue
		var tree_height := rng.randf_range(3.0, 4.5)
		var trunk_body := StaticBody3D.new()
		trunk_body.position = Vector3(x, _terrain_height(x, z), z)
		var trunk_collision := CollisionShape3D.new()
		var trunk_shape := CylinderShape3D.new()
		trunk_shape.radius = 0.34
		trunk_shape.height = tree_height
		trunk_collision.shape = trunk_shape
		trunk_collision.position.y = tree_height * 0.5
		trunk_body.add_child(trunk_collision)
		add_child(trunk_body)
		var tree_visual := Node3D.new()
		tree_visual.name = "WindSwayTree"
		tree_visual.position = Vector3(x, _terrain_height(x, z), z)
		tree_visual.set_meta("wind_phase", rng.randf_range(0.0, TAU))
		tree_visual.set_meta("wind_strength", rng.randf_range(0.008, 0.018))
		tree_visual.add_to_group("wind_sway")
		var trunk := MeshInstance3D.new()
		var trunk_mesh := CylinderMesh.new()
		trunk_mesh.top_radius = 0.22
		trunk_mesh.bottom_radius = 0.34
		trunk_mesh.height = tree_height
		var bark := StandardMaterial3D.new()
		bark.albedo_color = Color(0.16, 0.12, 0.095)
		trunk_mesh.material = bark
		trunk.mesh = trunk_mesh
		trunk.position.y = trunk_mesh.height * 0.5
		tree_visual.add_child(trunk)

		var crown := MeshInstance3D.new()
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = rng.randf_range(1.15, 1.75)
		crown_mesh.height = crown_mesh.radius * rng.randf_range(1.45, 2.0)
		var leaves := StandardMaterial3D.new()
		var leaf_tone := rng.randf_range(-0.012, 0.018)
		leaves.albedo_color = Color(0.045 + leaf_tone, 0.082 + leaf_tone, 0.135 + leaf_tone * 0.5)
		leaves.roughness = 1.0
		crown_mesh.material = leaves
		crown.mesh = crown_mesh
		# Break the repeated ball-like silhouette without adding extra draw calls.
		crown.scale = Vector3(rng.randf_range(0.78, 1.22), rng.randf_range(0.82, 1.28), rng.randf_range(0.78, 1.18))
		crown.rotation = Vector3(rng.randf_range(-0.12, 0.12), rng.randf_range(0.0, TAU), rng.randf_range(-0.12, 0.12))
		crown.position = Vector3(rng.randf_range(-0.22, 0.22), tree_height + rng.randf_range(0.45, 0.95), rng.randf_range(-0.22, 0.22))
		tree_visual.add_child(crown)
		add_child(tree_visual)
		placed += 1


func _build_forest_understory() -> void:
	# Static forest-floor dressing uses two MultiMeshes rather than hundreds of
	# individual MeshInstance3D nodes. It has no per-frame processing or collision.
	var rng := RandomNumberGenerator.new()
	rng.seed = 731904
	var fern_root := MultiMeshInstance3D.new()
	fern_root.name = "ForestUnderstoryFerns"
	var fern_mesh := _create_understory_fern_mesh()
	var fern_material := StandardMaterial3D.new()
	fern_material.albedo_color = Color(0.075, 0.16, 0.115)
	fern_material.roughness = 1.0
	fern_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	fern_mesh.surface_set_material(0, fern_material)
	var fern_multimesh := MultiMesh.new()
	fern_multimesh.transform_format = MultiMesh.TRANSFORM_3D
	fern_multimesh.mesh = fern_mesh
	fern_multimesh.instance_count = 96
	for index in range(fern_multimesh.instance_count):
		var point := _sample_understory_point(rng)
		var fern_height := rng.randf_range(0.62, 1.18)
		var transform := Transform3D(Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3.ONE * fern_height), Vector3(point.x, _terrain_height(point.x, point.y) + 0.015, point.y))
		fern_multimesh.set_instance_transform(index, transform)
	fern_root.multimesh = fern_multimesh
	add_child(fern_root)

	var stone_root := MultiMeshInstance3D.new()
	stone_root.name = "ForestUnderstoryStones"
	var stone_mesh := SphereMesh.new()
	stone_mesh.radius = 0.5
	stone_mesh.height = 1.0
	stone_mesh.radial_segments = 7
	stone_mesh.rings = 4
	var stone_material := StandardMaterial3D.new()
	stone_material.albedo_color = Color(0.16, 0.18, 0.19)
	stone_material.roughness = 1.0
	stone_mesh.material = stone_material
	var stone_multimesh := MultiMesh.new()
	stone_multimesh.transform_format = MultiMesh.TRANSFORM_3D
	stone_multimesh.mesh = stone_mesh
	stone_multimesh.instance_count = 72
	for index in range(stone_multimesh.instance_count):
		var point := _sample_understory_point(rng)
		var scale_x := rng.randf_range(0.22, 0.58)
		var scale_y := rng.randf_range(0.12, 0.3)
		var scale_z := rng.randf_range(0.2, 0.5)
		var basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(scale_x, scale_y, scale_z))
		var transform := Transform3D(basis, Vector3(point.x, _terrain_height(point.x, point.y) + scale_y * 0.34, point.y))
		stone_multimesh.set_instance_transform(index, transform)
	stone_root.multimesh = stone_multimesh
	add_child(stone_root)


func _sample_understory_point(rng: RandomNumberGenerator) -> Vector2:
	for attempt in range(80):
		var point := Vector2(rng.randf_range(-40.0, 40.0), rng.randf_range(-40.0, 40.0))
		if point.length() < 8.5:
			continue
		if _is_near_forest_route(point, 2.65):
			continue
		# Keep the western stream ribbon, bridge approaches and authored clues legible.
		var stream_x := -24.0 + sin((point.y + 18.0) * 0.12) * 3.0
		if absf(point.x - stream_x) < 2.1:
			continue
		var anchors: Array[Vector2] = [
			Vector2(4.0, -5.0), Vector2(-7.0, -15.0), Vector2(0.0, -12.0),
			Vector2(4.5, -16.0), Vector2(-5.5, -28.0), Vector2(-13.0, -4.0),
			Vector2(14.0, -9.0), Vector2(-18.0, -20.0), Vector2(16.0, -27.0),
			Vector2(1.0, -35.0), Vector2(0.0, 1.0)
		]
		var near_anchor := false
		for anchor in anchors:
			if point.distance_to(anchor) < 3.1:
				near_anchor = true
				break
		if near_anchor:
			continue
		return point
	return Vector2(36.0, 36.0)


func _create_understory_fern_mesh() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Three folded, pointed fronds form one inexpensive crossed-leaf silhouette.
	for blade_index in range(3):
		var angle := TAU * float(blade_index) / 3.0
		var direction := Vector3(cos(angle), 0.0, sin(angle))
		var side := Vector3(-direction.z, 0.0, direction.x)
		var base := Vector3.ZERO
		var shoulder := direction * 0.31 + Vector3.UP * 0.29
		var tip := direction * 0.18 + Vector3.UP * 0.78
		var left := shoulder - side * 0.14
		var right := shoulder + side * 0.14
		surface.add_vertex(base)
		surface.add_vertex(left)
		surface.add_vertex(tip)
		surface.add_vertex(base)
		surface.add_vertex(tip)
		surface.add_vertex(right)
	surface.generate_normals()
	return surface.commit()


func _build_landmark(at: Vector3, landmark_name: String, tint: Color) -> StaticBody3D:
	var tower := StaticBody3D.new()
	tower.set_script(INTERACTABLE_SCRIPT)
	tower.set("display_name", landmark_name)
	tower.set("description", "The watchtower door is sealed, but a weathered map case is fixed beside it. Its markings show a route toward Edrath — and a second path that has been scratched away.")
	tower.set("interaction_enabled", false)
	tower.add_to_group("interactables")
	tower.position = at
	var body := MeshInstance3D.new()
	var block := BoxMesh.new()
	block.size = Vector3(3.0, 5.0, 3.0)
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.95
	block.material = material
	body.mesh = block
	body.position.y = 2.5
	tower.add_child(body)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(3.0, 5.0, 3.0)
	collision.shape = shape
	collision.position.y = 2.5
	tower.add_child(collision)
	var marker_label := Label3D.new()
	marker_label.name = "MarkerLabel"
	marker_label.text = "?"
	marker_label.position = Vector3(0, 6.1, 0)
	marker_label.font_size = 42
	marker_label.modulate = Color(0.92, 0.78, 0.48)
	tower.add_child(marker_label)
	add_child(tower)
	var sign := Label3D.new()
	sign.text = landmark_name
	sign.position = at + Vector3(0, 5.4, 0)
	sign.font_size = 32
	sign.modulate = Color(0.82, 0.82, 0.75)
	add_child(sign)
	return tower

func _build_stairwell(at: Vector3) -> StaticBody3D:
	var entrance := StaticBody3D.new()
	entrance.name = "SealedStairwell"
	entrance.set_script(INTERACTABLE_SCRIPT)
	entrance.set("display_name", "Sealed Stairwell")
	entrance.set("description", "The map's second mark matches this stone entrance. A narrow stair descends beneath the watchtower. The old stone seal gives way with a low groan, revealing cold air and a faint lighthouse symbol carved into the threshold.")
	entrance.set("interaction_enabled", false)
	entrance.add_to_group("interactables")
	entrance.position = at

	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color(0.24, 0.25, 0.23)
	stone.roughness = 1.0
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.018, 0.025, 0.028)
	dark.roughness = 1.0

	for side in [-1.0, 1.0]:
		var post := MeshInstance3D.new()
		var post_mesh := BoxMesh.new()
		post_mesh.size = Vector3(0.55, 2.2, 0.7)
		post_mesh.material = stone
		post.mesh = post_mesh
		post.position = Vector3(side * 1.15, 1.1, 0)
		entrance.add_child(post)

	var lintel := MeshInstance3D.new()
	var lintel_mesh := BoxMesh.new()
	lintel_mesh.size = Vector3(2.85, 0.45, 0.85)
	lintel_mesh.material = stone
	lintel.mesh = lintel_mesh
	lintel.position = Vector3(0, 2.25, 0)
	entrance.add_child(lintel)

	var opening := MeshInstance3D.new()
	var opening_mesh := BoxMesh.new()
	opening_mesh.size = Vector3(1.65, 0.08, 0.12)
	opening_mesh.material = dark
	opening.mesh = opening_mesh
	opening.position = Vector3(0, 0.06, -0.18)
	entrance.add_child(opening)

	var collision := CollisionShape3D.new()
	var collision_shape := BoxShape3D.new()
	collision_shape.size = Vector3(2.85, 2.7, 0.85)
	collision.shape = collision_shape
	collision.position.y = 1.35
	entrance.add_child(collision)

	var marker := Label3D.new()
	marker.name = "MarkerLabel"
	marker.text = "?"
	marker.position = Vector3(0, 3.0, 0)
	marker.font_size = 42
	marker.modulate = Color(0.92, 0.78, 0.48)
	entrance.add_child(marker)
	add_child(entrance)

	var symbol := Label3D.new()
	symbol.text = "✦"
	symbol.position = at + Vector3(0, 0.18, -0.62)
	symbol.font_size = 28
	symbol.modulate = Color(0.70, 0.78, 0.76)
	add_child(symbol)
	return entrance

func _build_clue(at: Vector3, clue_name: String, description: String) -> void:
	var clue := Node3D.new()
	clue.name = clue_name.replace(" ", "")
	clue.position = at
	clue.set_script(INTERACTABLE_SCRIPT)
	clue.set("display_name", clue_name)
	clue.set("description", description)
	clue.set_meta("story_trace", true)
	clue.add_to_group("interactables")
	var marker := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.22
	mesh.height = 0.44
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.72, 0.59, 0.31)
	material.emission_enabled = true
	material.emission = Color(0.20, 0.12, 0.035)
	mesh.material = material
	marker.mesh = mesh
	marker.position.y = 0.35
	clue.add_child(marker)
	var label := Label3D.new()
	label.name = "MarkerLabel"
	label.text = "?"
	label.position.y = 1.0
	label.font_size = 42
	label.modulate = Color(0.92, 0.78, 0.48)
	clue.add_child(label)
	add_child(clue)

func _build_underground_chamber() -> void:
	var center := Vector3(0, -7.5, -45)
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color(0.19, 0.20, 0.19)
	stone.roughness = 1.0
	var floor_body := StaticBody3D.new()
	floor_body.name = "UndergroundChamberFloor"
	floor_body.position = center
	var floor_mesh := MeshInstance3D.new()
	var floor_box_mesh := BoxMesh.new()
	floor_box_mesh.size = Vector3(14, 0.5, 14)
	floor_box_mesh.material = stone
	floor_mesh.mesh = floor_box_mesh
	floor_body.add_child(floor_mesh)
	var floor_collision := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(14, 0.5, 14)
	floor_collision.shape = floor_shape
	floor_body.add_child(floor_collision)
	add_child(floor_body)
	var chamber_light := OmniLight3D.new()
	chamber_light.position = center + Vector3(0, 2.8, 0)
	chamber_light.light_color = Color(0.72, 0.79, 0.76)
	chamber_light.light_energy = 1.4
	chamber_light.omni_range = 13.0
	add_child(chamber_light)
	for data in [[Vector3(0, 2, -7), Vector3(14, 4, 0.5)], [Vector3(0, 2, 7), Vector3(14, 4, 0.5)], [Vector3(-7, 2, 0), Vector3(0.5, 4, 14)], [Vector3(7, 2, 0), Vector3(0.5, 4, 14)]]:
		var wall := StaticBody3D.new()
		wall.position = center + data[0]
		var wall_mesh := MeshInstance3D.new()
		var wall_box := BoxMesh.new()
		wall_box.size = data[1]
		wall_box.material = stone
		wall_mesh.mesh = wall_box
		wall.add_child(wall_mesh)
		var wall_collision := CollisionShape3D.new()
		var wall_shape := BoxShape3D.new()
		wall_shape.size = data[1]
		wall_collision.shape = wall_shape
		wall.add_child(wall_collision)
		add_child(wall)
	chamber_monument = Node3D.new()
	chamber_monument.name = "LighthouseMonument"
	chamber_monument.position = center + Vector3(0, 1, -2)
	chamber_monument.set_script(INTERACTABLE_SCRIPT)
	chamber_monument.set("display_name", "The Lighthouse Monument")
	chamber_monument.set("description", "A carved lighthouse symbol matches the vessel that brought you here. Six shallow impressions circle the monument. The stone feels older than the kingdom above.")
	chamber_monument.add_to_group("interactables")
	var monument_mesh := MeshInstance3D.new()
	var monument_box := BoxMesh.new()
	monument_box.size = Vector3(2, 2, 1)
	monument_box.material = stone
	monument_mesh.mesh = monument_box
	chamber_monument.add_child(monument_mesh)
	var monument_collision := CollisionShape3D.new()
	var monument_shape := BoxShape3D.new()
	monument_shape.size = Vector3(2, 2, 1)
	monument_collision.shape = monument_shape
	chamber_monument.add_child(monument_collision)
	var symbol := Label3D.new()
	symbol.text = "✦"
	symbol.position = Vector3(0, 0.2, 0.56)
	symbol.font_size = 72
	symbol.modulate = Color(0.76, 0.82, 0.78)
	chamber_monument.add_child(symbol)
	var marker := Label3D.new()
	marker.name = "MarkerLabel"
	marker.text = "?"
	marker.position.y = 1.7
	marker.font_size = 42
	marker.modulate = Color(0.92, 0.78, 0.48)
	chamber_monument.add_child(marker)
	add_child(chamber_monument)

	# Six shallow dark stone impressions circle the monument, matching its description.
	var impression_material := StandardMaterial3D.new()
	impression_material.albedo_color = Color(0.055, 0.065, 0.062)
	impression_material.roughness = 1.0
	for impression_index in range(6):
		var angle := TAU * float(impression_index) / 6.0
		var impression := MeshInstance3D.new()
		var impression_mesh := CylinderMesh.new()
		impression_mesh.top_radius = 0.22
		impression_mesh.bottom_radius = 0.22
		impression_mesh.height = 0.035
		impression_mesh.material = impression_material
		impression.mesh = impression_mesh
		impression.position = center + Vector3(cos(angle) * 2.45, 0.285, sin(angle) * 2.45)
		add_child(impression)

	chamber_inscription = Node3D.new()
	chamber_inscription.name = "SixthInscription"
	chamber_inscription.position = center + Vector3(0, 1.0, -6.45)
	chamber_inscription.set_script(INTERACTABLE_SCRIPT)
	chamber_inscription.set("display_name", "The Sixth Inscription")
	chamber_inscription.set("description", "The worn letters read: “When the final shadow crosses the sun, the world shall remember what it was made to forget.” Beneath the words, six names have been carefully erased. The cuts are old; the dust around them is not.")
	chamber_inscription.set("interaction_enabled", false)
	chamber_inscription.add_to_group("interactables")
	var inscription_plaque := MeshInstance3D.new()
	var plaque_mesh := BoxMesh.new()
	plaque_mesh.size = Vector3(3.2, 1.35, 0.22)
	plaque_mesh.material = stone
	inscription_plaque.mesh = plaque_mesh
	chamber_inscription.add_child(inscription_plaque)
	var inscription_text := Label3D.new()
	inscription_text.text = "WHEN THE FINAL SHADOW\nCROSSES THE SUN"
	inscription_text.position = Vector3(0, 0.12, 0.13)
	inscription_text.font_size = 28
	inscription_text.modulate = Color(0.76, 0.79, 0.72)
	chamber_inscription.add_child(inscription_text)
	var inscription_marker := Label3D.new()
	inscription_marker.name = "MarkerLabel"
	inscription_marker.text = "?"
	inscription_marker.position = Vector3(0, 0.95, 0.14)
	inscription_marker.font_size = 38
	inscription_marker.modulate = Color(0.92, 0.78, 0.48)
	chamber_inscription.add_child(inscription_marker)
	add_child(chamber_inscription)

	chamber_exit = Node3D.new()
	chamber_exit.name = "StairwellReturn"
	chamber_exit.position = center + Vector3(0, 0, 5.2)
	chamber_exit.set_script(INTERACTABLE_SCRIPT)
	chamber_exit.set("display_name", "Return to the Forest")
	chamber_exit.set("description", "You climb back toward the watchtower and the cold forest air.")
	chamber_exit.set("interaction_enabled", false)
	chamber_exit.add_to_group("interactables")
	var exit_marker := Label3D.new()
	exit_marker.name = "MarkerLabel"
	exit_marker.text = "↑"
	exit_marker.position.y = 1.8
	exit_marker.font_size = 52
	exit_marker.modulate = Color(0.72, 0.82, 0.78)
	chamber_exit.add_child(exit_marker)
	add_child(chamber_exit)

func _enter_underground_chamber() -> void:
	player.global_position = Vector3(0, -6, -45)
	player.velocity = Vector3.ZERO
	objective_label.text = "Objective: inspect the lighthouse symbol beneath the watchtower"
	status_label.text = "Beneath the forest"

func _return_to_forest() -> void:
	player.global_position = Vector3(4.5, 1, -11)
	player.velocity = Vector3.ZERO
	caravan_wreck.set("interaction_enabled", true)
	objective_label.text = "Objective: inspect the abandoned caravan on the trail"
	status_label.text = "Forest surface"

func _build_caravan_wreck(at: Vector3) -> void:
	caravan_wreck = Node3D.new()
	caravan_wreck.name = "AbandonedCaravan"
	caravan_wreck.position = at
	caravan_wreck.set_script(INTERACTABLE_SCRIPT)
	caravan_wreck.set("display_name", "The Abandoned Caravan")
	caravan_wreck.set("description", "A merchant cart lies broken across the trail. Its cargo has been searched, but there are no bodies and no clear signs of a struggle. A damp route ledger is pinned beneath a wheel: it marks a village absent from the watchtower map. Six small notches have been cut into the page beside the village name.")
	caravan_wreck.set("interaction_enabled", false)
	caravan_wreck.add_to_group("interactables")
	var timber := StandardMaterial3D.new()
	timber.albedo_color = Color(0.25, 0.16, 0.105)
	timber.roughness = 1.0
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color(0.16, 0.17, 0.16)
	iron.metallic = 0.35
	var bed := MeshInstance3D.new()
	var bed_mesh := BoxMesh.new()
	bed_mesh.size = Vector3(2.8, 0.22, 1.65)
	bed_mesh.material = timber
	bed.mesh = bed_mesh
	bed.position = Vector3(0, 0.82, 0)
	caravan_wreck.add_child(bed)
	for side in [-1.0, 1.0]:
		var wheel := MeshInstance3D.new()
		var wheel_mesh := CylinderMesh.new()
		wheel_mesh.top_radius = 0.48
		wheel_mesh.bottom_radius = 0.48
		wheel_mesh.height = 0.18
		wheel_mesh.material = timber
		wheel.mesh = wheel_mesh
		wheel.rotation_degrees.z = 90
		wheel.position = Vector3(side * 1.0, 0.52, 0.88)
		caravan_wreck.add_child(wheel)
	for offset in [Vector3(-0.9, 1.35, -0.45), Vector3(0.85, 1.35, -0.45), Vector3(-0.2, 1.35, 0.45)]:
		var crate := RigidBody3D.new()
		crate.name = "LooseCargoCrate"
		crate.mass = 1.8
		crate.linear_damp = 2.0
		crate.angular_damp = 3.0
		crate.position = offset
		var crate_mesh_instance := MeshInstance3D.new()
		var crate_mesh := BoxMesh.new()
		crate_mesh.size = Vector3(0.8, 0.65, 0.7)
		crate_mesh.material = timber
		crate_mesh_instance.mesh = crate_mesh
		crate.add_child(crate_mesh_instance)
		var crate_collision := CollisionShape3D.new()
		var crate_shape := BoxShape3D.new()
		crate_shape.size = Vector3(0.8, 0.65, 0.7)
		crate_collision.shape = crate_shape
		crate.add_child(crate_collision)
		caravan_wreck.add_child(crate)
	var marker := Label3D.new()
	marker.name = "MarkerLabel"
	marker.text = "?"
	marker.position = Vector3(0, 2.5, 0)
	marker.font_size = 42
	marker.modulate = Color(0.92, 0.78, 0.48)
	caravan_wreck.add_child(marker)
	add_child(caravan_wreck)
func _build_player() -> void:
	player = PLAYER_SCRIPT.new()
	player.name = "Player"
	player.process_mode = Node.PROCESS_MODE_PAUSABLE
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0, _terrain_height(0.0, 5.0) + 1.0, 5.0)
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.38
	capsule.height = 1.7
	var visual := MeshInstance3D.new()
	visual.mesh = capsule
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.28, 0.34, 0.38)
	capsule.material = material
	player.add_child(visual)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.38
	shape.height = 1.7
	collision.shape = shape
	player.add_child(collision)
	var pivot := Node3D.new()
	pivot.name = "CameraPivot"
	pivot.position.y = 0.55
	player.add_child(pivot)
	var camera := Camera3D.new()
	camera.name = "Camera3D"
	camera.far = 400.0
	camera.position = Vector3(0, 1.1, 5.2)
	camera.current = true
	pivot.add_child(camera)
	add_child(player)
	# Activate the camera only after it is inside the active scene tree.
	# Setting `current` before the player is attached can leave some mobile
	# Viewports without an active 3D camera, producing a blank/grey screen.
	camera.make_current()
	if not camera.current:
		push_error("Forest startup failed: the player camera is not current.")

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var controls := Control.new()
	controls.set_script(MOBILE_SCRIPT)
	controls.name = "MobileControls"
	controls.process_mode = Node.PROCESS_MODE_PAUSABLE
	controls.add_to_group("mobile_controls")
	layer.add_child(controls)
	player.mobile_controls = controls

	status_label = Label.new()
	status_label.position = Vector2(20, 16)
	status_label.add_theme_font_size_override("font_size", 20)
	status_label.add_theme_color_override("font_color", Color(0.9, 0.9, 0.84))
	status_label.text = "Explore the forest"
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layer.add_child(status_label)
	player.hud_label = status_label

	objective_label = Label.new()
	objective_label.position = Vector2(20, 48)
	objective_label.add_theme_font_size_override("font_size", 16)
	objective_label.add_theme_color_override("font_color", Color(0.78, 0.80, 0.76))
	objective_label.text = "Objective: inspect the two strange traces"
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layer.add_child(objective_label)

	crew_progress_label = Label.new()
	crew_progress_label.name = "CrewProgress"
	crew_progress_label.position = Vector2(20, 96)
	crew_progress_label.add_theme_font_size_override("font_size", 14)
	crew_progress_label.add_theme_color_override("font_color", Color(0.48, 0.72, 0.78))
	crew_progress_label.text = "CREW REUNITED  0/5"
	layer.add_child(crew_progress_label)

	help_label = Label.new()
	help_label.name = "ControlHint"
	help_label.text = "L STICK / WASD: MOVE   •   R STICK / SWIPE / MOUSE: LOOK"
	help_label.add_theme_font_size_override("font_size", 14)
	help_label.add_theme_color_override("font_color", Color(0.78, 0.80, 0.76))
	layer.add_child(help_label)

	view_mode_button = Button.new()
	view_mode_button.text = "B"
	view_mode_button.tooltip_text = "First-person view"
	view_mode_button.custom_minimum_size = Vector2(56, 56)
	view_mode_button.pressed.connect(_toggle_view_mode)
	layer.add_child(view_mode_button)
	view_mode_button.visible = false
	_style_face_button(view_mode_button, Color(0.66, 0.32, 0.28))

	inventory_button = Button.new()
	inventory_button.text = "X"
	inventory_button.tooltip_text = "X — View the crew members' starting inventories"
	inventory_button.custom_minimum_size = Vector2(56, 56)
	inventory_button.pressed.connect(_toggle_inventory_panel)
	layer.add_child(inventory_button)
	_style_face_button(inventory_button, Color(0.28, 0.52, 0.78))

	evidence_button = Button.new()
	evidence_button.text = "Y"
	evidence_button.tooltip_text = "Y — Review photographs and discoveries"
	evidence_button.custom_minimum_size = Vector2(56, 56)
	evidence_button.visible = false
	evidence_button.pressed.connect(_toggle_evidence_panel)
	layer.add_child(evidence_button)
	_style_face_button(evidence_button, Color(0.78, 0.62, 0.30))

	inspect_button = Button.new()
	inspect_button.text = "A"
	inspect_button.tooltip_text = "A — Inspect the nearby clue"
	inspect_button.custom_minimum_size = Vector2(56, 56)
	inspect_button.pressed.connect(player.interact)
	layer.add_child(inspect_button)
	_style_face_button(inspect_button, Color(0.34, 0.70, 0.52))

	pause_button = Button.new()
	pause_button.text = "Ⅱ"
	pause_button.tooltip_text = "Pause"
	pause_button.custom_minimum_size = Vector2(64, 56)
	pause_button.pressed.connect(_toggle_pause)
	layer.add_child(pause_button)
	_build_pause_menu(layer)
	_build_network_panel(layer)
	_build_inventory_panel(layer)
	_build_evidence_panel(layer)
	_build_barbecue_dialogue(layer)
	NetworkSession.session_state_changed.connect(_on_network_state_changed)
	NetworkSession.roster_changed.connect(_on_network_roster_changed)
	NetworkSession.transform_received.connect(_on_remote_transform_received)
	NetworkSession.chat_message_received.connect(_on_network_chat_message_received)
	_on_network_roster_changed(NetworkSession.players)

func _style_face_button(button: Button, accent: Color) -> void:
	# Muted, circular ABXY buttons keep the familiar gamepad language without
	# overpowering the forest's restrained dark-fantasy palette.
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.035, 0.055, 0.075, 0.88)
	normal.border_color = accent
	normal.border_width_left = 2
	normal.border_width_top = 2
	normal.border_width_right = 2
	normal.border_width_bottom = 2
	normal.corner_radius_top_left = 28
	normal.corner_radius_top_right = 28
	normal.corner_radius_bottom_left = 28
	normal.corner_radius_bottom_right = 28
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.10, 0.13, 0.16, 0.96)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = accent.darkened(0.58)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", normal.duplicate())
	button.add_theme_color_override("font_color", Color(0.94, 0.95, 0.97))
	button.add_theme_font_size_override("font_size", 20)

func _layout_hud() -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	var width := viewport_size.x
	var height := viewport_size.y
	var text_width := maxf(160.0, width - 190.0)
	if status_label:
		status_label.position = Vector2(20, 16)
		status_label.size = Vector2(text_width, 30)
	if objective_label:
		objective_label.position = Vector2(20, 48)
		objective_label.size = Vector2(text_width, 48)
	if crew_progress_label:
		crew_progress_label.position = Vector2(20, 98)
		crew_progress_label.size = Vector2(text_width, 24)
	if help_label:
		help_label.position = Vector2(20, height - 34.0)
		help_label.size = Vector2(maxf(140.0, width - 220.0), 26.0)
	if view_mode_button:
		view_mode_button.position = Vector2(width - 276.0, height - 188.0)
		view_mode_button.size = Vector2(56, 56)
	if pause_button:
		pause_button.position = Vector2(width - 76.0, 16)
		pause_button.size = Vector2(64, 56)
	if inventory_button:
		inventory_button.position = Vector2(width - 400.0, height - 188.0)
		inventory_button.size = Vector2(56, 56)
	if evidence_button:
		evidence_button.position = Vector2(width - 338.0, height - 250.0)
		evidence_button.size = Vector2(56, 56)
	if evidence_panel:
		var evidence_width := minf(440.0, width - 28.0)
		var evidence_height := minf(500.0, height - 32.0)
		evidence_panel.offset_left = -evidence_width * 0.5
		evidence_panel.offset_right = evidence_width * 0.5
		evidence_panel.offset_top = -evidence_height * 0.5
		evidence_panel.offset_bottom = evidence_height * 0.5
	if inspect_button:
		inspect_button.position = Vector2(width - 338.0, height - 126.0)
		inspect_button.size = Vector2(56, 56)
	if pause_panel:
		var panel_width := minf(380.0, width - 32.0)
		var panel_height := minf(380.0, height - 32.0)
		pause_panel.offset_left = -panel_width * 0.5
		pause_panel.offset_right = panel_width * 0.5
		pause_panel.offset_top = -panel_height * 0.5
		pause_panel.offset_bottom = panel_height * 0.5
	if network_panel:
		var network_width := minf(420.0, width - 28.0)
		var network_height := minf(520.0, height - 28.0)
		network_panel.offset_left = -network_width * 0.5
		network_panel.offset_right = network_width * 0.5
		network_panel.offset_top = -network_height * 0.5
		network_panel.offset_bottom = network_height * 0.5
	if inventory_panel:
		var inventory_width := minf(430.0, width - 28.0)
		var inventory_height := minf(540.0, height - 28.0)
		inventory_panel.offset_left = -inventory_width * 0.5
		inventory_panel.offset_right = inventory_width * 0.5
		inventory_panel.offset_top = -inventory_height * 0.5
		inventory_panel.offset_bottom = inventory_height * 0.5
	if barbecue_dialogue_panel:
		var dialogue_width := minf(680.0, width - 28.0)
		var dialogue_height := minf(260.0, height - 32.0)
		barbecue_dialogue_panel.offset_left = -dialogue_width * 0.5
		barbecue_dialogue_panel.offset_right = dialogue_width * 0.5
		barbecue_dialogue_panel.offset_top = -dialogue_height * 0.5
		barbecue_dialogue_panel.offset_bottom = dialogue_height * 0.5


func _build_inventory_panel(layer: CanvasLayer) -> void:
	inventory_overlay = Control.new()
	inventory_overlay.name = "CrewInventoryOverlay"
	inventory_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inventory_overlay.visible = false
	inventory_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	inventory_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(inventory_overlay)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.012, 0.02, 0.03, 0.86)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	inventory_overlay.add_child(shade)

	inventory_panel = PanelContainer.new()
	inventory_panel.name = "CrewInventoryPanel"
	inventory_panel.anchor_left = 0.5
	inventory_panel.anchor_top = 0.5
	inventory_panel.anchor_right = 0.5
	inventory_panel.anchor_bottom = 0.5
	inventory_panel.custom_minimum_size = Vector2(320, 400)
	inventory_overlay.add_child(inventory_panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 10)
	inventory_panel.add_child(layout)

	var heading := Label.new()
	heading.text = "CREW FIELD INVENTORIES"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 22)
	layout.add_child(heading)

	var note := Label.new()
	note.text = "Each member carries a different kit. Select a crew member to inspect their starting equipment."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(note)

	inventory_selector = OptionButton.new()
	var profiles: Array = CREW_LOADOUTS_SCRIPT.get_profiles()
	for profile in profiles:
		inventory_selector.add_item(str(profile.get("name", "Crew member")))
	inventory_selector.item_selected.connect(_on_inventory_member_selected)
	layout.add_child(inventory_selector)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_child(scroll)

	inventory_content = Label.new()
	inventory_content.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inventory_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inventory_content.custom_minimum_size = Vector2(270, 280)
	scroll.add_child(inventory_content)

	var close_button := Button.new()
	close_button.text = "CLOSE"
	close_button.custom_minimum_size.y = 46
	close_button.pressed.connect(_toggle_inventory_panel)
	layout.add_child(close_button)

	_refresh_inventory_panel(0)


func _toggle_inventory_panel() -> void:
	if not inventory_overlay:
		return
	inventory_overlay.visible = not inventory_overlay.visible
	if inventory_overlay.visible:
		_refresh_inventory_panel(inventory_selector.selected if inventory_selector else 0)


func _on_inventory_member_selected(index: int) -> void:
	_refresh_inventory_panel(index)


func _refresh_inventory_panel(index: int) -> void:
	if not inventory_content:
		return
	var profile: Dictionary = CREW_LOADOUTS_SCRIPT.get_profile(index)
	if profile.is_empty():
		inventory_content.text = "No crew profile is available."
		return
	var lines: Array[String] = []
	lines.append(str(profile.get("name", "Crew member")))
	lines.append(str(profile.get("role", "Expedition member")))
	lines.append("")
	lines.append("PERSONAL KIT")
	var inventory: Array = profile.get("inventory", [])
	for item_value in inventory:
		var item: Dictionary = item_value
		lines.append("• %s  ×%d" % [str(item.get("name", "Unknown item")), int(item.get("quantity", 1))])
		lines.append("  %s" % str(item.get("description", "")))
		lines.append("")
	lines.append("The whisper-link communicator is a physical prop and story device. Party voice communication is not connected in this prototype.")
	var inventory_text := ""
	for line in lines:
		inventory_text += line + "\n"
	inventory_content.text = inventory_text.strip_edges()


func _build_evidence_panel(layer: CanvasLayer) -> void:
	evidence_overlay = Control.new()
	evidence_overlay.name = "CrewEvidenceOverlay"
	evidence_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	evidence_overlay.visible = false
	evidence_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	evidence_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(evidence_overlay)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.012, 0.02, 0.03, 0.88)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	evidence_overlay.add_child(shade)

	evidence_panel = PanelContainer.new()
	evidence_panel.name = "CrewEvidencePanel"
	evidence_panel.anchor_left = 0.5
	evidence_panel.anchor_top = 0.5
	evidence_panel.anchor_right = 0.5
	evidence_panel.anchor_bottom = 0.5
	evidence_panel.custom_minimum_size = Vector2(320, 340)
	evidence_overlay.add_child(evidence_panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	evidence_panel.add_child(layout)

	var heading := Label.new()
	heading.text = "FIELD EVIDENCE"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 22)
	layout.add_child(heading)

	var note := Label.new()
	note.text = "Photographs and discoveries recorded by the expedition."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(note)

	evidence_content = Label.new()
	evidence_content.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	evidence_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	evidence_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	evidence_content.custom_minimum_size = Vector2(280, 220)
	layout.add_child(evidence_content)

	var close_button := Button.new()
	close_button.text = "CLOSE"
	close_button.custom_minimum_size.y = 46
	close_button.pressed.connect(_toggle_evidence_panel)
	layout.add_child(close_button)
	_refresh_evidence_panel()


func _record_evidence(title: String, description: String) -> void:
	for entry in evidence_entries:
		if entry.begins_with(title):
			return
	evidence_entries.append(title + "\n" + description)
	if evidence_button:
		evidence_button.visible = true
	_refresh_evidence_panel()
	status_label.text = "The Researcher has recorded a photograph for the crew's field notes."


func _refresh_evidence_panel() -> void:
	if not evidence_content:
		return
	if evidence_entries.is_empty():
		evidence_content.text = "No evidence recorded yet. Explore the forest and inspect unusual discoveries."
		return
	var report := ""
	for index in range(evidence_entries.size()):
		report += "%02d  %s\n\n" % [index + 1, evidence_entries[index]]
	evidence_content.text = report.strip_edges()


func _toggle_evidence_panel() -> void:
	if not evidence_overlay:
		return
	evidence_overlay.visible = not evidence_overlay.visible
	if evidence_overlay.visible:
		_refresh_evidence_panel()


func _build_barbecue_dialogue(layer: CanvasLayer) -> void:
	barbecue_dialogue_overlay = Control.new()
	barbecue_dialogue_overlay.name = "BarbecueDialogueOverlay"
	barbecue_dialogue_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	barbecue_dialogue_overlay.visible = false
	barbecue_dialogue_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	barbecue_dialogue_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(barbecue_dialogue_overlay)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.01, 0.015, 0.025, 0.60)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	barbecue_dialogue_overlay.add_child(shade)

	barbecue_dialogue_panel = PanelContainer.new()
	barbecue_dialogue_panel.name = "BarbecueDialoguePanel"
	barbecue_dialogue_panel.anchor_left = 0.5
	barbecue_dialogue_panel.anchor_top = 0.5
	barbecue_dialogue_panel.anchor_right = 0.5
	barbecue_dialogue_panel.anchor_bottom = 0.5
	barbecue_dialogue_panel.custom_minimum_size = Vector2(320, 220)
	barbecue_dialogue_overlay.add_child(barbecue_dialogue_panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 14)
	barbecue_dialogue_panel.add_child(layout)

	var heading := Label.new()
	heading.text = "THE REUNION"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 22)
	layout.add_child(heading)

	barbecue_dialogue_label = Label.new()
	barbecue_dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	barbecue_dialogue_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	barbecue_dialogue_label.custom_minimum_size = Vector2(280, 90)
	layout.add_child(barbecue_dialogue_label)

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 12)
	layout.add_child(actions)

	var next_button := Button.new()
	next_button.text = "CONTINUE"
	next_button.custom_minimum_size = Vector2(150, 48)
	next_button.pressed.connect(_advance_barbecue_dialogue)
	actions.add_child(next_button)

	var skip_button := Button.new()
	skip_button.text = "SKIP"
	skip_button.custom_minimum_size = Vector2(100, 48)
	skip_button.pressed.connect(_skip_barbecue_dialogue)
	actions.add_child(skip_button)


func _start_barbecue_dialogue() -> void:
	barbecue_dialogue_lines = [
		"THE ORGANISER: Everyone accounted for?",
		"THE PILOT: All six. Though the lighthouse may have had a different opinion.",
		"THE VETERAN: I've had worse landings. Not many.",
		"THE NEGOTIATOR: We survived. The contract still expects us in Edrath.",
		"THE RESEARCHER: Before we move, compare what each of us saw. Some details don't match.",
		"THE UNPREDICTABLE ONE: Can we do that after eating? I didn't survive the sky to skip dinner.",
		"THE ORGANISER: Eat first. Then we find the road."
	]
	barbecue_dialogue_index = 0
	barbecue_dialogue_overlay.visible = true
	_show_barbecue_dialogue_line()


func _show_barbecue_dialogue_line() -> void:
	if barbecue_dialogue_index < 0 or barbecue_dialogue_index >= barbecue_dialogue_lines.size():
		barbecue_dialogue_overlay.visible = false
		return
	barbecue_dialogue_label.text = barbecue_dialogue_lines[barbecue_dialogue_index]


func _advance_barbecue_dialogue() -> void:
	barbecue_dialogue_index += 1
	if barbecue_dialogue_index >= barbecue_dialogue_lines.size():
		barbecue_dialogue_overlay.visible = false
		status_label.text = "A quiet meal, a little laughter, and six people still travelling together."
	else:
		_show_barbecue_dialogue_line()


func _skip_barbecue_dialogue() -> void:
	barbecue_dialogue_overlay.visible = false
	status_label.text = "The crew finishes the meal and prepares to continue."


func _build_pause_menu(layer: CanvasLayer) -> void:
	pause_overlay = Control.new()
	pause_overlay.name = "PauseOverlay"
	pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.visible = false
	pause_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	pause_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(pause_overlay)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.015, 0.025, 0.03, 0.82)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	pause_overlay.add_child(shade)

	pause_panel = PanelContainer.new()
	pause_panel.anchor_left = 0.5
	pause_panel.anchor_top = 0.5
	pause_panel.anchor_right = 0.5
	pause_panel.anchor_bottom = 0.5
	pause_panel.custom_minimum_size = Vector2(280, 300)
	pause_overlay.add_child(pause_panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 14)
	pause_panel.add_child(layout)

	var heading := Label.new()
	heading.text = "PAUSED"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 28)
	layout.add_child(heading)

	var settings_title := Label.new()
	settings_title.text = "Camera sensitivity"
	layout.add_child(settings_title)

	sensitivity_slider = HSlider.new()
	sensitivity_slider.min_value = 0.001
	sensitivity_slider.max_value = 0.006
	sensitivity_slider.step = 0.00025
	sensitivity_slider.value = player.look_sensitivity
	sensitivity_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sensitivity_slider.value_changed.connect(_on_sensitivity_changed)
	layout.add_child(sensitivity_slider)

	sensitivity_value_label = Label.new()
	sensitivity_value_label.text = "%.4f" % player.look_sensitivity
	sensitivity_value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(sensitivity_value_label)

	var resume := Button.new()
	resume.text = "RESUME"
	resume.custom_minimum_size.y = 48
	resume.pressed.connect(_resume_game)
	layout.add_child(resume)

	var multiplayer_button := Button.new()
	multiplayer_button.text = "PRIVATE CREW SESSION"
	multiplayer_button.custom_minimum_size.y = 48
	multiplayer_button.pressed.connect(_open_network_panel)
	layout.add_child(multiplayer_button)

	var restart := Button.new()
	restart.text = "RESTART FOREST SLICE"
	restart.custom_minimum_size.y = 48
	restart.pressed.connect(_restart_slice)
	layout.add_child(restart)

	var note := Label.new()
	note.text = "Progress is not saved in this prototype."
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(note)


func _build_network_panel(layer: CanvasLayer) -> void:
	network_panel = PanelContainer.new()
	network_panel.name = "PrivateSessionPanel"
	network_panel.anchor_left = 0.5
	network_panel.anchor_top = 0.5
	network_panel.anchor_right = 0.5
	network_panel.anchor_bottom = 0.5
	network_panel.custom_minimum_size = Vector2(320, 560)
	network_panel.visible = false
	network_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	pause_overlay.add_child(network_panel)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	network_panel.add_child(scroll)

	var layout := VBoxContainer.new()
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_theme_constant_override("separation", 10)
	scroll.add_child(layout)

	var heading := Label.new()
	heading.text = "PRIVATE CREW SESSION"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 22)
	layout.add_child(heading)

	var explanation := Label.new()
	explanation.text = "Host on this device, or join a host on the same Wi-Fi network."
	explanation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(explanation)

	var name_title := Label.new()
	name_title.text = "Crew name"
	layout.add_child(name_title)
	network_name_input = LineEdit.new()
	network_name_input.placeholder_text = "Your player name"
	network_name_input.text = NetworkSession.local_player_name
	network_name_input.max_length = 20
	layout.add_child(network_name_input)

	var address_title := Label.new()
	address_title.text = "Host address (for joining)"
	layout.add_child(address_title)
	network_address_input = LineEdit.new()
	network_address_input.placeholder_text = "Example: 192.168.1.10"
	network_address_input.text = ""
	layout.add_child(network_address_input)

	var port_title := Label.new()
	port_title.text = "UDP port"
	layout.add_child(port_title)
	network_port_input = SpinBox.new()
	network_port_input.min_value = NetworkSession.MIN_PORT
	network_port_input.max_value = NetworkSession.MAX_PORT
	network_port_input.step = 1
	network_port_input.value = NetworkSession.DEFAULT_PORT
	layout.add_child(network_port_input)

	var host_button := Button.new()
	host_button.text = "HOST PRIVATE SESSION"
	host_button.custom_minimum_size.y = 44
	host_button.pressed.connect(_on_host_session_pressed)
	layout.add_child(host_button)

	var join_button := Button.new()
	join_button.text = "JOIN SESSION"
	join_button.custom_minimum_size.y = 44
	join_button.pressed.connect(_on_join_session_pressed)
	layout.add_child(join_button)

	var leave_button := Button.new()
	leave_button.text = "LEAVE SESSION"
	leave_button.custom_minimum_size.y = 40
	leave_button.pressed.connect(_on_leave_session_pressed)
	layout.add_child(leave_button)

	network_status_label = Label.new()
	network_status_label.text = "Offline — no session"
	network_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(network_status_label)

	network_roster_label = Label.new()
	network_roster_label.text = "CREW  0/6"
	network_roster_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(network_roster_label)

	var chat_heading := Label.new()
	chat_heading.text = "CREW TEXT CHAT"
	chat_heading.add_theme_font_size_override("font_size", 16)
	layout.add_child(chat_heading)

	network_chat_log = Label.new()
	network_chat_log.text = "Messages appear here when your crew connects."
	network_chat_log.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	network_chat_log.custom_minimum_size = Vector2(0, 96)
	layout.add_child(network_chat_log)

	var chat_row := HBoxContainer.new()
	layout.add_child(chat_row)
	network_chat_input = LineEdit.new()
	network_chat_input.placeholder_text = "Message your crew..."
	network_chat_input.max_length = 180
	network_chat_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	network_chat_input.text_submitted.connect(_on_network_chat_submitted)
	chat_row.add_child(network_chat_input)

	var chat_send_button := Button.new()
	chat_send_button.text = "SEND"
	chat_send_button.pressed.connect(_on_network_chat_send_pressed)
	chat_row.add_child(chat_send_button)

	var close_button := Button.new()
	close_button.text = "BACK"
	close_button.custom_minimum_size.y = 40
	close_button.pressed.connect(_close_network_panel)
	layout.add_child(close_button)


func _on_network_chat_submitted(_text: String) -> void:
	_on_network_chat_send_pressed()


func _on_network_chat_send_pressed() -> void:
	if not network_chat_input:
		return
	if NetworkSession.send_chat_message(network_chat_input.text):
		network_chat_input.clear()


func _on_network_chat_message_received(_peer_id: int, player_name: String, message: String) -> void:
	if not network_chat_log:
		return
	var lines := network_chat_log.text.split("\n", false)
	lines.append("%s: %s" % [player_name, message])
	while lines.size() > 6:
		lines.remove_at(0)
	network_chat_log.text = "\n".join(lines)


func _open_network_panel() -> void:
	network_panel.visible = true
	pause_panel.visible = false
	_on_network_roster_changed(NetworkSession.players)


func _close_network_panel() -> void:
	network_panel.visible = false
	pause_panel.visible = true


func _on_host_session_pressed() -> void:
	var result: Error = NetworkSession.create_host(int(network_port_input.value), network_name_input.text)
	if result != OK:
		_on_network_state_changed("offline", "Host could not start (error %d)." % result)


func _on_join_session_pressed() -> void:
	var result: Error = NetworkSession.join_session(network_address_input.text, int(network_port_input.value), network_name_input.text)
	if result != OK:
		_on_network_state_changed("offline", "Join could not start (error %d)." % result)


func _on_leave_session_pressed() -> void:
	NetworkSession.leave_session()


func _on_network_state_changed(state_name: String, detail: String) -> void:
	if state_name == "hosting" or state_name == "connected":
		_on_network_roster_changed(NetworkSession.players)
	if network_status_label:
		network_status_label.text = "%s — %s" % [state_name.to_upper(), detail]


func _on_network_roster_changed(roster: Dictionary) -> void:
	_sync_remote_player_roster(roster)
	if not network_roster_label:
		return
	var names: Array[String] = []
	for peer_id in roster:
		names.append("%s  [%s]" % [str(roster[peer_id]), str(peer_id)])
	names.sort()
	network_roster_label.text = "CREW  %d/%d\n%s" % [roster.size(), NetworkSession.MAX_PLAYERS, "\n".join(names) if not names.is_empty() else "No one connected yet."]




func _sync_remote_player_roster(roster: Dictionary) -> void:
	var local_peer_id := multiplayer.get_unique_id() if NetworkSession.state != NetworkSession.SessionState.OFFLINE else 1
	for peer_id_variant in roster:
		var peer_id := int(peer_id_variant)
		if peer_id == local_peer_id:
			continue
		if remote_players.has(peer_id):
			var existing_proxy: Node3D = remote_players[peer_id]
			var existing_tag := existing_proxy.get_node_or_null("PlayerName") as Label3D
			if existing_tag:
				existing_tag.text = str(roster[peer_id_variant])
			continue
		_create_remote_player(peer_id, str(roster[peer_id_variant]))
	for peer_id_variant in remote_players.keys():
		var peer_id := int(peer_id_variant)
		if not roster.has(peer_id):
			var old_proxy: Node3D = remote_players[peer_id]
			if is_instance_valid(old_proxy):
				old_proxy.queue_free()
			remote_players.erase(peer_id)

func _create_remote_player(peer_id: int, display_name: String) -> void:
	var proxy := Node3D.new()
	proxy.name = "RemotePlayer_%d" % peer_id
	proxy.position = Vector3(0, 1.0, 5.0)
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.38
	capsule.height = 1.7
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.36, 0.48, 0.58)
	material.roughness = 0.88
	capsule.material = material
	body.mesh = capsule
	proxy.add_child(body)
	var name_tag := Label3D.new()
	name_tag.name = "PlayerName"
	name_tag.text = display_name
	name_tag.position.y = 1.35
	name_tag.font_size = 24
	name_tag.modulate = Color(0.78, 0.86, 0.94)
	proxy.add_child(name_tag)
	proxy.set_meta("target_position", proxy.position)
	proxy.set_meta("target_yaw", 0.0)
	add_child(proxy)
	remote_players[peer_id] = proxy

func _on_remote_transform_received(peer_id: int, world_position: Vector3, yaw: float) -> void:
	if not remote_players.has(peer_id):
		return
	var proxy: Node3D = remote_players[peer_id]
	if is_instance_valid(proxy):
		proxy.set_meta("target_position", world_position)
		proxy.set_meta("target_yaw", yaw)

func _update_remote_player_smoothing(delta: float) -> void:
	for peer_id in remote_players:
		var proxy: Node3D = remote_players[peer_id]
		if not is_instance_valid(proxy):
			continue
		var target_position: Vector3 = proxy.get_meta("target_position", proxy.position)
		var target_yaw: float = float(proxy.get_meta("target_yaw", proxy.rotation.y))
		var blend := minf(delta * 12.0, 1.0)
		proxy.position = proxy.position.lerp(target_position, blend)
		proxy.rotation.y = lerp_angle(proxy.rotation.y, target_yaw, blend)

func _toggle_pause() -> void:
	_set_paused(not get_tree().paused)

func _set_paused(paused: bool) -> void:
	# Clear both mobile fingers before pausing/resuming. A touch that began
	# before the pause menu opened must never keep moving the player afterward.
	if player and player.mobile_controls:
		player.mobile_controls.reset_input_state()
	get_tree().paused = paused
	pause_overlay.visible = paused
	if pause_button:
		pause_button.text = "▶" if paused else "Ⅱ"
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _resume_game() -> void:
	_set_paused(false)

func _restart_slice() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _load_settings() -> void:
	# Keep player preferences across app restarts without treating them as
	# campaign progress or requiring an account/cloud save system.
	var settings := ConfigFile.new()
	var error := settings.load("user://settings.cfg")
	if error != OK:
		return
	var saved_sensitivity: Variant = settings.get_value("controls", "look_sensitivity", player.look_sensitivity)
	if saved_sensitivity is float or saved_sensitivity is int:
		var parsed_sensitivity := float(saved_sensitivity)
		# Config files can be edited or corrupted outside the game. Reject NaN
		# and infinity before clamping so camera input always stays predictable.
		if is_finite(parsed_sensitivity):
			player.look_sensitivity = clampf(parsed_sensitivity, 0.001, 0.006)

func _save_settings() -> void:
	if not is_finite(player.look_sensitivity):
		push_warning("Skipped saving invalid camera sensitivity.")
		return
	var settings := ConfigFile.new()
	settings.set_value("controls", "look_sensitivity", clampf(player.look_sensitivity, 0.001, 0.006))
	var error := settings.save("user://settings.cfg")
	if error != OK:
		push_warning("Could not save player settings: %s" % error)

func _on_sensitivity_changed(value: float) -> void:
	player.look_sensitivity = value
	sensitivity_value_label.text = "%.4f" % value
	_save_settings()

func _on_interactable_inspected(target: Node3D) -> void:
	if target == reunion_camp_memory:
		if reunion_camp and int(reunion_camp.call("get_found_companion_count")) < 5:
			status_label.text = "The camp is waiting for the others to return"
		else:
			status_label.text = "A rare quiet moment beneath the trees"
		return
	if target == barbecue_memory:
		status_label.text = "The six of you gather around the barbecue."
		objective_label.text = "The crew is reunited. Explore the forest when you are ready."
		_start_barbecue_dialogue()
		return
	if target.has_meta("companion_index"):
		var companion_index := int(target.get_meta("companion_index"))
		var found := bool(reunion_camp.call("reveal_companion", companion_index)) if reunion_camp else false
		if found:
			var count := int(reunion_camp.call("get_found_companion_count"))
			target.set("display_name", "Crew Member Found")
			var marker_label := target.get_node_or_null("MarkerLabel") as Label3D
			if marker_label:
				marker_label.text = "✓"
				marker_label.modulate = Color(0.45, 0.85, 0.65)
			status_label.text = "One of the crew made it back to camp (%d/5)" % count
			if crew_progress_label:
				crew_progress_label.text = "CREW REUNITED  %d/5" % count
				crew_progress_label.add_theme_color_override("font_color", Color(0.48, 0.72, 0.78) if count < 5 else Color(0.58, 0.84, 0.66))
			if count == 5:
				status_label.text = "All five have returned. The crew is together again."
				if reunion_camp_memory:
					reunion_camp_memory.set("description", "The five others have made it back. Packs are gathered, bedrolls are unrolled, and the fire gives the six of you a rare moment to breathe. For a little while, the forest can wait.")
				if barbecue_memory:
					barbecue_memory.set("interaction_enabled", true)
					barbecue_memory.set("description", "The six of you gather around the little grill. Food is passed around, the pilot retells the rough landing, and the others compare what they found. The crew's whisper-link devices sit beside their packs, quiet for now. It is the first time since the crash that everyone is together.")
		return
	if target == watchtower:
		stairwell.set("interaction_enabled", true)
		objective_label.text = "Objective: investigate the newly revealed stairwell"
		return

	if target == stairwell:
		_enter_underground_chamber()
		return
	if target == chamber_monument:
		chamber_inscription.set("interaction_enabled", true)
		objective_label.text = "Objective: read the inscription behind the monument"
		return
	if target == chamber_inscription:
		chamber_exit.set("interaction_enabled", true)
		_record_evidence("Plate 01 — The Sixfold Inscription", "The Researcher sets up the fold-out plate camera. The photograph records six impressions around the carved stone. The marks are clear, but the centre of the image seems strangely washed out. The original inscription remains unchanged.")
		objective_label.text = "Objective: return to the forest and continue toward Edrath"
		return
	if target == chamber_exit:
		_return_to_forest()
		return
	if target == caravan_wreck:
		objective_complete = true
		objective_label.text = "Forest trail discovered — an uncharted village is marked in the ledger"
		status_label.text = "A village missing from the map"
		return

	# Only the two authored forest evidence points advance this objective.
	# Town fixtures, citizens and ordinary props are inspectable but are not
	# interchangeable with story clues.
	if not target.has_meta("story_trace") or not bool(target.get_meta("story_trace")):
		return
	inspected_trace_count += 1
	if inspected_trace_count >= 2 and not objective_complete:
		watchtower.set("interaction_enabled", true)
		objective_label.text = "Objective: inspect the Old Watchtower map case"


func _toggle_view_mode() -> void:
	player.toggle_view_mode()
	# Keep the controller glyph stable; the tooltip carries the active view state.
	view_mode_button.text = "B"
	view_mode_button.tooltip_text = "Current view: First-person" if player.is_first_person else "Current view: Third-person"
