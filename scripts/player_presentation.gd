extends Node3D

# Articulated dark-fantasy Knight presentation.
# Automatically uses res://assets/models/knight.glb if present; otherwise renders
# an armored knight silhouette with cloak, sallet helm, scabbard, and knee/elbow joints.

const KNIGHT_MODEL_PATH := "res://assets/models/knight.glb"
const ProceduralTextures := preload("res://scripts/procedural_textures.gd")

var body: Node3D
var head_pivot: Node3D
var cloak_pivot: Node3D
var left_arm: Node3D
var right_arm: Node3D
var left_elbow: Node3D
var right_elbow: Node3D
var left_leg: Node3D
var right_leg: Node3D
var left_knee: Node3D
var right_knee: Node3D
var communicator_indicator_mat: StandardMaterial3D

var external_model: Node3D
var external_anim: AnimationPlayer

var walk_phase: float = 0.0
var idle_clock: float = 0.0


func _ready() -> void:
	if ResourceLoader.exists(KNIGHT_MODEL_PATH):
		var packed := load(KNIGHT_MODEL_PATH) as PackedScene
		if packed:
			external_model = packed.instantiate() as Node3D
			if external_model:
				external_model.name = "AuthoredKnightModel"
				add_child(external_model)
				external_anim = _find_animation_player(external_model)
				_attach_communicator_nodes(external_model)
				return
	_build_knight()


func update_motion(delta: float, world_velocity: Vector3, max_speed: float, grounded: bool) -> void:
	var horizontal_velocity := Vector3(world_velocity.x, 0.0, world_velocity.z)
	var speed := horizontal_velocity.length()

	if speed > 0.12:
		var target_yaw := atan2(-horizontal_velocity.x, -horizontal_velocity.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, minf(delta * 11.0, 1.0))

	idle_clock += delta
	var speed_ratio := clampf(speed / maxf(max_speed, 0.01), 0.0, 1.0)
	var moving := grounded and speed > 0.18

	if communicator_indicator_mat:
		var pulse := 0.72 + sin(idle_clock * 2.6) * 0.28
		communicator_indicator_mat.emission = Color(0.10, 0.34, 0.26) * pulse

	if external_model:
		_update_external_animation(speed_ratio, moving)
		return

	if moving:
		walk_phase += delta * lerpf(3.8, 9.4, speed_ratio)

	var settle := minf(delta * 10.5, 1.0)
	var stride := sin(walk_phase) * 0.56 * speed_ratio if moving else 0.0
	var arm_stride := sin(walk_phase + PI) * 0.42 * speed_ratio if moving else 0.0

	left_leg.rotation.x = lerpf(left_leg.rotation.x, stride, settle)
	right_leg.rotation.x = lerpf(right_leg.rotation.x, -stride, settle)

	# Bend each knee naturally during the backswing instead of stiff peg-legs.
	var left_bend := maxf(0.0, -stride) * 0.85 if moving else 0.04
	var right_bend := maxf(0.0, stride) * 0.85 if moving else 0.04
	left_knee.rotation.x = lerpf(left_knee.rotation.x, -left_bend, settle)
	right_knee.rotation.x = lerpf(right_knee.rotation.x, -right_bend, settle)

	left_arm.rotation.x = lerpf(left_arm.rotation.x, arm_stride, settle)
	right_arm.rotation.x = lerpf(right_arm.rotation.x, -arm_stride, settle)
	left_elbow.rotation.x = lerpf(left_elbow.rotation.x, 0.28 + maxf(0.0, arm_stride) * 0.45, settle)
	right_elbow.rotation.x = lerpf(right_elbow.rotation.x, 0.28 + maxf(0.0, -arm_stride) * 0.45, settle)

	var breath := sin(idle_clock * 1.75) * 0.008
	var bob := absf(sin(walk_phase)) * 0.032 * speed_ratio if moving else 0.0
	body.position.y = lerpf(body.position.y, 0.96 + breath + bob, minf(delta * 9.0, 1.0))
	body.rotation.x = lerpf(body.rotation.x, -0.075 * speed_ratio if moving else 0.0, settle)
	body.rotation.z = lerpf(body.rotation.z, sin(walk_phase) * 0.025 * speed_ratio if moving else 0.0, settle)

	if cloak_pivot:
		var cloak_billow := lerpf(0.06, 0.34, speed_ratio) + sin(idle_clock * 2.2) * 0.025
		cloak_pivot.rotation.x = lerpf(cloak_pivot.rotation.x, cloak_billow, minf(delta * 7.0, 1.0))

	if head_pivot:
		head_pivot.rotation.x = lerpf(head_pivot.rotation.x, 0.04 * speed_ratio, settle)


func _update_external_animation(speed_ratio: float, moving: bool) -> void:
	if external_anim == null:
		return
	var target := "Idle"
	if moving:
		target = "Run" if (speed_ratio > 0.68 and external_anim.has_animation("Run")) else "Walk"
	if external_anim.has_animation(target) and external_anim.current_animation != target:
		external_anim.play(target, 0.18)


