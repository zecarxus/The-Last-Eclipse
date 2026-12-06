extends Node3D

const PRESENTATION_SCRIPT := preload("res://scripts/player_presentation.gd")
const INTERACTABLE_SCRIPT := preload("res://scripts/interactable.gd")

var fire_core: MeshInstance3D
var fire_glow: OmniLight3D
var fire_clock: float = 0.0
var companions: Array[Node3D] = []
var found_companions: int = 0

func _ready() -> void:
	_build_firepit()
	_build_camp_memory()
	_build_camp_supplies()
	_build_barbecue()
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
		if is_instance_valid(companion) and companion.visible:
			companion.call("update_motion", delta, Vector3.ZERO, 3.5, true)


func _build_camp_memory() -> void:
	# A quiet optional interaction gives the player a reason to approach the
	# fire without turning this staging scene into an unapproved cutscene.
	var memory := Node3D.new()
	memory.name = "CampfireRest"
	memory.set_script(INTERACTABLE_SCRIPT)
	memory.set("display_name", "The Crew's Camp")
	memory.set("description", "The fire has settled into a steady glow. Packs are set down and bedrolls are unrolled, but the others are still scattered somewhere in the forest. The camp is ready when they find their way back.")
	memory.position = Vector3(0, 0, 0)
	memory.add_to_group("interactables")
	add_child(memory)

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


func _build_camp_supplies() -> void:
	# A few practical traces make this read as a camp the crew prepared,
	# rather than five figures arranged around a decorative fire.
	var bedroll_materials: Array[StandardMaterial3D] = []
	for tint in [Color(0.19, 0.22, 0.25), Color(0.25, 0.19, 0.13)]:
		var material := StandardMaterial3D.new()
		material.albedo_color = tint
		material.roughness = 1.0
		bedroll_materials.append(material)

	for i in range(3):
		var angle := TAU * float(i) / 3.0 + 0.28
		var bedroll := MeshInstance3D.new()
		bedroll.name = "Bedroll_%02d" % (i + 1)
		var roll_mesh := BoxMesh.new()
		roll_mesh.size = Vector3(0.72, 0.12, 1.28)
		roll_mesh.material = bedroll_materials[i % bedroll_materials.size()]
		bedroll.mesh = roll_mesh
		bedroll.position = Vector3(cos(angle) * 4.15, 0.08, sin(angle) * 4.15)
		bedroll.rotation.y = -angle
		add_child(bedroll)

	var supply_material := StandardMaterial3D.new()
	supply_material.albedo_color = Color(0.20, 0.15, 0.095)
	supply_material.roughness = 1.0
	for i in range(2):
		var supply := MeshInstance3D.new()
		supply.name = "SupplyBundle_%02d" % (i + 1)
		var bundle_mesh := SphereMesh.new()
		bundle_mesh.radius = 0.34
		bundle_mesh.height = 0.58
		bundle_mesh.radial_segments = 7
		bundle_mesh.rings = 4
		bundle_mesh.material = supply_material
		supply.mesh = bundle_mesh
		supply.position = Vector3(-2.2 + float(i) * 4.4, 0.28, 1.9)
		supply.scale = Vector3(1.0, 0.82, 1.15)
		add_child(supply)

	var lantern_post := MeshInstance3D.new()
	lantern_post.name = "CampLanternPost"
	var post_mesh := CylinderMesh.new()
	post_mesh.top_radius = 0.045
	post_mesh.bottom_radius = 0.065
	post_mesh.height = 1.65
	post_mesh.radial_segments = 6
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.16, 0.11, 0.075)
	wood.roughness = 1.0
	post_mesh.material = wood
	lantern_post.mesh = post_mesh
	lantern_post.position = Vector3(-4.1, 0.82, -0.5)
	add_child(lantern_post)

	var lantern := MeshInstance3D.new()
	lantern.name = "CampLantern"
	var lantern_mesh := SphereMesh.new()
	lantern_mesh.radius = 0.16
	lantern_mesh.height = 0.32
	lantern_mesh.radial_segments = 7
	lantern_mesh.rings = 4
	var lantern_material := StandardMaterial3D.new()
	lantern_material.albedo_color = Color(0.92, 0.62, 0.30)
	lantern_material.emission_enabled = true
	lantern_material.emission = Color(0.42, 0.20, 0.07)
	lantern_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lantern_mesh.material = lantern_material
	lantern.mesh = lantern_mesh
	lantern.position = Vector3(-4.1, 1.65, -0.5)
	add_child(lantern)


