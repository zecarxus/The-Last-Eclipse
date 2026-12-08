extends RefCounted

const ProceduralTextures := preload("res://scripts/procedural_textures.gd")

static var _pine_foliage_materials: Array[StandardMaterial3D] = []
static var _fern_material: StandardMaterial3D
static var _boulder_material: StandardMaterial3D
static var _bronze_material: StandardMaterial3D
static var _amber_lantern_material: StandardMaterial3D
static var _rune_glow_material: StandardMaterial3D


static func build_gothic_pine_tree(
	parent: Node3D,
	at: Vector3,
	tree_height: float,
	rng: RandomNumberGenerator
) -> void:
	var trunk_body := StaticBody3D.new()
	trunk_body.name = "PineCollision"
	trunk_body.position = at
	var trunk_collision := CollisionShape3D.new()
	var trunk_shape := CylinderShape3D.new()
	trunk_shape.radius = 0.34
	trunk_shape.height = tree_height
	trunk_collision.shape = trunk_shape
	trunk_collision.position.y = tree_height * 0.5
	trunk_body.add_child(trunk_collision)
	parent.add_child(trunk_body)

	var tree_visual := Node3D.new()
	tree_visual.name = "WindSwayTree"
	tree_visual.position = at
	tree_visual.set_meta("wind_phase", rng.randf_range(0.0, TAU))
	tree_visual.set_meta("wind_strength", rng.randf_range(0.008, 0.017))
	tree_visual.add_to_group("wind_sway")

	var bark_mat := ProceduralTextures.get_pine_bark_material()
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.11
	trunk_mesh.bottom_radius = 0.34
	trunk_mesh.height = tree_height * 1.15
	trunk_mesh.radial_segments = 7
	trunk_mesh.rings = 1
	trunk_mesh.material = bark_mat
	trunk.mesh = trunk_mesh
	trunk.position.y = trunk_mesh.height * 0.5
	trunk.rotation = Vector3(rng.randf_range(-0.04, 0.04), rng.randf_range(0.0, TAU), rng.randf_range(-0.04, 0.04))
	tree_visual.add_child(trunk)

	# Flared root spurs ground each trunk into the soil instead of looking stuck on.
	for root_idx in range(3):
		var angle := (float(root_idx) / 3.0) * TAU + rng.randf_range(-0.35, 0.35)
		var root := MeshInstance3D.new()
		var root_mesh := BoxMesh.new()
		root_mesh.size = Vector3(0.22, 0.38, 0.62)
		root_mesh.material = bark_mat
		root.mesh = root_mesh
		root.position = Vector3(sin(angle) * 0.28, 0.10, cos(angle) * 0.28)
		root.rotation = Vector3(0.32, angle, 0.0)
		tree_visual.add_child(root)

	# Four staggered conical pine tiers break away from lollipop spheres.
	var foliage_mats := _get_pine_foliage_materials()
	var base_mat := foliage_mats[rng.randi_range(0, foliage_mats.size() - 1)]
	var tier_count := 4
	for tier in range(tier_count):
		var t := float(tier) / float(tier_count - 1)
		var bough := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		var bottom_r := lerpf(1.75, 0.58, t) * rng.randf_range(0.90, 1.12)
		cone.top_radius = 0.04 if tier == tier_count - 1 else bottom_r * 0.22
		cone.bottom_radius = bottom_r
		cone.height = lerpf(1.65, 1.25, t) * (tree_height / 3.8)
		cone.radial_segments = 7
		cone.rings = 1
		cone.material = base_mat
		bough.mesh = cone
		bough.position = Vector3(
			rng.randf_range(-0.08, 0.08),
			tree_height * lerpf(0.44, 1.16, t),
			rng.randf_range(-0.08, 0.08)
		)
		bough.rotation = Vector3(
			rng.randf_range(-0.06, 0.06),
			rng.randf_range(0.0, TAU),
			rng.randf_range(-0.06, 0.06)
		)
		tree_visual.add_child(bough)

	parent.add_child(tree_visual)


