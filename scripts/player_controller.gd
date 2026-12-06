extends CharacterBody3D
class_name ForestPlayer

const PRESENTATION_SCRIPT := preload("res://scripts/player_presentation.gd")

@export var move_speed: float = 4.2
@export var acceleration: float = 18.0
@export var gravity: float = 18.0
@export var look_sensitivity: float = 0.0025

var camera_yaw: float = 0.0
var camera_pitch: float = -0.18
signal interactable_inspected(target: Node3D)

var nearby_interactable: Node3D
var _interactable_nodes: Array[Node3D] = []
var _last_hud_text: String = ""
var hud_label: Label
var mobile_controls: MobileControls
var walk_cycle: float = 0.0
var camera_home: Vector3 = Vector3(0, 1.1, 5.2)
var first_person_camera_home: Vector3 = Vector3(0, -0.02, 0.02)
var is_first_person: bool = false
var character_presentation: Node3D
var camera: Camera3D

@onready var camera_pivot: Node3D = $CameraPivot

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	# Replace the old capsule visual with a lightweight procedural humanoid.
	# Keep the existing capsule collision shape unchanged.
	for child in get_children():
		if child is MeshInstance3D:
			child.visible = false
	character_presentation = Node3D.new()
	character_presentation.name = "CharacterVisual"
	character_presentation.set_script(PRESENTATION_SCRIPT)
	character_presentation.position = Vector3(0.0, -0.85, 0.0)
	add_child(character_presentation)
	camera = camera_pivot.get_node("Camera3D") as Camera3D
	_apply_view_mode()
	refresh_interactables()

func refresh_interactables() -> void:
	# The forest slice builds its interactables before the player enters the
	# tree. Cache them once instead of allocating a group-query array every
	# physics frame. Call this again if a future system spawns new interactables.
	_interactable_nodes.clear()
	for node in get_tree().get_nodes_in_group("interactables"):
		if node is Node3D:
			_interactable_nodes.append(node)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		camera_yaw -= event.relative.x * look_sensitivity
		camera_pitch = clampf(camera_pitch - event.relative.y * look_sensitivity, -0.85, 0.35)
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if event.pressed else Input.MOUSE_MODE_VISIBLE
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		interact()
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_V:
		toggle_view_mode()

func _physics_process(delta: float) -> void:
	if mobile_controls:
		# The right virtual stick is velocity-based, so camera speed is frame-rate independent.
		var look := mobile_controls.look_vector
		var sensitivity_scale := look_sensitivity / 0.0025
		var look_rate := 2.8 * sensitivity_scale
		camera_yaw -= look.x * look_rate * delta
		camera_pitch = clampf(camera_pitch - look.y * look_rate * delta, -0.85, 0.35)
		# Right-side swipe look uses touch displacement, while the visible pad
		# remains velocity-based. Both modes share the same sensitivity setting.
		var swipe_delta: Vector2 = mobile_controls.consume_look_delta()
		camera_yaw -= swipe_delta.x * look_sensitivity * 1.65
		camera_pitch = clampf(camera_pitch - swipe_delta.y * look_sensitivity * 1.65, -0.85, 0.35)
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
	# Preserve joystick magnitude so gentle thumb movement produces a slow walk.
	# Normalize only the heading; normalizing the whole vector here would turn
	# every non-zero touch input into full-speed movement.
	var input_strength := clampf(input_vector.length(), 0.0, 1.0)
	if input_strength > 0.05:
		direction = direction.normalized() * input_strength
	else:
		direction = Vector3.ZERO

	var target_velocity := direction * move_speed
	velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	move_and_slide()
	_push_rigid_bodies(delta)

	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	if character_presentation:
		character_presentation.call("update_motion", delta, Vector3(velocity.x, 0.0, velocity.z), move_speed, is_on_floor())
	if is_on_floor() and horizontal_speed > 0.25:
		walk_cycle += delta * clampf(horizontal_speed * 2.2, 2.0, 10.0)
		var bob_strength := clampf(horizontal_speed / maxf(move_speed, 0.1), 0.0, 1.0)
		if camera:
			var bob_scale := 0.35 if is_first_person else 1.0
			camera.position.y = camera_home.y + absf(sin(walk_cycle)) * 0.035 * bob_strength * bob_scale
			camera.position.x = camera_home.x + sin(walk_cycle * 0.5) * 0.018 * bob_strength * bob_scale
	else:
		walk_cycle = 0.0
		if camera:
			camera.position = camera.position.lerp(camera_home, minf(delta * 7.0, 1.0))
	_update_nearby_clue()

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
	# Avoid assigning the same label text every physics frame while the
	# player remains near one clue; only update the UI when it actually changes.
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
		# Hide the full placeholder body in FPP to prevent head/torso clipping.
		# First-person hands can be authored as a separate rig later.
		character_presentation.visible = not is_first_person
