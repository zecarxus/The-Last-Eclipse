extends CharacterBody3D
class_name ForestPlayer

const PRESENTATION_SCRIPT := preload("res://scripts/player_presentation.gd")
const ProceduralTextures := preload("res://scripts/procedural_textures.gd")

@export var move_speed: float = 4.2
@export var sprint_speed: float = 5.8
@export var acceleration: float = 18.0
@export var gravity: float = 18.0
@export var look_sensitivity: float = 0.0025

var camera_yaw: float = 0.0
var camera_pitch: float = -0.06

signal interactable_inspected(target: Node3D)

var nearby_interactable: Node3D
var _interactable_nodes: Array[Node3D] = []
var _last_hud_text: String = ""
var hud_label: Label
var mobile_controls: MobileControls
var walk_cycle: float = 0.0
var camera_home: Vector3 = Vector3(0, 0.30, 0.0)
var first_person_camera_home: Vector3 = Vector3(0, 0.30, 0.0)
var is_first_person: bool = true
var character_presentation: Node3D
var camera: Camera3D
var belt_lantern: OmniLight3D
var fp_lantern_pivot: Node3D
var fp_lantern_home: Vector3 = Vector3(-0.34, -0.25, -0.48)
var lantern_enabled: bool = true

@onready var camera_pivot: Node3D = $CameraPivot


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for child in get_children():
		if child is MeshInstance3D:
			child.visible = false

	character_presentation = Node3D.new()
	character_presentation.name = "CharacterVisual"
	character_presentation.set_script(PRESENTATION_SCRIPT)
	character_presentation.position = Vector3(0.0, -0.85, 0.0)
	add_child(character_presentation)

	belt_lantern = OmniLight3D.new()
	belt_lantern.name = "KnightBeltLantern"
	belt_lantern.position = Vector3(-0.26, 0.35, -0.35)
	belt_lantern.light_color = Color(0.98, 0.60, 0.32)
	belt_lantern.light_energy = 0.62
	belt_lantern.omni_range = 6.2
	belt_lantern.shadow_enabled = false
	add_child(belt_lantern)

	camera = camera_pivot.get_node("Camera3D") as Camera3D
	if camera:
		camera.fov = 70.0
		_build_fp_lantern()
	_apply_view_mode()
	refresh_interactables()


func _build_fp_lantern() -> void:
	fp_lantern_pivot = Node3D.new()
	fp_lantern_pivot.name = "FirstPersonLantern"
	fp_lantern_pivot.position = fp_lantern_home
	camera.add_child(fp_lantern_pivot)

	var iron := ProceduralTextures.get_dark_iron_material()
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color(0.46, 0.35, 0.19)
	brass.metallic = 0.7
	brass.roughness = 0.42

	var flame_mat := StandardMaterial3D.new()
	flame_mat.albedo_color = Color(1.0, 0.66, 0.28)
	flame_mat.emission_enabled = true
	flame_mat.emission = Color(1.0, 0.50, 0.16) * 1.3
	flame_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	var cap := MeshInstance3D.new()
	var cap_mesh := CylinderMesh.new()
	cap_mesh.top_radius = 0.015
	cap_mesh.bottom_radius = 0.055
	cap_mesh.height = 0.045
	cap_mesh.radial_segments = 8
	cap_mesh.material = brass
	cap.mesh = cap_mesh
	cap.position = Vector3(0, 0.09, 0)
	fp_lantern_pivot.add_child(cap)

	var base := MeshInstance3D.new()
	var base_mesh := CylinderMesh.new()
	base_mesh.top_radius = 0.048
	base_mesh.bottom_radius = 0.055
	base_mesh.height = 0.032
	base_mesh.radial_segments = 8
	base_mesh.material = iron
	base.mesh = base_mesh
	base.position = Vector3(0, -0.06, 0)
	fp_lantern_pivot.add_child(base)

	var glow := MeshInstance3D.new()
	var glow_mesh := SphereMesh.new()
	glow_mesh.radius = 0.034
	glow_mesh.height = 0.08
	glow_mesh.radial_segments = 8
	glow_mesh.rings = 4
	glow_mesh.material = flame_mat
	glow.mesh = glow_mesh
	glow.position = Vector3(0, 0.015, 0)
	fp_lantern_pivot.add_child(glow)