static func build_watchtower_structure(tower_body: StaticBody3D, display_name: String) -> void:
	var stone_mat := ProceduralTextures.get_gothic_stone_material(Color(0.86, 0.90, 0.98))
	var trim_stone := ProceduralTextures.get_gothic_stone_material(Color(0.65, 0.70, 0.80))
	var timber_mat := ProceduralTextures.get_weathered_timber_material()
	var iron_mat := ProceduralTextures.get_dark_iron_material()
	var lantern_mat := _get_amber_lantern_material()

	# Stepped stone plinth + main battered tower shaft.
	_add_box(tower_body, "TowerPlinth", Vector3(3.9, 0.55, 3.9), Vector3(0, 0.275, 0), trim_stone)
	_add_box(tower_body, "TowerShaft", Vector3(3.0, 5.2, 3.0), Vector3(0, 2.85, 0), stone_mat)

	# Four gothic corner buttresses for an unmistakable ruin silhouette.
	for sx in [-1.45, 1.45]:
		for sz in [-1.45, 1.45]:
			_add_box(tower_body, "CornerButtress", Vector3(0.58, 4.6, 0.58), Vector3(sx, 2.55, sz), trim_stone)

	# Sealed arched timber door + iron hinges.
	_add_box(tower_body, "DoorRecess", Vector3(1.18, 2.15, 0.18), Vector3(0, 1.55, 1.50), iron_mat)
	_add_box(tower_body, "SealedOakDoor", Vector3(0.96, 1.98, 0.12), Vector3(0, 1.52, 1.55), timber_mat)
	_add_box(tower_body, "DoorBraceTop", Vector3(0.92, 0.11, 0.15), Vector3(0, 2.02, 1.57), iron_mat)
	_add_box(tower_body, "DoorBraceBot", Vector3(0.92, 0.11, 0.15), Vector3(0, 1.05, 1.57), iron_mat)

	# Arrow-slit recesses on the upper tower faces.
	for side_rot in [0.0, PI * 0.5, PI, -PI * 0.5]:
		var slit_pivot := Node3D.new()
		slit_pivot.rotation.y = side_rot
		_add_box(slit_pivot, "ArrowSlit", Vector3(0.22, 0.88, 0.14), Vector3(0, 3.95, 1.50), iron_mat)
		tower_body.add_child(slit_pivot)

	# Timber overhang parapet & pitched 4-sided gothic roof.
	_add_box(tower_body, "TimberOverhang", Vector3(3.75, 0.34, 3.75), Vector3(0, 5.58, 0), timber_mat)
	for px in [-1.55, 1.55]:
		for pz in [-1.55, 1.55]:
			_add_box(tower_body, "RoofPost", Vector3(0.20, 1.05, 0.20), Vector3(px, 6.22, pz), timber_mat)

	var roof := MeshInstance3D.new()
	roof.name = "TowerPitchedRoof"
	var roof_mesh := CylinderMesh.new()
	roof_mesh.top_radius = 0.08
	roof_mesh.bottom_radius = 2.85
	roof_mesh.height = 1.95
	roof_mesh.radial_segments = 4
	roof_mesh.material = timber_mat
	roof.mesh = roof_mesh
	roof.position = Vector3(0, 7.65, 0)
	roof.rotation.y = PI * 0.25
	tower_body.add_child(roof)

	# Weathered map case fixed beside the sealed door (matches clue text).
	_add_box(tower_body, "MapCasePost", Vector3(0.14, 1.25, 0.14), Vector3(1.18, 0.92, 1.68), timber_mat)
	var map_case := _add_box(tower_body, "MapCaseBoard", Vector3(0.68, 0.52, 0.12), Vector3(1.18, 1.55, 1.70), timber_mat)
	map_case.rotation.x = -0.22
	_add_box(tower_body, "MapCaseTrim", Vector3(0.56, 0.40, 0.04), Vector3(1.18, 1.55, 1.76), _get_bronze_material())

	# Warm amber sconce lantern beside the entrance.
	_add_box(tower_body, "LanternBracket", Vector3(0.08, 0.08, 0.42), Vector3(-0.88, 2.38, 1.72), iron_mat)
	_add_box(tower_body, "LanternCage", Vector3(0.24, 0.32, 0.24), Vector3(-0.88, 2.18, 1.88), iron_mat)
	var flame := MeshInstance3D.new()
	flame.name = "LanternFlame"
	var flame_mesh := SphereMesh.new()
	flame_mesh.radius = 0.085
	flame_mesh.height = 0.18
	flame_mesh.radial_segments = 8
	flame_mesh.rings = 4
	flame_mesh.material = lantern_mat
	flame.mesh = flame_mesh
	flame.position = Vector3(-0.88, 2.18, 1.88)
	tower_body.add_child(flame)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(3.4, 5.6, 3.4)
	collision.shape = shape
	collision.position.y = 2.8
	tower_body.add_child(collision)

	var marker_label := Label3D.new()
	marker_label.name = "MarkerLabel"
	marker_label.text = "?"
	marker_label.position = Vector3(0, 9.15, 0)
	marker_label.font_size = 40
	marker_label.modulate = Color(0.92, 0.78, 0.48)
	tower_body.add_child(marker_label)

	var sign_label := Label3D.new()
	sign_label.text = display_name
	sign_label.position = Vector3(0, 8.65, 0)
	sign_label.font_size = 28
	sign_label.modulate = Color(0.84, 0.86, 0.90)
	tower_body.add_child(sign_label)