func _build_knight() -> void:
	var steel := ProceduralTextures.get_dark_iron_material()
	var dark_steel := _make_material(Color(0.11, 0.13, 0.16), 0.72, 0.48)
	var brass_trim := _make_material(Color(0.45, 0.36, 0.21), 0.68, 0.44)
	var surcoat := _make_material(Color(0.095, 0.125, 0.175), 0.0, 0.92)
	var cloak_mat := _make_material(Color(0.065, 0.095, 0.155), 0.0, 0.95)
	var leather := _make_material(Color(0.17, 0.11, 0.075), 0.05, 0.86)
	var chainmail := _make_material(Color(0.18, 0.19, 0.21), 0.55, 0.62)
	var visor_void := _make_material(Color(0.015, 0.02, 0.03), 0.0, 0.98)

	body = Node3D.new()
	body.name = "Body"
	body.position.y = 0.96
	add_child(body)

	# Armored torso: chainmail underlayer + layered plate cuirass + brass chest trim.
	_add_capsule(body, "MailGambeson", 0.215, 0.68, Vector3(0, -0.02, 0), chainmail)
	_add_box(body, "Cuirass", Vector3(0.43, 0.46, 0.30), Vector3(0, 0.10, -0.01), steel)
	_add_box(body, "BreastplateRidge", Vector3(0.12, 0.42, 0.33), Vector3(0, 0.10, -0.02), dark_steel)
	_add_box(body, "CuirassTrim", Vector3(0.445, 0.055, 0.315), Vector3(0, 0.30, -0.01), brass_trim)
	_add_box(body, "Gorget", Vector3(0.24, 0.10, 0.24), Vector3(0, 0.37, 0.0), dark_steel)

	# Tabard & leather sword belt + tassets.
	_add_box(body, "TabardFront", Vector3(0.32, 0.44, 0.26), Vector3(0, -0.22, -0.02), surcoat)
	_add_box(body, "Belt", Vector3(0.45, 0.09, 0.32), Vector3(0, -0.15, 0), leather)
	_add_box(body, "BeltBuckle", Vector3(0.09, 0.09, 0.035), Vector3(0, -0.15, -0.17), brass_trim)
	_add_box(body, "LeftTasset", Vector3(0.16, 0.22, 0.24), Vector3(-0.18, -0.25, -0.01), dark_steel)
	_add_box(body, "RightTasset", Vector3(0.16, 0.22, 0.24), Vector3(0.18, -0.25, -0.01), dark_steel)

	# Articulated dark cobalt travel cloak + shoulder mantle.
	_add_box(body, "ShoulderMantle", Vector3(0.56, 0.12, 0.34), Vector3(0, 0.31, 0.03), cloak_mat)
	cloak_pivot = Node3D.new()
	cloak_pivot.name = "BackCloakPivot"
	cloak_pivot.position = Vector3(0, 0.32, 0.16)
	body.add_child(cloak_pivot)
	_add_box(cloak_pivot, "BackCloak", Vector3(0.44, 0.88, 0.05), Vector3(0, -0.44, 0.03), cloak_mat)
	_add_box(cloak_pivot, "CloakHem", Vector3(0.50, 0.16, 0.045), Vector3(0, -0.86, 0.035), cloak_mat)

	# Sallet/Barbute Knight Helm + visor slit + hood collar.
	head_pivot = Node3D.new()
	head_pivot.name = "HeadPivot"
	head_pivot.position = Vector3(0, 0.42, 0)
	body.add_child(head_pivot)
	_add_sphere(head_pivot, "HelmCrown", 0.165, Vector3(0, 0.14, 0.0), steel)
	_add_box(head_pivot, "HelmFaceGuard", Vector3(0.26, 0.21, 0.25), Vector3(0, 0.09, -0.03), dark_steel)
	_add_box(head_pivot, "VisorSlit", Vector3(0.21, 0.04, 0.04), Vector3(0, 0.12, -0.15), visor_void)
	_add_box(head_pivot, "HelmBrow", Vector3(0.28, 0.045, 0.26), Vector3(0, 0.16, -0.04), brass_trim)
	_add_box(head_pivot, "HelmTail", Vector3(0.22, 0.12, 0.18), Vector3(0, 0.08, 0.12), dark_steel)
	_add_sphere(head_pivot, "TravelHood", 0.182, Vector3(0, 0.15, 0.03), cloak_mat)

	# Slung longsword + scabbard across the knight's back.
	var scabbard := Node3D.new()
	scabbard.name = "BackLongsword"
	scabbard.position = Vector3(0.02, 0.08, 0.21)
	scabbard.rotation = Vector3(0.06, 0.0, 0.56)
	_add_box(scabbard, "ScabbardBody", Vector3(0.075, 0.96, 0.04), Vector3(0, -0.10, 0), leather)
	_add_box(scabbard, "ScabbardChape", Vector3(0.082, 0.14, 0.045), Vector3(0, -0.54, 0), brass_trim)
	_add_box(scabbard, "Crossguard", Vector3(0.26, 0.04, 0.05), Vector3(0, 0.39, 0), brass_trim)
	_add_box(scabbard, "SwordGrip", Vector3(0.04, 0.22, 0.04), Vector3(0, 0.50, 0), leather)
	_add_sphere(scabbard, "SwordPommel", 0.045, Vector3(0, 0.62, 0), brass_trim)
	body.add_child(scabbard)

	_attach_communicator_nodes(body)

	var arm_left := _make_arm(-1.0, steel, dark_steel, chainmail, brass_trim)
	left_arm = arm_left["shoulder"] as Node3D
	left_elbow = arm_left["elbow"] as Node3D
	add_child(left_arm)

	var arm_right := _make_arm(1.0, steel, dark_steel, chainmail, brass_trim)
	right_arm = arm_right["shoulder"] as Node3D
	right_elbow = arm_right["elbow"] as Node3D
	add_child(right_arm)

	var leg_left := _make_leg(-1.0, chainmail, steel, dark_steel, leather)
	left_leg = leg_left["hip"] as Node3D
	left_knee = leg_left["knee"] as Node3D
	add_child(left_leg)

	var leg_right := _make_leg(1.0, chainmail, steel, dark_steel, leather)
	right_leg = leg_right["hip"] as Node3D
	right_knee = leg_right["knee"] as Node3D
	add_child(right_leg)