func refresh_interactables() -> void:
	_interactable_nodes.clear()
	for node in get_tree().get_nodes_in_group("interactables"):
		if node is Node3D:
			_interactable_nodes.append(node)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		camera_yaw -= event.relative.x * look_sensitivity
		camera_pitch = clampf(camera_pitch - event.relative.y * look_sensitivity, -0.95, 0.85)
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if event.pressed else Input.MOUSE_MODE_VISIBLE
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		interact()
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_V:
		toggle_view_mode()
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_L:
		toggle_lantern()


func _physics_process(delta: float) -> void:
	if mobile_controls:
		var look := mobile_controls.look_vector
		var sensitivity_scale := look_sensitivity / 0.0025
		var look_rate := 2.8 * sensitivity_scale
		camera_yaw -= look.x * look_rate * delta
		camera_pitch = clampf(camera_pitch - look.y * look_rate * delta, -0.95, 0.85)

		var swipe_delta: Vector2 = mobile_controls.consume_look_delta()
		camera_yaw -= swipe_delta.x * look_sensitivity * 1.65
		camera_pitch = clampf(camera_pitch - swipe_delta.y * look_sensitivity * 1.65, -0.95, 0.85)

	camera_pivot.rotation = Vector3(camera_pitch, camera_yaw, 0.0)

	var input_vector := Vector2.ZERO
	if mobile_controls:
		input_vector = mobile_controls.move_vector
	if input_vector.length() < 0.05:
		input_vector = Input.get_vector("move_left", "move_right", "move_forward", "move_back")

	var camera_basis := camera_pivot.global_basis
	var forward := -camera_basis.z
	var right := camera_basis.x
	var direction := right * input_vector.x + forward * -input_vector.y
	direction.y = 0.0

	var input_strength := clampf(input_vector.length(), 0.0, 1.0)
	if input_strength > 0.05:
		direction = direction.normalized() * input_strength
	else:
		direction = Vector3.ZERO

	var active_max_speed := sprint_speed if Input.is_key_pressed(KEY_SHIFT) else move_speed
	var target_velocity := direction * active_max_speed
	velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)

	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0

	move_and_slide()
	_push_rigid_bodies(delta)

	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	if character_presentation and character_presentation.visible:
		character_presentation.call("update_motion", delta, Vector3(velocity.x, 0.0, velocity.z), active_max_speed, is_on_floor())

	var desired_camera_pos := camera_home
	if not is_first_person:
		desired_camera_pos = _resolve_third_person_camera_offset(camera_home)

	if is_on_floor() and horizontal_speed > 0.25:
		walk_cycle += delta * clampf(horizontal_speed * 2.2, 2.0, 10.0)
		var bob_strength := clampf(horizontal_speed / maxf(active_max_speed, 0.1), 0.0, 1.0)
		if camera:
			var bob_scale := 0.55 if is_first_person else 1.0
			var bobbed := Vector3(
				desired_camera_pos.x + sin(walk_cycle * 0.5) * 0.018 * bob_strength * bob_scale,
				desired_camera_pos.y + absf(sin(walk_cycle)) * 0.032 * bob_strength * bob_scale,
				desired_camera_pos.z
			)
			camera.position = camera.position.lerp(bobbed, minf(delta * 14.0, 1.0))
		if fp_lantern_pivot:
			var sway_x := sin(walk_cycle * 0.5) * 0.014 * bob_strength
			var sway_y := absf(sin(walk_cycle)) * 0.016 * bob_strength
			fp_lantern_pivot.position = fp_lantern_pivot.position.lerp(fp_lantern_home + Vector3(sway_x, -sway_y, 0.0), minf(delta * 10.0, 1.0))
			fp_lantern_pivot.rotation.z = lerpf(fp_lantern_pivot.rotation.z, -sway_x * 1.8, minf(delta * 8.0, 1.0))
	else:
		walk_cycle = 0.0
		if camera:
			camera.position = camera.position.lerp(desired_camera_pos, minf(delta * 10.0, 1.0))
		if fp_lantern_pivot:
			fp_lantern_pivot.position = fp_lantern_pivot.position.lerp(fp_lantern_home, minf(delta * 6.0, 1.0))
			fp_lantern_pivot.rotation.z = lerpf(fp_lantern_pivot.rotation.z, 0.0, minf(delta * 6.0, 1.0))

	_update_nearby_clue()