static func build_forest_ruins(parent: Node3D, height_fn: Callable) -> void:
	var stone_mat := ProceduralTextures.get_gothic_stone_material(Color(0.82, 0.88, 0.98))
	var timber_mat := ProceduralTextures.get_weathered_timber_material()
	var iron_mat := ProceduralTextures.get_dark_iron_material()
	var lantern_mat := _get_amber_lantern_material()
	var rune_mat := _get_rune_glow_material()

	# 1. Ruined Gothic Archway framing the northern forest road.
	var arch_pos := Vector3(-1.4, float(height_fn.call(-1.4, -8.5)), -8.5)
	var arch := StaticBody3D.new()
	arch.name = "NorthernRuinedArch"
	arch.position = arch_pos
	arch.rotation.y = 0.24
	for side in [-1.0, 1.0]:
		_add_box(arch, "ArchPillar", Vector3(0.78, 3.4, 0.78), Vector3(side * 2.15, 1.7, 0.0), stone_mat)
		_add_box(arch, "ArchBase", Vector3(1.05, 0.45, 1.05), Vector3(side * 2.15, 0.22, 0.0), stone_mat)
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(0.85, 3.4, 0.85)
		col.shape = box
		col.position = Vector3(side * 2.15, 1.7, 0.0)
		arch.add_child(col)
	var lintel := _add_box(arch, "BrokenLintel", Vector3(4.95, 0.56, 0.72), Vector3(-0.22, 3.55, 0.0), stone_mat)
	lintel.rotation.z = -0.045
	_add_box(arch, "Keystone", Vector3(0.68, 0.76, 0.82), Vector3(0.0, 3.62, 0.0), stone_mat)
	parent.add_child(arch)

	# 2. Waylight Stone Shrines along key forest splits (warm comfort anchors).
	var shrine_coords: Array[Vector2] = [Vector2(2.2, -3.5), Vector2(-6.2, -23.5)]
	for i in range(shrine_coords.size()):
		var pt := shrine_coords[i]
		var shrine := StaticBody3D.new()
		shrine.name = "WaylightShrine_%02d" % (i + 1)
		shrine.position = Vector3(pt.x, float(height_fn.call(pt.x, pt.y)), pt.y)
		shrine.rotation.y = -0.45 if i == 0 else 0.75
		_add_box(shrine, "ShrineBase", Vector3(0.86, 0.36, 0.86), Vector3(0, 0.18, 0), stone_mat)
		_add_box(shrine, "ShrinePillar", Vector3(0.42, 2.05, 0.42), Vector3(0, 1.25, 0), stone_mat)
		_add_box(shrine, "ShrineCap", Vector3(0.64, 0.24, 0.64), Vector3(0, 2.34, 0), stone_mat)
		_add_box(shrine, "LanternArm", Vector3(0.10, 0.10, 0.58), Vector3(0, 2.12, 0.34), timber_mat)
		_add_box(shrine, "LanternHousing", Vector3(0.22, 0.28, 0.22), Vector3(0, 1.88, 0.54), iron_mat)
		var orb := MeshInstance3D.new()
		var orb_mesh := SphereMesh.new()
		orb_mesh.radius = 0.08
		orb_mesh.height = 0.16
		orb_mesh.radial_segments = 8
		orb_mesh.rings = 4
		orb_mesh.material = lantern_mat
		orb.mesh = orb_mesh
		orb.position = Vector3(0, 1.88, 0.54)
		shrine.add_child(orb)
		var scol := CollisionShape3D.new()
		var sshape := BoxShape3D.new()
		sshape.size = Vector3(0.85, 2.4, 0.85)
		scol.shape = sshape
		scol.position.y = 1.2
		shrine.add_child(scol)
		parent.add_child(shrine)

	# 3. Uncanny Standing Monoliths with subtle pale-green etched glyphs.
	var monolith_coords: Array[Vector2] = [Vector2(-10.5, -10.5), Vector2(10.5, -14.5), Vector2(-13.5, -26.5)]
	for i in range(monolith_coords.size()):
		var pt := monolith_coords[i]
		var mono := StaticBody3D.new()
		mono.name = "AncientMonolith_%02d" % (i + 1)
		mono.position = Vector3(pt.x, float(height_fn.call(pt.x, pt.y)), pt.y)
		mono.rotation = Vector3(0.03 * float(i - 1), float(i) * 1.1, -0.025)
		_add_box(mono, "MonolithSlab", Vector3(0.75, 2.85, 0.44), Vector3(0, 1.38, 0), stone_mat)
		_add_box(mono, "MonolithRuneBand", Vector3(0.46, 0.10, 0.47), Vector3(0, 1.65, 0), rune_mat)
		_add_box(mono, "MonolithRuneCore", Vector3(0.12, 0.52, 0.47), Vector3(0, 1.42, 0), rune_mat)
		var mcol := CollisionShape3D.new()
		var mshape := BoxShape3D.new()
		mshape.size = Vector3(0.8, 2.8, 0.5)
		mcol.shape = mshape
		mcol.position.y = 1.4
		mono.add_child(mcol)
		parent.add_child(mono)


