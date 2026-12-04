extends CharacterBody3D
class_name ForestPlayer

@export var move_speed: float = 4.2
@export var acceleration: float = 18.0
@export var gravity: float = 18.0
@export var look_sensitivity: float = 0.0025

var camera_yaw: float = 0.0
var camera_pitch: float = -0.18
var nearby_clue: Node3D
var hud_label: Label
var mobile_controls: MobileControls

@onready var camera_pivot: Node3D = $CameraPivot

func _ready() -> void:
	mobile_controls = get_tree().get_first_node_in_group("mobile_controls") as MobileControls
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		camera_yaw -= event.relative.x * look_sensitivity
		camera_pitch = clampf(camera_pitch - event.relative.y * look_sensitivity, -0.85, 0.35)
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event is InputEventKey and event.pressed and event.keycode == KEY_E:
		interact()

func _physics_process(delta: float) -> void:
	if mobile_controls:
		var look := mobile_controls.consume_look_delta()
		camera_yaw -= look.x
		camera_pitch = clampf(camera_pitch - look.y, -0.85, 0.35)
	camera_pivot.rotation = Vector3(camera_pitch, camera_yaw, 0.0)

	var input_vector := Vector2.ZERO
	if mobile_controls:
		input_vector = mobile_controls.move_vector
	if input_vector.length() < 0.05:
		input_vector = Input.get_vector("move_left", "move_right", "move_forward", "move_back")

	var camera_basis := camera_pivot.global_basis
	var forward := -camera_basis.z
	var right := camera_basis.x
	var direction := (right * input_vector.x + forward * -input_vector.y)
	direction.y = 0.0
	direction = direction.normalized()

	var target_velocity := direction * move_speed
	velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	move_and_slide()
	_update_nearby_clue()

func _update_nearby_clue() -> void:
	var closest: Node3D
	var closest_distance := 2.8
	for clue in get_tree().get_nodes_in_group("clues"):
		if not is_instance_valid(clue):
			continue
		var distance := global_position.distance_to(clue.global_position)
		if distance < closest_distance:
			closest_distance = distance
			closest = clue
	nearby_clue = closest
	if hud_label:
		hud_label.text = "E / INTERACT  ·  " + str(nearby_clue.get("clue_title")) if nearby_clue else "Explore the forest"

func interact() -> void:
	if nearby_clue and is_instance_valid(nearby_clue):
		var message: String = str(nearby_clue.get("clue_description"))
		if hud_label:
			hud_label.text = message
		nearby_clue.set_meta("inspected", true)