func _resolve_third_person_camera_offset(base_home: Vector3) -> Vector3:
	if not get_world_3d():
		return base_home
	var space_state := get_world_3d().direct_space_state
	if space_state == null:
		return base_home
	var origin := camera_pivot.global_position
	var desired_world := camera_pivot.to_global(base_home)
	var query := PhysicsRayQueryParameters3D.create(origin, desired_world, 1, [get_rid()])
	var hit := space_state.intersect_ray(query)
	if hit.is_empty():
		return base_home
	var hit_pos: Vector3 = hit["position"]
	var total_dist := origin.distance_to(desired_world)
	if total_dist < 0.05:
		return base_home
	var safe_dist := maxf(origin.distance_to(hit_pos) - 0.38, 0.85)
	var ratio := clampf(safe_dist / total_dist, 0.18, 1.0)
	return base_home * ratio


func _update_nearby_clue() -> void:
	var closest: Node3D
	var closest_distance := 2.8
	for clue in _interactable_nodes:
		if not is_instance_valid(clue):
			continue
		if not bool(clue.get("interaction_enabled")):
			continue
		var distance := global_position.distance_to(clue.global_position)
		if distance < closest_distance:
			closest_distance = distance
			closest = clue
	nearby_interactable = closest
	if nearby_interactable:
		if nearby_interactable.get("inspected"):
			_set_hud_text(str(nearby_interactable.get("description")))
		else:
			_set_hud_text("E / INSPECT  ·  " + str(nearby_interactable.get("display_name")))
	else:
		_set_hud_text("Explore the forest")


func _set_hud_text(value: String) -> void:
	if hud_label and value != _last_hud_text:
		hud_label.text = value
		_last_hud_text = value


func interact() -> void:
	if nearby_interactable and is_instance_valid(nearby_interactable):
		if nearby_interactable.has_method("interact") and bool(nearby_interactable.get("interaction_enabled")) and not bool(nearby_interactable.get("inspected")):
			var message: String = str(nearby_interactable.call("interact"))
			_set_hud_text(message)
			interactable_inspected.emit(nearby_interactable)


func _push_rigid_bodies(delta: float) -> void:
	var horizontal_motion := Vector3(velocity.x, 0.0, velocity.z)
	if horizontal_motion.length_squared() < 0.04:
		return
	for collision_index in range(get_slide_collision_count()):
		var collision := get_slide_collision(collision_index)
		var body := collision.get_collider()
		if body is RigidBody3D:
			var push_direction := horizontal_motion.normalized()
			var impact_strength := clampf(horizontal_motion.length() * 2.0 * delta, 0.0, 0.12)
			body.apply_central_impulse(push_direction * impact_strength)


func toggle_lantern() -> void:
	lantern_enabled = not lantern_enabled
	if belt_lantern:
		belt_lantern.visible = lantern_enabled
	if fp_lantern_pivot:
		fp_lantern_pivot.visible = is_first_person and lantern_enabled


func toggle_view_mode() -> void:
	set_first_person(not is_first_person)


func set_first_person(enabled: bool) -> void:
	if is_first_person == enabled:
		return
	is_first_person = enabled
	_apply_view_mode()


func _apply_view_mode() -> void:
	camera_home = first_person_camera_home if is_first_person else Vector3(0, 1.1, 5.2)
	if camera:
		camera.position = camera_home
	if character_presentation:
		character_presentation.visible = not is_first_person
	if fp_lantern_pivot:
		fp_lantern_pivot.visible = is_first_person and lantern_enabled