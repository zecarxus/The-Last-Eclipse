extends RefCounted

const ProceduralTextures := preload("res://scripts/procedural_textures.gd")
const INTERACTABLE_SCRIPT := preload("res://scripts/interactable.gd")


static func build_stairwell_structure(entrance: StaticBody3D) -> void:
	var stone := ProceduralTextures.get_gothic_stone_material(Color(0.78, 0.84, 0.92))
	var trim_stone := ProceduralTextures.get_gothic_stone_material(Color(0.58, 0.65, 0.76))
	var iron := ProceduralTextures.get_dark_iron_material()
	var dark_void := _make_flat_material(Color(0.012, 0.018, 0.024), 1.0, 0.0)

	# Flanked stone arch pillars + carved lintel.
	_add_box(entrance, "StairBase", Vector3(3.1, 0.22, 1.25), Vector3(0, 0.11, 0), trim_stone)
	for side in [-1.0, 1.0]:
		_add_box(entrance, "PostPillar", Vector3(0.62, 2.35, 0.85), Vector3(side * 1.15, 1.22, 0), stone)
		_add_box(entrance, "PostCap", Vector3(0.76, 0.22, 0.96), Vector3(side * 1.15, 2.35, 0), trim_stone)

	_add_box(entrance, "ArchLintel", Vector3(3.05, 0.52, 0.96), Vector3(0, 2.58, 0), stone)
	_add_box(entrance, "ArchKeystone", Vector3(0.58, 0.66, 1.04), Vector3(0, 2.66, 0), trim_stone)

	# Descending recessed stone stair steps into darkness.
	for step_i in range(4):
		var step_y := 0.22 - float(step_i) * 0.12
		var step_z := -0.10 - float(step_i) * 0.22
		_add_box(entrance, "StairStep_%02d" % step_i, Vector3(1.62, 0.14, 0.28), Vector3(0, step_y, step_z), trim_stone)
	_add_box(entrance, "StairwellVoid", Vector3(1.66, 2.15, 0.10), Vector3(0, 1.25, -0.36), dark_void)

	# Broken iron gate bars + glowing lighthouse glyph threshold.
	for bar_x in [-0.62, -0.32, 0.34, 0.64]:
		_add_box(entrance, "GateBar", Vector3(0.06, 2.10, 0.06), Vector3(bar_x, 1.28, 0.16), iron)
	_add_box(entrance, "GateCrossbar", Vector3(1.52, 0.08, 0.08), Vector3(0, 1.55, 0.16), iron)

	var symbol := Label3D.new()
	symbol.text = "✦"
	symbol.position = Vector3(0, 2.66, 0.56)
	symbol.font_size = 34
	symbol.modulate = Color(0.55, 0.82, 0.78)
	entrance.add_child(symbol)


