extends Node3D

# Neutral placeholder adventurer presentation.
# This is intentionally not one of the six protagonists' final designs.
# It provides a readable humanoid silhouette and procedural locomotion
# until authored character art and animation assets are ready.

var left_arm: Node3D
var right_arm: Node3D
var left_leg: Node3D
var right_leg: Node3D
var body: Node3D
var walk_phase: float = 0.0
var idle_clock: float = 0.0

func _ready() -> void:
	_build_character()

func update_motion(delta: float, world_velocity: Vector3, max_speed: float, grounded: bool) -> void:
	var horizontal_velocity := Vector3(world_velocity.x, 0.0, world_velocity.z)
	var speed := horizontal_velocity.length()
	if speed > 0.12:
		var target_yaw := atan2(-horizontal_velocity.x, -horizontal_velocity.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, minf(delta * 11.0, 1.0))

	var speed_ratio := clampf(speed / maxf(max_speed, 0.01), 0.0, 1.0)
	var moving := grounded and speed > 0.18
	idle_clock += delta
	if moving:
		walk_phase += delta * lerpf(3.5, 9.0, speed_ratio)

	var stride := sin(walk_phase) * 0.52 * speed_ratio if moving else 0.0
	var arm_stride := sin(walk_phase + PI) * 0.38 * speed_ratio if moving else 0.0
	var settle := minf(delta * 10.0, 1.0)
	left_leg.rotation.x = lerpf(left_leg.rotation.x, stride, settle)
	right_leg.rotation.x = lerpf(right_leg.rotation.x, -stride, settle)
	left_arm.rotation.x = lerpf(left_arm.rotation.x, arm_stride, settle)
	right_arm.rotation.x = lerpf(right_arm.rotation.x, -arm_stride, settle)

	var breath := sin(idle_clock * 1.65) * 0.008
	body.position.y = lerpf(body.position.y, 0.93 + breath + (absf(stride) * 0.018), minf(delta * 8.0, 1.0))
	body.rotation.z = lerpf(body.rotation.z, -horizontal_velocity.x * 0.018, minf(delta * 7.0, 1.0))

func _build_character() -> void:
	var coat := _make_material(Color(0.16, 0.19, 0.20))
	var coat_light := _make_material(Color(0.23, 0.25, 0.24))
	var leather := _make_material(Color(0.20, 0.13, 0.085))
	var trousers := _make_material(Color(0.12, 0.14, 0.16))
	var boots := _make_material(Color(0.075, 0.065, 0.055))
	var skin := _make_material(Color(0.48, 0.34, 0.26))
	var hood := _make_material(Color(0.09, 0.12, 0.13))
	var metal := _make_material(Color(0.34, 0.31, 0.24), 0.35)

	body = Node3D.new()
	body.name = "Body"
	body.position.y = 0.93
	add_child(body)

	_add_capsule(body, "Tunic", 0.235, 0.72, Vector3(0, -0.015, 0), coat)
	_add_capsule(body, "ShoulderMantle", 0.255, 0.56, Vector3(0, 0.205, 0), coat_light)
	_add_capsule(body, "Neck", 0.085, 0.19, Vector3(0, 0.405, 0), skin)
	_add_sphere(body, "Head", 0.165, Vector3(0, 0.535, -0.015), skin)
	_add_sphere(body, "TravelHood", 0.176, Vector3(0, 0.59, 0.035), hood)
	_add_box(body, "Belt", Vector3(0.43, 0.085, 0.29), Vector3(0, -0.30, 0), leather)
	_add_box(body, "BeltBuckle", Vector3(0.075, 0.075, 0.025), Vector3(0, -0.30, -0.155), metal)
	_add_box(body, "BackCloak", Vector3(0.40, 0.64, 0.12), Vector3(0, -0.075, 0.205), hood)

	# Every crew member carries the same expedition-band communicator; its
	# voice channel remains a future multiplayer/audio milestone.
	var communicator_material := _make_material(Color(0.22, 0.25, 0.24), 0.42)
	var communicator := _add_box(body, "FieldCommunicator", Vector3(0.115, 0.17, 0.065), Vector3(-0.205, 0.13, -0.155), communicator_material)
	communicator.rotation.z = -0.10
	var indicator_material := _make_material(Color(0.35, 0.62, 0.56), 0.15)
	indicator_material.emission_enabled = true
	indicator_material.emission = Color(0.08, 0.28, 0.20)
	_add_sphere(body, "CommunicatorIndicator", 0.022, Vector3(-0.205, 0.17, -0.194), indicator_material)

	left_arm = _make_arm(-1.0, coat, leather, skin)
	right_arm = _make_arm(1.0, coat, leather, skin)
	add_child(left_arm)
	add_child(right_arm)
	left_leg = _make_leg(-1.0, trousers, boots)
	right_leg = _make_leg(1.0, trousers, boots)
	add_child(left_leg)
	add_child(right_leg)

func _make_arm(side: float, sleeve_material: Material, leather_material: Material, skin_material: Material) -> Node3D:
	var shoulder := Node3D.new()
	shoulder.name = "LeftArm" if side < 0.0 else "RightArm"
	shoulder.position = Vector3(side * 0.285, 1.16, 0.0)
	_add_capsule(shoulder, "UpperSleeve", 0.092, 0.43, Vector3(0, -0.19, 0), sleeve_material)
	var elbow := Node3D.new()
	elbow.name = "Elbow"
	elbow.position.y = -0.385
	shoulder.add_child(elbow)
	_add_capsule(elbow, "Forearm", 0.073, 0.35, Vector3(0, -0.16, 0), leather_material)
	_add_sphere(elbow, "Hand", 0.075, Vector3(0, -0.345, -0.005), skin_material)
	return shoulder

func _make_leg(side: float, leg_material: Material, boot_material: Material) -> Node3D:
	var hip := Node3D.new()
	hip.name = "LeftLeg" if side < 0.0 else "RightLeg"
	hip.position = Vector3(side * 0.125, 0.86, 0.0)
	_add_capsule(hip, "Thigh", 0.112, 0.46, Vector3(0, -0.20, 0), leg_material)
	var knee := Node3D.new()
	knee.name = "Knee"
	knee.position.y = -0.40
	hip.add_child(knee)
	_add_capsule(knee, "Shin", 0.085, 0.40, Vector3(0, -0.18, 0), leg_material)
	_add_box(knee, "Boot", Vector3(0.19, 0.15, 0.32), Vector3(0, -0.385, -0.065), boot_material)
	return hip

func _make_material(color: Color, metallic: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.92
	material.metallic = metallic
	return material

func _add_capsule(parent: Node3D, part_name: String, radius: float, height: float, at: Vector3, material: Material) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = part_name
	var capsule := CapsuleMesh.new()
	capsule.radius = radius
	capsule.height = height
	capsule.material = material
	mesh_instance.mesh = capsule
	mesh_instance.position = at
	parent.add_child(mesh_instance)
	return mesh_instance

func _add_sphere(parent: Node3D, part_name: String, radius: float, at: Vector3, material: Material) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = part_name
	var sphere := SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2.0
	sphere.material = material
	mesh_instance.mesh = sphere
	mesh_instance.position = at
	parent.add_child(mesh_instance)
	return mesh_instance

func _add_box(parent: Node3D, part_name: String, dimensions: Vector3, at: Vector3, material: Material) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = part_name
	var box := BoxMesh.new()
	box.size = dimensions
	box.material = material
	mesh_instance.mesh = box
	mesh_instance.position = at
	parent.add_child(mesh_instance)
	return mesh_instance