static func build_undergrowth_multimesh(
	parent: Node3D,
	height_fn: Callable,
	route_check_fn: Callable
) -> void:
	# Scatter 160 low-poly forest ferns + 48 mossy boulders in two total draw calls.
	var rng := RandomNumberGenerator.new()
	rng.seed = 77421

	var fern_mesh := BoxMesh.new()
	fern_mesh.size = Vector3(0.55, 0.36, 0.16)
	fern_mesh.material = _get_fern_material()

	var fern_mm := MultiMesh.new()
	fern_mm.transform_format = MultiMesh.TRANSFORM_3D
	fern_mm.use_colors = true
	fern_mm.mesh = fern_mesh
	fern_mm.instance_count = 180

	var placed_ferns := 0
	var attempts := 0
	while placed_ferns < 180 and attempts < 600:
		attempts += 1
		var x := rng.randf_range(-36.0, 36.0)
		var z := rng.randf_range(-38.0, 12.0)
		var p := Vector2(x, z)
		if p.length() < 4.5 or bool(route_check_fn.call(p, 1.8)):
			continue
		var y := float(height_fn.call(x, z))
		var yaw := rng.randf_range(0.0, TAU)
		var tilt := rng.randf_range(0.28, 0.55)
		var s := rng.randf_range(0.75, 1.45)
		# Two crossed blades per cluster slot using alternating tilts.
		var basis := Basis.from_euler(Vector3(tilt, yaw, rng.randf_range(-0.18, 0.18))).scaled(Vector3(s, s, s))
		fern_mm.set_instance_transform(placed_ferns, Transform3D(basis, Vector3(x, y + 0.14 * s, z)))
		var shade := rng.randf_range(0.75, 1.15)
		fern_mm.set_instance_color(placed_ferns, Color(shade * 0.9, shade * 1.05, shade, 1.0))
		placed_ferns += 1

	fern_mm.instance_count = placed_ferns
	var fern_node := MultiMeshInstance3D.new()
	fern_node.name = "ForestUndergrowthFerns"
	fern_node.multimesh = fern_mm
	parent.add_child(fern_node)

	var boulder_mesh := SphereMesh.new()
	boulder_mesh.radius = 0.5
	boulder_mesh.height = 0.85
	boulder_mesh.radial_segments = 6
	boulder_mesh.rings = 3
	boulder_mesh.material = _get_boulder_material()

	var boulder_mm := MultiMesh.new()
	boulder_mm.transform_format = MultiMesh.TRANSFORM_3D
	boulder_mm.use_colors = true
	boulder_mm.mesh = boulder_mesh
	boulder_mm.instance_count = 48

	var placed_boulders := 0
	attempts = 0
	while placed_boulders < 48 and attempts < 300:
		attempts += 1
		var x := rng.randf_range(-35.0, 35.0)
		var z := rng.randf_range(-37.0, 10.0)
		var p := Vector2(x, z)
		if p.length() < 6.5 or bool(route_check_fn.call(p, 2.5)):
			continue
		var y := float(height_fn.call(x, z))
		var scale := Vector3(rng.randf_range(0.55, 1.25), rng.randf_range(0.32, 0.72), rng.randf_range(0.50, 1.15))
		var basis := Basis.from_euler(Vector3(rng.randf_range(-0.15, 0.15), rng.randf_range(0.0, TAU), rng.randf_range(-0.15, 0.15))).scaled(scale)
		boulder_mm.set_instance_transform(placed_boulders, Transform3D(basis, Vector3(x, y + scale.y * 0.22, z)))
		var shade := rng.randf_range(0.82, 1.12)
		boulder_mm.set_instance_color(placed_boulders, Color(shade, shade, shade * 1.05, 1.0))
		placed_boulders += 1

	boulder_mm.instance_count = placed_boulders
	var boulder_node := MultiMeshInstance3D.new()
	boulder_node.name = "MossyForestBoulders"
	boulder_node.multimesh = boulder_mm
	parent.add_child(boulder_node)