static func build_underground_chamber(parent: Node3D, center: Vector3) -> Dictionary:
	var stone := ProceduralTextures.get_gothic_stone_material(Color(0.78, 0.84, 0.92))
	var dark_stone := ProceduralTextures.get_gothic_stone_material(Color(0.52, 0.58, 0.66))
	var iron := ProceduralTextures.get_dark_iron_material()
	var bronze := _make_flat_material(Color(0.45, 0.36, 0.21), 0.42, 0.68)
	var glyph_glow := _make_emissive_material(Color(0.42, 0.78, 0.74), Color(0.24, 0.58, 0.56) * 0.9)

	# Stone floor + vaulted ceiling enclosure (no more open-top box).
	var floor_body := StaticBody3D.new()
	floor_body.name = "UndergroundChamberFloor"
	floor_body.position = center
	_add_box(floor_body, "FloorMesh", Vector3(14.5, 0.5, 14.5), Vector3.ZERO, dark_stone)
	var floor_col := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(14.5, 0.5, 14.5)
	floor_col.shape = floor_shape
	floor_body.add_child(floor_col)
	parent.add_child(floor_body)

	var ceiling_body := StaticBody3D.new()
	ceiling_body.name = "ChamberCeiling"
	ceiling_body.position = center + Vector3(0, 4.45, 0)
	_add_box(ceiling_body, "CeilingMesh", Vector3(14.5, 0.5, 14.5), Vector3.ZERO, dark_stone)
	var ceiling_col := CollisionShape3D.new()
	var ceiling_shape := BoxShape3D.new()
	ceiling_shape.size = Vector3(14.5, 0.5, 14.5)
	ceiling_col.shape = ceiling_shape
	ceiling_body.add_child(ceiling_col)
	parent.add_child(ceiling_body)

	# Vaulted stone ceiling ribs + four corner buttress pillars.
	for z_rib in [-4.5, 0.0, 4.5]:
		_add_box(parent, "CeilingBeam", Vector3(13.6, 0.48, 0.65), center + Vector3(0, 4.05, z_rib), stone)
	for cx in [-6.35, 6.35]:
		for cz in [-6.35, 6.35]:
			_add_box(parent, "VaultPillar", Vector3(1.1, 4.2, 1.1), center + Vector3(cx, 2.1, cz), dark_stone)

	# Perimeter walls.
	for data in [
		[Vector3(0, 2.1, -7.0), Vector3(14.0, 4.4, 0.5)],
		[Vector3(0, 2.1, 7.0), Vector3(14.0, 4.4, 0.5)],
		[Vector3(-7.0, 2.1, 0), Vector3(0.5, 4.4, 14.0)],
		[Vector3(7.0, 2.1, 0), Vector3(0.5, 4.4, 14.0)]
	]:
		var wall := StaticBody3D.new()
		wall.position = center + (data[0] as Vector3)
		_add_box(wall, "WallSlab", data[1] as Vector3, Vector3.ZERO, stone)
		var wall_col := CollisionShape3D.new()
		var wall_shape := BoxShape3D.new()
		wall_shape.size = data[1] as Vector3
		wall_col.shape = wall_shape
		wall.add_child(wall_col)
		parent.add_child(wall)

	# Wall sconce braziers + primary soft pale-teal ambient light.
	var chamber_light := OmniLight3D.new()
	chamber_light.position = center + Vector3(0, 3.3, -0.8)
	chamber_light.light_color = Color(0.64, 0.80, 0.84)
	chamber_light.light_energy = 1.45
	chamber_light.omni_range = 14.5
	chamber_light.shadow_enabled = false
	parent.add_child(chamber_light)

	for sx in [-6.45, 6.45]:
		for sz in [-3.2, 2.8]:
			var sconce := Node3D.new()
			sconce.position = center + Vector3(sx, 2.15, sz)
			var inward := -1.0 if sx > 0.0 else 1.0
			_add_box(sconce, "SconceBracket", Vector3(0.45, 0.08, 0.08), Vector3(inward * 0.22, 0, 0), iron)
			_add_box(sconce, "SconceCup", Vector3(0.24, 0.18, 0.24), Vector3(inward * 0.42, 0.12, 0), iron)
			var flame := MeshInstance3D.new()
			var fmesh := SphereMesh.new()
			fmesh.radius = 0.09
			fmesh.height = 0.18
			fmesh.radial_segments = 7
			fmesh.rings = 4
			fmesh.material = glyph_glow
			flame.mesh = fmesh
			flame.position = Vector3(inward * 0.42, 0.25, 0)
			sconce.add_child(flame)
			parent.add_child(sconce)

	# The Lighthouse Monument (stepped pedestal + obelisk + bronze frame + 6 stone basins).
	var monument := Node3D.new()
	monument.name = "LighthouseMonument"
	monument.position = center + Vector3(0, 0.25, -2.0)
	monument.set_script(INTERACTABLE_SCRIPT)
	monument.set("display_name", "The Lighthouse Monument")
	monument.set("description", "A carved lighthouse symbol matches the vessel that brought you here. Six shallow impressions circle the monument. The stone feels older than the kingdom above.")
	monument.add_to_group("interactables")

	_add_box(monument, "PedestalLower", Vector3(2.65, 0.35, 1.85), Vector3(0, 0.175, 0), dark_stone)
	_add_box(monument, "PedestalUpper", Vector3(2.15, 0.32, 1.45), Vector3(0, 0.50, 0), stone)
	_add_box(monument, "ObeliskShaft", Vector3(1.45, 1.85, 0.92), Vector3(0, 1.58, 0), stone)
	_add_box(monument, "ObeliskCap", Vector3(1.10, 0.38, 0.72), Vector3(0, 2.68, 0), dark_stone)
	_add_box(monument, "ReliefBorder", Vector3(0.95, 0.95, 0.08), Vector3(0, 1.60, 0.48), bronze)
	_add_box(monument, "ReliefPlate", Vector3(0.78, 0.78, 0.05), Vector3(0, 1.60, 0.51), dark_stone)

	var monument_col := CollisionShape3D.new()
	var monument_shape := BoxShape3D.new()
	monument_shape.size = Vector3(2.2, 2.6, 1.5)
	monument_col.shape = monument_shape
	monument_col.position.y = 1.3
	monument.add_child(monument_col)

	var symbol := Label3D.new()
	symbol.text = "✦"
	symbol.position = Vector3(0, 1.60, 0.56)
	symbol.font_size = 76
	symbol.modulate = Color(0.68, 0.92, 0.88)
	monument.add_child(symbol)
	parent.add_child(monument)

	# Six shallow stone basins circling the monument.
	var basin_void := _make_flat_material(Color(0.04, 0.05, 0.06), 1.0, 0.0)
	for impression_index in range(6):
		var angle := TAU * float(impression_index) / 6.0
		var ring_pos := center + Vector3(cos(angle) * 2.55, 0.27, -2.0 + sin(angle) * 2.55)
		var rim := MeshInstance3D.new()
		var rim_mesh := CylinderMesh.new()
		rim_mesh.top_radius = 0.30
		rim_mesh.bottom_radius = 0.34
		rim_mesh.height = 0.08
		rim_mesh.radial_segments = 10
		rim_mesh.material = dark_stone
		rim.mesh = rim_mesh
		rim.position = ring_pos
		parent.add_child(rim)

		var hollow := MeshInstance3D.new()
		var hollow_mesh := CylinderMesh.new()
		hollow_mesh.top_radius = 0.21
		hollow_mesh.bottom_radius = 0.21
		hollow_mesh.height = 0.095
		hollow_mesh.radial_segments = 10
		hollow_mesh.material = basin_void
		hollow.mesh = hollow_mesh
		hollow.position = ring_pos + Vector3(0, 0.005, 0)
		parent.add_child(hollow)

	# The Sixth Inscription stele on the north wall.
	var inscription := Node3D.new()
	inscription.name = "SixthInscription"
	inscription.position = center + Vector3(0, 1.35, -6.45)
	inscription.set_script(INTERACTABLE_SCRIPT)
	inscription.set("display_name", "The Sixth Inscription")
	inscription.set("description", "The worn letters read: “When the final shadow crosses the sun, the world shall remember what it was made to forget.” Beneath the words, six names have been carefully erased. The cuts are old; the dust around them is not.")
	inscription.set("interaction_enabled", false)
	inscription.add_to_group("interactables")

	_add_box(inscription, "SteleFrame", Vector3(3.55, 1.75, 0.28), Vector3.ZERO, bronze)
	_add_box(inscription, "SteleStone", Vector3(3.25, 1.48, 0.32), Vector3.ZERO, dark_stone)
	var inscription_text := Label3D.new()
	inscription_text.text = "WHEN THE FINAL SHADOW\nCROSSES THE SUN"
	inscription_text.position = Vector3(0, 0.10, 0.19)
	inscription_text.font_size = 28
	inscription_text.modulate = Color(0.80, 0.84, 0.78)
	inscription.add_child(inscription_text)	parent.add_child(inscription)

	# Return stairwell threshold.
	var exit_node := Node3D.new()
	exit_node.name = "StairwellReturn"
	exit_node.position = center + Vector3(0, 0.25, 5.4)
	exit_node.set_script(INTERACTABLE_SCRIPT)
	exit_node.set("display_name", "Return to the Forest")
	exit_node.set("description", "You climb back toward the watchtower and the cold forest air.")
	exit_node.set("interaction_enabled", false)
	exit_node.add_to_group("interactables")
	_add_box(exit_node, "ReturnStep1", Vector3(1.8, 0.20, 0.65), Vector3(0, 0.10, 0.3), stone)
	_add_box(exit_node, "ReturnStep2", Vector3(1.8, 0.40, 0.65), Vector3(0, 0.20, 0.9), stone)
	for side in [-1.0, 1.0]:
		_add_box(exit_node, "ReturnPost", Vector3(0.32, 2.4, 0.32), Vector3(side * 1.05, 1.2, 0.85), dark_stone)
	_add_box(exit_node, "ReturnLintel", Vector3(2.45, 0.36, 0.42), Vector3(0, 2.45, 0.85), dark_stone)
	var exit_marker := Label3D.new()
	exit_marker.name = "MarkerLabel"
	exit_marker.text = "↑"
	exit_marker.position = Vector3(0, 1.85, 0.4)
	exit_marker.font_size = 52
	exit_marker.modulate = Color(0.72, 0.86, 0.84)
	exit_node.add_child(exit_marker)
	parent.add_child(exit_node)

	return {
		"monument": monument,
		"inscription": inscription,
		"exit": exit_node
	}


