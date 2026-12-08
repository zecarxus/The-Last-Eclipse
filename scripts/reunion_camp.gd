extends Node3D

const PRESENTATION_SCRIPT := preload("res://scripts/player_presentation.gd")
const INTERACTABLE_SCRIPT := preload("res://scripts/interactable.gd")
const ProceduralTextures := preload("res://scripts/procedural_textures.gd")

var fire_core: MeshInstance3D
var fire_inner_core: MeshInstance3D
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
	var pulse := 0.5 + 0.5 * sin(fire_clock * 4.3)
	var micro := 0.5 + 0.5 * sin(fire_clock * 11.7)
	if fire_core:
		fire_core.scale = Vector3(0.84 + pulse * 0.12, 0.94 + micro * 0.26, 0.84 + pulse * 0.12)
		fire_core.rotation.y += delta * 0.35
	if fire_inner_core:
		fire_inner_core.scale = Vector3(0.75 + micro * 0.14, 0.90 + pulse * 0.22, 0.75 + micro * 0.14)
	if fire_glow:
		fire_glow.light_energy = 0.76 + pulse * 0.22 + micro * 0.08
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
	var stone_material := ProceduralTextures.get_gothic_stone_material(Color(0.74, 0.80, 0.88))
	var ash_material := StandardMaterial3D.new()
	ash_material.albedo_color = Color(0.055, 0.055, 0.06)
	ash_material.roughness = 1.0

	var ash_bed := MeshInstance3D.new()
	var ash_mesh := CylinderMesh.new()
	ash_mesh.top_radius = 0.72
	ash_mesh.bottom_radius = 0.78
	ash_mesh.height = 0.06
	ash_mesh.radial_segments = 10
	ash_mesh.material = ash_material
	ash_bed.mesh = ash_mesh
	ash_bed.position.y = 0.03
	add_child(ash_bed)

	for i in range(10):
		var stone := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = 0.23
		mesh.height = 0.17
		mesh.radial_segments = 7
		mesh.rings = 3
		mesh.material = stone_material
		stone.mesh = mesh
		var angle := TAU * float(i) / 10.0
		stone.position = Vector3(cos(angle) * 0.84, 0.09, sin(angle) * 0.84)
		stone.rotation.y = angle
		stone.scale = Vector3(1.05, 0.75, 1.25)
		add_child(stone)

	var log_material := ProceduralTextures.get_pine_bark_material()
	for i in range(4):
		var log := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.095
		mesh.bottom_radius = 0.13
		mesh.height = 1.45
		mesh.radial_segments = 7
		mesh.material = log_material
		log.mesh = mesh
		var angle := float(i) * TAU / 4.0 + 0.3
		log.position = Vector3(cos(angle) * 0.16, 0.22, sin(angle) * 0.16)
		log.rotation = Vector3(1.22, angle, 0.0)
		add_child(log)

	var outer_flame_mat := StandardMaterial3D.new()
	outer_flame_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	outer_flame_mat.albedo_color = Color(0.95, 0.36, 0.10)
	outer_flame_mat.emission_enabled = true
	outer_flame_mat.emission = Color(1.0, 0.28, 0.06) * 1.35

	fire_core = MeshInstance3D.new()
	fire_core.name = "CampfireGlow"
	var flame_mesh := CylinderMesh.new()
	flame_mesh.top_radius = 0.02
	flame_mesh.bottom_radius = 0.34
	flame_mesh.height = 0.92
	flame_mesh.radial_segments = 7
	flame_mesh.material = outer_flame_mat
	fire_core.mesh = flame_mesh
	fire_core.position = Vector3(0, 0.56, 0)
	add_child(fire_core)

	var inner_flame_mat := StandardMaterial3D.new()
	inner_flame_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	inner_flame_mat.albedo_color = Color(1.0, 0.78, 0.32)
	inner_flame_mat.emission_enabled = true
	inner_flame_mat.emission = Color(1.0, 0.70, 0.22) * 1.55

	fire_inner_core = MeshInstance3D.new()
	fire_inner_core.name = "CampfireInnerFlame"
	var inner_mesh := CylinderMesh.new()
	inner_mesh.top_radius = 0.015
	inner_mesh.bottom_radius = 0.19
	inner_mesh.height = 0.62
	inner_mesh.radial_segments = 6
	inner_mesh.material = inner_flame_mat
	fire_inner_core.mesh = inner_mesh
	fire_inner_core.position = Vector3(0, 0.44, 0)
	add_child(fire_inner_core)

	fire_glow = OmniLight3D.new()
	fire_glow.name = "CampfireLight"
	fire_glow.position = Vector3(0, 1.15, 0)
	fire_glow.light_color = Color(1.0, 0.52, 0.24)
	fire_glow.light_energy = 0.85
	fire_glow.omni_range = 8.2
	fire_glow.shadow_enabled = false
	add_child(fire_glow)


