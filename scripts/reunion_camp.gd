extends Node3D

const PRESENTATION_SCRIPT := preload("res://scripts/player_presentation.gd")

var fire_core: MeshInstance3D
var fire_glow: OmniLight3D
var fire_clock: float = 0.0
var companions: Array[Node3D] = []

func _ready() -> void:
	_build_firepit()
	_build_companions()

func _process(delta: float) -> void:
	fire_clock += delta
	var pulse := 0.5 + 0.5 * sin(fire_clock * 4.1)
	if fire_core:
		fire_core.scale = Vector3(0.78 + pulse * 0.10, 0.92 + pulse * 0.24, 0.78 + pulse * 0.10)
		fire_core.rotation.y += delta * 0.32
	if fire_glow:
		fire_glow.light_energy = 0.62 + pulse * 0.22
	for companion in companions:
		if is_instance_valid(companion):
			companion.call("update_motion", delta, Vector3.ZERO, 3.5, true)

func _build_firepit() -> void:
	var stone_material := StandardMaterial3D.new()
	stone_material.albedo_color = Color(0.12, 0.15, 0.18)
	stone_material.roughness = 1.0
	for i in range(8):
		var stone := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = 0.24
		mesh.height = 0.16
		mesh.radial_segments = 7
		mesh.rings = 3
		mesh.material = stone_material
		stone.mesh = mesh
		var angle := TAU * float(i) / 8.0
		stone.position = Vector3(cos(angle) * 0.82, 0.09, sin(angle) * 0.82)
		stone.scale = Vector3(1.0, 0.7, 1.25)
		add_child(stone)

	var log_material := StandardMaterial3D.new()
	log_material.albedo_color = Color(0.16, 0.095, 0.055)
	log_material.roughness = 1.0
	for i in range(3):
		var log := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.12
		mesh.bottom_radius = 0.14
		mesh.height = 1.55
		mesh.radial_segments = 7
		mesh.material = log_material
		log.mesh = mesh
		log.position = Vector3(0, 0.16 + float(i) * 0.04, 0)
		log.rotation = Vector3(PI * 0.5, float(i) * TAU / 3.0, 0)
		add_child(log)

	var flame_material := StandardMaterial3D.new()
	flame_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flame_material.albedo_color = Color(0.95, 0.34, 0.10)
	flame_material.emission_enabled = true
	flame_material.emission = Color(1.0, 0.22, 0.045) * 1.35
	fire_core = MeshInstance3D.new()
	fire_core.name = "CampfireGlow"
	var flame_mesh := SphereMesh.new()
	flame_mesh.radius = 0.36
	flame_mesh.height = 0.95
	flame_mesh.radial_segments = 8
	flame_mesh.rings = 5
	flame_mesh.material = flame_material
	fire_core.mesh = flame_mesh
	fire_core.position = Vector3(0, 0.55, 0)
	fire_core.scale = Vector3(0.82, 1.0, 0.82)
	add_child(fire_core)

	fire_glow = OmniLight3D.new()
	fire_glow.name = "CampfireLight"
	fire_glow.position = Vector3(0, 1.05, 0)
	fire_glow.light_color = Color(1.0, 0.48, 0.22)
	fire_glow.light_energy = 0.72
	fire_glow.omni_range = 7.0
	fire_glow.shadow_enabled = false
	add_child(fire_glow)

func _build_companions() -> void:
	# Five companions plus the player make the six-person crew. This is a
	# quiet reunion/camp tableau, not a final character-design pass.
	var center := Vector3(0, 0, 0)
	var radius := 3.0
	for i in range(5):
		var angle := -PI * 0.5 + TAU * float(i) / 5.0
		var companion := Node3D.new()
		companion.name = "Companion_%02d" % (i + 1)
		companion.set_script(PRESENTATION_SCRIPT)
		companion.position = center + Vector3(cos(angle) * radius, 0, sin(angle) * radius)
		var toward_fire := center - companion.position
		companion.rotation.y = atan2(-toward_fire.x, -toward_fire.z)
		companion.scale = Vector3.ONE * (0.96 + float(i % 3) * 0.035)
		add_child(companion)
		companions.append(companion)

		# Small individual gear accents distinguish silhouettes without
		# pretending these placeholders are the final six character designs.
		var pack := MeshInstance3D.new()
		pack.name = "TravelPack"
		var pack_mesh := BoxMesh.new()
		pack_mesh.size = Vector3(0.34, 0.42, 0.20)
		var pack_material := StandardMaterial3D.new()
		var pack_tints := [
			Color(0.24, 0.16, 0.10),
			Color(0.16, 0.21, 0.22),
			Color(0.25, 0.22, 0.14),
			Color(0.18, 0.15, 0.21),
			Color(0.22, 0.18, 0.12)
		]
		pack_material.albedo_color = pack_tints[i]
		pack_material.roughness = 1.0
		pack_mesh.material = pack_material
		pack.mesh = pack_mesh
		pack.position = Vector3(0, 1.0, 0.23)
		companion.add_child(pack)