static func build_caravan_wreck(caravan_wreck: Node3D) -> void:
	var timber := ProceduralTextures.get_weathered_timber_material()
	var iron := ProceduralTextures.get_dark_iron_material()
	var cloth := _make_flat_material(Color(0.22, 0.23, 0.24), 0.96, 0.0)
	var parchment := _make_flat_material(Color(0.68, 0.62, 0.48), 0.92, 0.0)
	var lantern_glow := _make_emissive_material(Color(0.95, 0.60, 0.22), Color(0.92, 0.44, 0.12) * 0.95)

	# Tilted broken cart chassis + tongue shafts.
	var chassis := Node3D.new()
	chassis.name = "BrokenCartChassis"
	chassis.rotation = Vector3(0.06, 0.14, -0.11)
	_add_box(chassis, "CartBed", Vector3(2.95, 0.18, 1.72), Vector3(0, 0.72, 0), timber)
	for side_z in [-0.78, 0.78]:
		_add_box(chassis, "SideRail", Vector3(2.85, 0.42, 0.10), Vector3(0, 1.00, side_z), timber)
		_add_box(chassis, "ShaftPole", Vector3(1.35, 0.09, 0.09), Vector3(-2.0, 0.68, side_z * 0.65), timber)
	_add_box(chassis, "RearGate", Vector3(0.10, 0.42, 1.62), Vector3(1.42, 1.00, 0), timber)

	# Canopy hoops + tattered wagon canvas over the back half.
	for arch_x in [-0.95, 0.0, 0.95]:
		_add_box(chassis, "HoopRibLeft", Vector3(0.08, 1.02, 0.08), Vector3(arch_x, 1.62, -0.78), timber)
		_add_box(chassis, "HoopRibRight", Vector3(0.08, 1.02, 0.08), Vector3(arch_x, 1.62, 0.78), timber)
		_add_box(chassis, "HoopTop", Vector3(0.08, 0.08, 1.62), Vector3(arch_x, 2.12, 0), timber)
	var canvas := _add_box(chassis, "TatteredCanopy", Vector3(2.05, 0.08, 1.72), Vector3(0.45, 2.16, 0), cloth)
	canvas.rotation.z = -0.05
	_add_box(chassis, "AxleBeam", Vector3(0.14, 0.14, 2.15), Vector3(0.25, 0.54, 0), iron)
	caravan_wreck.add_child(chassis)

	# Spoked wagon wheels (one mounted, one snapped off on the dirt).
	_build_spoked_wheel(caravan_wreck, Vector3(0.28, 0.52, 1.04), Vector3(0, 0.14, 0), timber, iron)
	_build_spoked_wheel(caravan_wreck, Vector3(-0.35, 0.14, -1.25), Vector3(1.38, 0.45, 0.15), timber, iron)

	# Pinned damp route ledger + spilled warm brass lantern.
	var ledger := _add_box(caravan_wreck, "RouteLedger", Vector3(0.42, 0.04, 0.30), Vector3(-0.75, 0.06, -0.92), parchment)
	ledger.rotation.y = 0.42
	_add_box(caravan_wreck, "SpilledLanternFrame", Vector3(0.20, 0.28, 0.20), Vector3(1.15, 0.18, 0.95), iron)
	var lamp := MeshInstance3D.new()
	var lamp_mesh := SphereMesh.new()
	lamp_mesh.radius = 0.075
	lamp_mesh.height = 0.15
	lamp_mesh.radial_segments = 8
	lamp_mesh.rings = 4
	lamp_mesh.material = lantern_glow
	lamp.mesh = lamp_mesh
	lamp.position = Vector3(1.15, 0.18, 0.95)
	caravan_wreck.add_child(lamp)

	# Preserve physics-pushable cargo crates.
	for offset in [Vector3(-0.9, 1.35, -0.45), Vector3(0.85, 1.35, -0.45), Vector3(-0.2, 1.35, 0.45)]:
		var crate := RigidBody3D.new()
		crate.name = "LooseCargoCrate"
		crate.mass = 1.8
		crate.linear_damp = 2.0
		crate.angular_damp = 3.0
		crate.position = offset
		_add_box(crate, "CrateBox", Vector3(0.8, 0.65, 0.7), Vector3.ZERO, timber)
		var crate_col := CollisionShape3D.new()
		var crate_shape := BoxShape3D.new()
		crate_shape.size = Vector3(0.8, 0.65, 0.7)
		crate_col.shape = crate_shape
		crate.add_child(crate_col)
		caravan_wreck.add_child(crate)