func _build_camp_supplies() -> void:
	var timber := ProceduralTextures.get_weathered_timber_material()
	var iron := ProceduralTextures.get_dark_iron_material()

	# Simple canvas shelter awning behind the firepit.
	var canvas_mat := StandardMaterial3D.new()
	canvas_mat.albedo_color = Color(0.14, 0.17, 0.22)
	canvas_mat.roughness = 0.96
	canvas_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	var shelter := Node3D.new()
	shelter.name = "CampShelter"
	shelter.position = Vector3(-2.8, 0.0, -3.1)
	shelter.rotation.y = 0.62
	for side_x in [-1.4, 1.4]:
		var front_pole := MeshInstance3D.new()
		var pole_mesh := CylinderMesh.new()
		pole_mesh.top_radius = 0.045
		pole_mesh.bottom_radius = 0.06
		pole_mesh.height = 1.85
		pole_mesh.radial_segments = 6
		pole_mesh.material = timber
		front_pole.mesh = pole_mesh
		front_pole.position = Vector3(side_x, 0.92, 0.75)
		shelter.add_child(front_pole)

	var ridge := MeshInstance3D.new()
	var ridge_mesh := BoxMesh.new()
	ridge_mesh.size = Vector3(3.1, 0.08, 0.08)
	ridge_mesh.material = timber
	ridge.mesh = ridge_mesh
	ridge.position = Vector3(0, 1.82, 0.75)
	shelter.add_child(ridge)

	var tarp := MeshInstance3D.new()
	var tarp_mesh := BoxMesh.new()
	tarp_mesh.size = Vector3(3.0, 0.04, 2.35)
	tarp_mesh.material = canvas_mat
	tarp.mesh = tarp_mesh
	tarp.position = Vector3(0, 1.25, -0.20)
	tarp.rotation.x = 0.56
	shelter.add_child(tarp)
	add_child(shelter)

	# Rolled wool bedrolls + blanket pillows.
	var bedroll_materials: Array[StandardMaterial3D] = []
	for tint in [Color(0.17, 0.20, 0.26), Color(0.24, 0.17, 0.12)]:
		var material := StandardMaterial3D.new()
		material.albedo_color = tint
		material.roughness = 0.98
		bedroll_materials.append(material)
	for i in range(3):
		var angle := TAU * float(i) / 3.0 + 0.28
		var bedroll := MeshInstance3D.new()
		bedroll.name = "Bedroll_%02d" % (i + 1)
		var roll_mesh := BoxMesh.new()
		roll_mesh.size = Vector3(0.76, 0.12, 1.38)
		roll_mesh.material = bedroll_materials[i % bedroll_materials.size()]
		bedroll.mesh = roll_mesh
		bedroll.position = Vector3(cos(angle) * 4.15, 0.08, sin(angle) * 4.15)
		bedroll.rotation.y = -angle
		add_child(bedroll)

		var pillow := MeshInstance3D.new()
		var pillow_mesh := BoxMesh.new()
		pillow_mesh.size = Vector3(0.62, 0.14, 0.28)
		pillow_mesh.material = bedroll_materials[(i + 1) % bedroll_materials.size()]
		pillow.mesh = pillow_mesh
		pillow.position = Vector3(0, 0.09, -0.45)
		bedroll.add_child(pillow)

	# Supply crates + wooden log seats near the fire.
	for i in range(2):
		var supply := MeshInstance3D.new()
		supply.name = "SupplyBundle_%02d" % (i + 1)
		var bundle_mesh := BoxMesh.new()
		bundle_mesh.size = Vector3(0.74, 0.46, 0.54)
		bundle_mesh.material = timber
		supply.mesh = bundle_mesh
		supply.position = Vector3(-2.2 + float(i) * 4.4, 0.23, 1.9)
		supply.rotation.y = 0.25 if i == 0 else -0.35
		add_child(supply)

	for seat_idx in range(2):
		var seat := MeshInstance3D.new()
		var seat_mesh := CylinderMesh.new()
		seat_mesh.top_radius = 0.22
		seat_mesh.bottom_radius = 0.26
		seat_mesh.height = 0.42
		seat_mesh.radial_segments = 8
		seat_mesh.material = timber
		seat.mesh = seat_mesh
		seat.position = Vector3(-1.85 if seat_idx == 0 else 1.65, 0.21, -0.95)
		add_child(seat)

	# Hanging iron CampLantern on a hooked timber post.
	var lantern_post := MeshInstance3D.new()
	lantern_post.name = "CampLanternPost"
	var post_mesh := CylinderMesh.new()
	post_mesh.top_radius = 0.05
	post_mesh.bottom_radius = 0.07
	post_mesh.height = 1.95
	post_mesh.radial_segments = 6
	post_mesh.material = timber
	lantern_post.mesh = post_mesh
	lantern_post.position = Vector3(-4.1, 0.97, -0.5)
	add_child(lantern_post)

	var hook_arm := MeshInstance3D.new()
	var arm_mesh := BoxMesh.new()
	arm_mesh.size = Vector3(0.45, 0.06, 0.06)
	arm_mesh.material = iron
	hook_arm.mesh = arm_mesh
	hook_arm.position = Vector3(-3.90, 1.88, -0.5)
	add_child(hook_arm)

	var lantern := MeshInstance3D.new()
	lantern.name = "CampLantern"
	var lantern_mesh := SphereMesh.new()
	lantern_mesh.radius = 0.14
	lantern_mesh.height = 0.26
	lantern_mesh.radial_segments = 8
	lantern_mesh.rings = 4
	var lantern_material := StandardMaterial3D.new()
	lantern_material.albedo_color = Color(0.95, 0.65, 0.30)
	lantern_material.emission_enabled = true
	lantern_material.emission = Color(0.92, 0.48, 0.14) * 0.95
	lantern_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lantern_mesh.material = lantern_material
	lantern.mesh = lantern_mesh
	lantern.position = Vector3(-3.72, 1.68, -0.5)
	add_child(lantern)