func _build_barbecue() -> void:
	# A small, low-poly grill becomes the focus of the reunion scene once all
	# five separated companions have been found.
	var grill_root := Node3D.new()
	grill_root.name = "BarbecueGrill"
	grill_root.position = Vector3(2.0, 0.0, 0.85)
	add_child(grill_root)

	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color(0.12, 0.14, 0.15)
	iron.metallic = 0.38
	iron.roughness = 0.78
	var timber := StandardMaterial3D.new()
	timber.albedo_color = Color(0.19, 0.12, 0.075)
	timber.roughness = 1.0
	for side in [-1.0, 1.0]:
		var leg := MeshInstance3D.new()
		var leg_mesh := BoxMesh.new()
		leg_mesh.size = Vector3(0.12, 0.68, 0.12)
		leg_mesh.material = timber
		leg.mesh = leg_mesh
		leg.position = Vector3(side * 0.62, 0.34, 0.0)
		grill_root.add_child(leg)

	var frame := MeshInstance3D.new()
	var frame_mesh := BoxMesh.new()
	frame_mesh.size = Vector3(1.55, 0.10, 0.78)
	frame_mesh.material = iron
	frame.mesh = frame_mesh
	frame.position.y = 0.70
	grill_root.add_child(frame)

	for bar_index in range(7):
		var bar := MeshInstance3D.new()
		var bar_mesh := CylinderMesh.new()
		bar_mesh.top_radius = 0.018
		bar_mesh.bottom_radius = 0.018
		bar_mesh.height = 1.42
		bar_mesh.radial_segments = 5
		bar_mesh.material = iron
		bar.mesh = bar_mesh
		bar.rotation.z = PI * 0.5
		bar.position = Vector3(0.0, 0.76, -0.29 + float(bar_index) * 0.095)
		grill_root.add_child(bar)

	var food_material := StandardMaterial3D.new()
	food_material.albedo_color = Color(0.43, 0.20, 0.12)
	food_material.roughness = 0.92
	var skewer_material := StandardMaterial3D.new()
	skewer_material.albedo_color = Color(0.34, 0.23, 0.13)
	for skewer_index in range(3):
		var skewer := MeshInstance3D.new()
		var skewer_mesh := CylinderMesh.new()
		skewer_mesh.top_radius = 0.012
		skewer_mesh.bottom_radius = 0.012
		skewer_mesh.height = 0.68
		skewer_mesh.radial_segments = 5
		skewer_mesh.material = skewer_material
		skewer.mesh = skewer_mesh
		skewer.rotation.z = PI * 0.5
		skewer.position = Vector3(0.0, 0.84, -0.20 + float(skewer_index) * 0.20)
		grill_root.add_child(skewer)
		for food_index in range(3):
			var food := MeshInstance3D.new()
			var food_mesh := SphereMesh.new()
			food_mesh.radius = 0.095
			food_mesh.height = 0.16
			food_mesh.radial_segments = 6
			food_mesh.rings = 3
			food_mesh.material = food_material
			food.mesh = food_mesh
			food.position = Vector3(-0.22 + float(food_index) * 0.22, 0.86, -0.20 + float(skewer_index) * 0.20)
			food.scale = Vector3(1.0, 0.82, 1.0)
			grill_root.add_child(food)

	var memory := Node3D.new()
	memory.name = "CrewBarbecue"
	memory.set_script(INTERACTABLE_SCRIPT)
	memory.set("display_name", "Crew Barbecue")
	memory.set("description", "The little grill is ready, but the others are still scattered somewhere in the forest.")
	memory.set("interaction_enabled", false)
	memory.position = Vector3(2.0, 0.0, 2.0)
	memory.add_to_group("interactables")
	add_child(memory)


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
		companion.visible = false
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


func reveal_companion(index: int) -> bool:
	if index < 0 or index >= companions.size():
		return false
	var companion := companions[index]
	if companion.visible:
		return false
	companion.visible = true
	found_companions += 1
	return true

func get_found_companion_count() -> int:
	return found_companions