static func build_clue_prop(clue: Node3D, clue_name: String) -> void:
	var timber := ProceduralTextures.get_weathered_timber_material()
	var brass := _make_flat_material(Color(0.58, 0.47, 0.24), 0.38, 0.72)
	var parchment := _make_flat_material(Color(0.72, 0.66, 0.52), 0.90, 0.0)
	var glint := _make_emissive_material(Color(0.82, 0.64, 0.30), Color(0.32, 0.20, 0.06))

	if clue_name.find("Survey") != -1:
		# Broken wooden tripod + brass survey dial + scratched map scroll.
		for leg_i in range(3):
			var angle := (float(leg_i) / 3.0) * TAU
			var leg := _add_box(clue, "TripodLeg_%d" % leg_i, Vector3(0.055, 0.88, 0.055), Vector3(cos(angle) * 0.16, 0.36, sin(angle) * 0.16), timber)
			leg.rotation = Vector3(sin(angle) * 0.28, 0.0, -cos(angle) * 0.28)
		_add_box(clue, "SurveyHead", Vector3(0.24, 0.14, 0.24), Vector3(0, 0.78, 0), brass)
		var dial := MeshInstance3D.new()
		var dial_mesh := CylinderMesh.new()
		dial_mesh.top_radius = 0.11
		dial_mesh.bottom_radius = 0.11
		dial_mesh.height = 0.05
		dial_mesh.radial_segments = 10
		dial_mesh.material = glint
		dial.mesh = dial_mesh
		dial.position = Vector3(0, 0.87, 0)
		clue.add_child(dial)
		var map_scroll := _add_box(clue, "ScratchedMap", Vector3(0.32, 0.025, 0.24), Vector3(0.26, 0.04, 0.18), parchment)
		map_scroll.rotation.y = 0.55
	elif clue_name.find("Footprints") != -1:
		# Six paired dark mud boot impressions leading toward the trees.
		var print_mat := _make_flat_material(Color(0.032, 0.038, 0.044), 0.98, 0.0)
		var rim_mat := _make_emissive_material(Color(0.26, 0.38, 0.55), Color(0.06, 0.12, 0.20))
		for step_idx in range(6):
			var side := -0.14 if (step_idx % 2 == 0) else 0.14
			var step_z := -float(step_idx) * 0.44 + 0.9
			var footprint := _add_box(clue, "BootPrint_%d" % step_idx, Vector3(0.14, 0.02, 0.28), Vector3(side, 0.025, step_z), print_mat)
			footprint.rotation.y = -0.12
		_add_box(clue, "FrostGlintTrace", Vector3(0.16, 0.015, 0.16), Vector3(0.0, 0.035, 0.0), rim_mat)
	else:
		_add_box(clue, "RelicStake", Vector3(0.10, 0.65, 0.10), Vector3(0, 0.32, 0), timber)
		_add_box(clue, "RelicCap", Vector3(0.18, 0.14, 0.18), Vector3(0, 0.68, 0), glint)