func _build_barbecue() -> void:
	# A small, low-poly grill becomes the focus of the reunion scene once all
	# five separated companions have been found.
	var grill_root := Node3D.new()
	grill_root.name = "BarbecueGrill"
	grill_root.position = Vector3(2.0, 0.0, 0.85)
	add_child(grill_root)

	var iron := ProceduralTextures.get_dark_iron_material()
	var timber := ProceduralTextures.get_weathered_timber_material()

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
	food_material.albedo_color = Color(0.45, 0.21, 0.12)
	food_material.roughness = 0.90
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
	# Five companions plus the player make the six-person crew.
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

		var pack := MeshInstance3D.new()
		pack.name = "TravelPack"
		var pack_mesh := BoxMesh.new()
		pack_mesh.size = Vector3(0.32, 0.40, 0.18)
		var pack_material := StandardMaterial3D.new()
		var pack_tints := [
			Color(0.24, 0.16, 0.10),
			Color(0.16, 0.21, 0.22),
			Color(0.25, 0.22, 0.14),
			Color(0.18, 0.15, 0.21),
			Color(0.22, 0.18, 0.12)
		]
		pack_material.albedo_color = pack_tints[i]
		pack_material.roughness = 0.96
		pack_mesh.material = pack_material
		pack.mesh = pack_mesh
		pack.position = Vector3(0, 1.0, 0.26)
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