static func _get_pine_foliage_materials() -> Array[StandardMaterial3D]:
	if _pine_foliage_materials.is_empty():
		for tone in [
			Color(0.042, 0.078, 0.125),
			Color(0.036, 0.088, 0.118),
			Color(0.052, 0.075, 0.142),
		]:
			var mat := StandardMaterial3D.new()
			mat.albedo_color = tone
			mat.roughness = 0.96
			_pine_foliage_materials.append(mat)
	return _pine_foliage_materials


static func _get_fern_material() -> StandardMaterial3D:
	if _fern_material == null:
		_fern_material = StandardMaterial3D.new()
		_fern_material.albedo_color = Color(0.065, 0.128, 0.115)
		_fern_material.roughness = 0.95
		_fern_material.vertex_color_use_as_albedo = true
		_fern_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	return _fern_material


static func _get_boulder_material() -> StandardMaterial3D:
	if _boulder_material == null:
		_boulder_material = ProceduralTextures.get_gothic_stone_material(Color(0.74, 0.80, 0.88))
		_boulder_material.vertex_color_use_as_albedo = true
	return _boulder_material


static func _get_bronze_material() -> StandardMaterial3D:
	if _bronze_material == null:
		_bronze_material = StandardMaterial3D.new()
		_bronze_material.albedo_color = Color(0.42, 0.34, 0.21)
		_bronze_material.metallic = 0.65
		_bronze_material.roughness = 0.45
	return _bronze_material


static func _get_amber_lantern_material() -> StandardMaterial3D:
	if _amber_lantern_material == null:
		_amber_lantern_material = StandardMaterial3D.new()
		_amber_lantern_material.albedo_color = Color(0.95, 0.62, 0.24)
		_amber_lantern_material.emission_enabled = true
		_amber_lantern_material.emission = Color(0.98, 0.48, 0.14) * 1.15
		_amber_lantern_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return _amber_lantern_material


static func _get_rune_glow_material() -> StandardMaterial3D:
	if _rune_glow_material == null:
		_rune_glow_material = StandardMaterial3D.new()
		_rune_glow_material.albedo_color = Color(0.32, 0.58, 0.56)
		_rune_glow_material.emission_enabled = true
		_rune_glow_material.emission = Color(0.22, 0.52, 0.48) * 0.72
		_rune_glow_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return _rune_glow_material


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