static func _build_spoked_wheel(
	parent: Node3D,
	pos: Vector3,
	rot: Vector3,
	timber: Material,
	iron: Material
) -> void:
	var wheel := Node3D.new()
	wheel.name = "WagonWheel"
	wheel.position = pos
	wheel.rotation = rot
	var rim := MeshInstance3D.new()
	var rim_mesh := CylinderMesh.new()
	rim_mesh.top_radius = 0.50
	rim_mesh.bottom_radius = 0.50
	rim_mesh.height = 0.13
	rim_mesh.radial_segments = 14
	rim_mesh.material = iron
	rim.mesh = rim_mesh
	rim.rotation.z = PI * 0.5
	wheel.add_child(rim)

	var inner_wood := MeshInstance3D.new()
	var inner_mesh := CylinderMesh.new()
	inner_mesh.top_radius = 0.44
	inner_mesh.bottom_radius = 0.44
	inner_mesh.height = 0.15
	inner_mesh.radial_segments = 12
	inner_mesh.material = timber
	inner_wood.mesh = inner_mesh
	inner_wood.rotation.z = PI * 0.5
	wheel.add_child(inner_wood)

	_add_box(wheel, "WheelHub", Vector3(0.24, 0.18, 0.18), Vector3.ZERO, iron)
	for s in range(3):
		var spoke := _add_box(wheel, "Spoke_%d" % s, Vector3(0.08, 0.88, 0.07), Vector3.ZERO, timber)
		spoke.rotation.x = float(s) * (PI / 3.0)
	parent.add_child(wheel)


static func _make_flat_material(color: Color, roughness_val: float, metallic_val: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness_val
	mat.metallic = metallic_val
	return mat


static func _make_emissive_material(color: Color, emission_color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = emission_color
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return mat


static func _add_box(
	parent: Node3D,
	part_name: String,
	dimensions: Vector3,
	at: Vector3,
	material: Material
) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = part_name
	var box := BoxMesh.new()
	box.size = dimensions
	box.material = material
	mesh_instance.mesh = box
	mesh_instance.position = at
	parent.add_child(mesh_instance)
	return mesh_instance