func _attach_communicator_nodes(target_parent: Node3D) -> void:
	# Every crew member carries the same expedition-band communicator; its
	# voice channel remains a future multiplayer/audio milestone.
	var communicator_material := _make_material(Color(0.22, 0.25, 0.24), 0.42, 0.45)
	var communicator := _add_box(target_parent, "FieldCommunicator", Vector3(0.11, 0.16, 0.06), Vector3(-0.205, 0.14, -0.16), communicator_material)
	communicator.rotation.z = -0.10
	communicator_indicator_mat = _make_material(Color(0.35, 0.62, 0.56), 0.15, 0.35)
	communicator_indicator_mat.emission_enabled = true
	communicator_indicator_mat.emission = Color(0.10, 0.34, 0.26)
	_add_sphere(target_parent, "CommunicatorIndicator", 0.022, Vector3(-0.205, 0.18, -0.196), communicator_indicator_mat)


func _make_arm(
	side: float,
	steel_mat: Material,
	dark_steel_mat: Material,
	mail_mat: Material,
	trim_mat: Material
) -> Dictionary:
	var shoulder := Node3D.new()
	shoulder.name = "LeftArm" if side < 0.0 else "RightArm"
	shoulder.position = Vector3(side * 0.295, 1.22, 0.0)

	# Layered knight pauldron + upper sleeve.
	_add_sphere(shoulder, "PauldronDome", 0.13, Vector3(side * 0.02, 0.03, 0.0), steel_mat)
	_add_box(shoulder, "PauldronTrim", Vector3(0.22, 0.04, 0.22), Vector3(side * 0.02, -0.05, 0.0), trim_mat)
	_add_capsule(shoulder, "UpperArm", 0.082, 0.36, Vector3(0, -0.18, 0), mail_mat)

	var elbow := Node3D.new()
	elbow.name = "Elbow"
	elbow.position.y = -0.35
	shoulder.add_child(elbow)
	_add_sphere(elbow, "Couter", 0.078, Vector3(0, 0.0, 0.02), dark_steel_mat)
	_add_box(elbow, "Vambrace", Vector3(0.13, 0.28, 0.13), Vector3(0, -0.15, 0), steel_mat)
	_add_box(elbow, "Gauntlet", Vector3(0.11, 0.13, 0.13), Vector3(0, -0.33, -0.01), dark_steel_mat)
	return {"shoulder": shoulder, "elbow": elbow}


func _make_leg(
	side: float,
	mail_mat: Material,
	steel_mat: Material,
	dark_steel_mat: Material,
	leather_mat: Material
) -> Dictionary:
	var hip := Node3D.new()
	hip.name = "LeftLeg" if side < 0.0 else "RightLeg"
	hip.position = Vector3(side * 0.125, 0.85, 0.0)
	_add_capsule(hip, "Thigh", 0.105, 0.44, Vector3(0, -0.20, 0), mail_mat)
	_add_box(hip, "CuissePlate", Vector3(0.16, 0.28, 0.17), Vector3(0, -0.19, -0.02), dark_steel_mat)

	var knee := Node3D.new()
	knee.name = "Knee"
	knee.position.y = -0.40
	hip.add_child(knee)
	_add_sphere(knee, "Poleyn", 0.09, Vector3(0, 0.0, -0.03), steel_mat)
	_add_box(knee, "Greave", Vector3(0.145, 0.34, 0.15), Vector3(0, -0.19, -0.01), steel_mat)
	_add_box(knee, "SabatonBoot", Vector3(0.18, 0.14, 0.30), Vector3(0, -0.38, -0.06), leather_mat)
	return {"hip": hip, "knee": knee}


func _find_animation_player(root_node: Node) -> AnimationPlayer:
	if root_node is AnimationPlayer:
		return root_node as AnimationPlayer
	for child in root_node.get_children():
		var found := _find_animation_player(child)
		if found:
			return found
	return null


func _make_material(color: Color, metallic: float = 0.0, roughness_val: float = 0.90) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness_val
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