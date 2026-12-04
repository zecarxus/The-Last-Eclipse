extends Node3D

const PLAYER_SCRIPT := preload("res://scripts/player_controller.gd")
const MOBILE_SCRIPT := preload("res://scripts/mobile_controls.gd")
const INTERACTABLE_SCRIPT := preload("res://scripts/interactable.gd")

var player: ForestPlayer
var status_label: Label
var objective_label: Label
var objective_complete: bool = false
var inspected_trace_count: int = 0
var watchtower: StaticBody3D

func _ready() -> void:
	_ensure_input_actions()
	_build_environment()
	_build_player()
	_build_hud()
	player.interactable_inspected.connect(_on_interactable_inspected)
	print("The New Eclipse — Forest Exploration Slice loaded.")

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
		var key_event := InputEventKey.new()
		key_event.physical_keycode = actions[action_name]
		InputMap.action_add_event(action_name, key_event)
	for pair in [[ "move_left", KEY_LEFT ], [ "move_right", KEY_RIGHT ], [ "move_forward", KEY_UP ], [ "move_back", KEY_DOWN ]]:
		var arrow_event := InputEventKey.new()
		arrow_event.physical_keycode = pair[1]
		InputMap.action_add_event(pair[0], arrow_event)

func _build_environment() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.035, 0.055, 0.085)
	sky_material.sky_horizon_color = Color(0.20, 0.24, 0.25)
	sky_material.ground_bottom_color = Color(0.025, 0.035, 0.03)
	sky_material.ground_horizon_color = Color(0.12, 0.15, 0.13)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.43, 0.48, 0.50)
	environment.ambient_light_energy = 0.65
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 0.75
	sun.shadow_enabled = true
	add_child(sun)

	var ground := StaticBody3D.new()
	ground.name = "ForestGround"
	var ground_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(90, 90)
	var ground_material := StandardMaterial3D.new()
	ground_material.albedo_color = Color(0.12, 0.16, 0.12)
	ground_material.roughness = 1.0
	plane.material = ground_material
	ground_mesh.mesh = plane
	ground.add_child(ground_mesh)
	var ground_collision := CollisionShape3D.new()
	var ground_shape := BoxShape3D.new()
	ground_shape.size = Vector3(90, 0.3, 90)
	ground_collision.shape = ground_shape
	ground_collision.position.y = -0.15
	ground.add_child(ground_collision)
	add_child(ground)

	_build_tree_line()
	watchtower = _build_landmark(Vector3(0, 0, -12), "Old Watchtower", Color(0.34, 0.32, 0.27))
	_build_clue(Vector3(4, 0, -5), "Broken Survey Marker", "A brass survey marker. Its map is scratched out, except for one word: EDRATH.")
	_build_clue(Vector3(-7, 0, -15), "Unfamiliar Footprints", "Six sets of footprints lead toward the trees. None appear to lead back.")

func _build_tree_line() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 41027
	for i in range(42):
		var x := rng.randf_range(-38.0, 38.0)
		var z := rng.randf_range(-38.0, 38.0)
		if Vector2(x, z).length() < 8.0:
			continue
		var tree_height := rng.randf_range(3.0, 4.5)
		var trunk_body := StaticBody3D.new()
		trunk_body.position = Vector3(x, 0.0, z)
		var trunk_collision := CollisionShape3D.new()
		var trunk_shape := CylinderShape3D.new()
		trunk_shape.radius = 0.34
		trunk_shape.height = tree_height
		trunk_collision.shape = trunk_shape
		trunk_collision.position.y = tree_height * 0.5
		trunk_body.add_child(trunk_collision)
		add_child(trunk_body)
		var trunk := MeshInstance3D.new()
		var trunk_mesh := CylinderMesh.new()
		trunk_mesh.top_radius = 0.22
		trunk_mesh.bottom_radius = 0.34
		trunk_mesh.height = tree_height
		var bark := StandardMaterial3D.new()
		bark.albedo_color = Color(0.16, 0.12, 0.095)
		trunk_mesh.material = bark
		trunk.mesh = trunk_mesh
		trunk.position = Vector3(x, trunk_mesh.height * 0.5, z)
		add_child(trunk)

		var crown := MeshInstance3D.new()
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = rng.randf_range(1.2, 1.8)
		crown_mesh.height = crown_mesh.radius * 1.8
		var leaves := StandardMaterial3D.new()
		leaves.albedo_color = Color(0.075 + rng.randf() * 0.04, 0.13 + rng.randf() * 0.06, 0.105)
		leaves.roughness = 1.0
		crown_mesh.material = leaves
		crown.mesh = crown_mesh
		crown.position = Vector3(x, trunk_mesh.height + 0.7, z)
		add_child(crown)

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

func _build_clue(at: Vector3, clue_name: String, description: String) -> void:
	var clue := Node3D.new()
	clue.name = clue_name.replace(" ", "")
	clue.position = at
	clue.set_script(INTERACTABLE_SCRIPT)
	clue.set("display_name", clue_name)
	clue.set("description", description)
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

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0, 1.0, 5.0)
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
	camera.position = Vector3(0, 1.1, 5.2)
	camera.current = true
	pivot.add_child(camera)
	add_child(player)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var controls := Control.new()
	controls.set_script(MOBILE_SCRIPT)
	controls.name = "MobileControls"
	controls.add_to_group("mobile_controls")
	layer.add_child(controls)
	player.mobile_controls = controls

	status_label = Label.new()
	status_label.position = Vector2(24, 22)
	status_label.add_theme_font_size_override("font_size", 20)
	status_label.add_theme_color_override("font_color", Color(0.9, 0.9, 0.84))
	status_label.text = "Explore the forest"
	layer.add_child(status_label)
	player.hud_label = status_label

	objective_label = Label.new()
	objective_label.position = Vector2(24, 52)
	objective_label.add_theme_font_size_override("font_size", 16)
	objective_label.add_theme_color_override("font_color", Color(0.78, 0.80, 0.76))
	objective_label.text = "Objective: inspect the two strange traces"
	layer.add_child(objective_label)

	var help := Label.new()
	help.text = "WASD / left stick: move     Right mouse / right-side drag: look     E: inspect"
	help.anchor_left = 0.0
	help.anchor_top = 1.0
	help.anchor_right = 1.0
	help.anchor_bottom = 1.0
	help.offset_left = 20
	help.offset_top = -42
	help.offset_right = -20
	help.offset_bottom = -12
	help.add_theme_color_override("font_color", Color(0.78, 0.80, 0.76))
	layer.add_child(help)

	var inspect_button := Button.new()
	inspect_button.text = "INSPECT"
	inspect_button.custom_minimum_size = Vector2(132, 54)
	inspect_button.anchor_left = 1.0
	inspect_button.anchor_top = 1.0
	inspect_button.anchor_right = 1.0
	inspect_button.anchor_bottom = 1.0
	inspect_button.offset_left = -158
	inspect_button.offset_top = -104
	inspect_button.offset_right = -24
	inspect_button.offset_bottom = -48
	inspect_button.pressed.connect(player.interact)
	layer.add_child(inspect_button)

func _on_interactable_inspected(target: Node3D) -> void:
	if target == watchtower:
		objective_complete = true
		objective_label.text = "Chapter checkpoint reached — the route to Edrath is revealed."
		return

	inspected_trace_count += 1
	if inspected_trace_count >= 2 and not objective_complete:
		watchtower.set("interaction_enabled", true)
		objective_label.text = "Objective: inspect the Old Watchtower map case"
