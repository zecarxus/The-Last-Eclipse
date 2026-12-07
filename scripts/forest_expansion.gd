extends RefCounted
## Low-cost outer woodland extension for the forest slice.
## The original story-anchor area stays intact; this adds a larger, more varied
## perimeter forest with batched visuals and simple trunk collision.

static func build(host: Node3D) -> void:
	var root := Node3D.new()
	root.name = "OuterWoodlandExpansion"
	host.add_child(root)

	var bark := _material(Color(0.105, 0.078, 0.065), true)
	var broadleaf := _material(Color(0.035, 0.075, 0.12), true)
	var pine := _material(Color(0.025, 0.065, 0.095), true)
	var undergrowth_material := _material(Color(0.055, 0.105, 0.085), true)
	var fern_material := _material(Color(0.075, 0.145, 0.115), true)
	var rock_material := _material(Color(0.12, 0.15, 0.19), true)

	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.16
	trunk_mesh.bottom_radius = 0.27
	trunk_mesh.height = 1.0
	trunk_mesh.radial_segments = 7
	trunk_mesh.material = bark

	var broad_mesh := SphereMesh.new()
	broad_mesh.radius = 1.0
	broad_mesh.height = 1.65
	broad_mesh.radial_segments = 7
	broad_mesh.rings = 4
	broad_mesh.material = broadleaf

	var pine_mesh := CylinderMesh.new()
	pine_mesh.top_radius = 0.02
	pine_mesh.bottom_radius = 1.0
	pine_mesh.height = 2.2
	pine_mesh.radial_segments = 7
	pine_mesh.material = pine

	var rng := RandomNumberGenerator.new()
	rng.seed = 771204

	var trunk_batch := _new_batch(trunk_mesh)
	var broad_batch := _new_batch(broad_mesh)
	var pine_batch := _new_batch(pine_mesh)
	var tree_collisions: Array[StaticBody3D] = []
	var broad_transforms: Array[Transform3D] = []
	var pine_transforms: Array[Transform3D] = []
	var trunk_transforms: Array[Transform3D] = []
	var broad_colours: Array[Color] = []
	var pine_colours: Array[Color] = []

	var tree_count := 164
	for index in range(tree_count):
		var angle := rng.randf_range(0.0, TAU)
		var radius := sqrt(rng.randf_range(39.0 * 39.0, 65.0 * 65.0))
		var x := cos(angle) * radius
		var z := sin(angle) * radius
		var ground_y := float(host.call("_terrain_height", x, z))
		var height := rng.randf_range(5.0, 8.8)
		var width := rng.randf_range(0.72, 1.32)
		var base := Vector3(x, ground_y, z)
		var trunk_basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(width, height, width))
		trunk_transforms.append(Transform3D(trunk_basis, base + Vector3.UP * height * 0.5))

		var is_pine := index % 3 == 0
		var crown_height := height + rng.randf_range(0.15, 0.75)
		var crown_width := rng.randf_range(1.45, 2.35)
		var crown_scale := Vector3(crown_width, crown_width * rng.randf_range(0.8, 1.25), crown_width)
		var crown_basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(crown_scale)
		var crown_transform := Transform3D(crown_basis, base + Vector3.UP * crown_height)
		var shade := rng.randf_range(0.82, 1.12)
		if is_pine:
			pine_transforms.append(crown_transform)
			pine_colours.append(Color(shade * 0.92, shade, shade * 1.08, 1.0))
		else:
			broad_transforms.append(crown_transform)
			broad_colours.append(Color(shade, shade * 1.04, shade * 1.12, 1.0))

		var body := StaticBody3D.new()
		body.name = "OuterTreeTrunkCollision_%03d" % index
		body.position = base
		var shape_node := CollisionShape3D.new()
		var shape := CylinderShape3D.new()
		shape.radius = 0.32 * width
		shape.height = height
		shape_node.shape = shape
		shape_node.position.y = height * 0.5
		body.add_child(shape_node)
		root.add_child(body)

	_set_batch(trunk_batch, trunk_transforms)
	_set_batch(broad_batch, broad_transforms, broad_colours)
	_set_batch(pine_batch, pine_transforms, pine_colours)
	root.add_child(trunk_batch)
	root.add_child(broad_batch)
	root.add_child(pine_batch)
	for body in tree_collisions:
		root.add_child(body)

	_add_ground_cover(root, host, rng, undergrowth_material, fern_material, rock_material)

	_add_waystone(root, Vector3(42.0, float(host.call("_terrain_height", 42.0, -48.0)), -48.0), rock_material)
	_add_waystone(root, Vector3(-47.0, float(host.call("_terrain_height", -47.0, 45.0)), 45.0), rock_material)
	print("Outer woodland expansion built: %d batched trees plus ground cover and waystones." % tree_count)


static func _material(colour: Color, vertex_tint: bool) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = colour
	material.roughness = 1.0
	material.vertex_color_use_as_albedo = vertex_tint
	return material


static func _new_batch(mesh: Mesh) -> MultiMeshInstance3D:
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = mesh
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = multimesh
	return instance


static func _set_batch(instance: MultiMeshInstance3D, transforms: Array[Transform3D], colours: Array[Color] = []) -> void:
	var multimesh := instance.multimesh
	multimesh.instance_count = transforms.size()
	for index in range(transforms.size()):
		multimesh.set_instance_transform(index, transforms[index])
		if index < colours.size():
			multimesh.set_instance_color(index, colours[index])


static func _add_ground_cover(root: Node3D, host: Node3D, rng: RandomNumberGenerator, moss_material: Material, fern_material: Material, rock_material: Material) -> void:
	var moss_mesh := SphereMesh.new()
	moss_mesh.radius = 0.5
	moss_mesh.height = 0.35
	moss_mesh.radial_segments = 6
	moss_mesh.rings = 3
	moss_mesh.material = moss_material
	var fern_mesh := PrismMesh.new()
	fern_mesh.size = Vector3(0.85, 0.9, 0.72)
	fern_mesh.material = fern_material
	var rock_mesh := SphereMesh.new()
	rock_mesh.radius = 0.5
	rock_mesh.height = 0.72
	rock_mesh.radial_segments = 6
	rock_mesh.rings = 3
	rock_mesh.material = rock_material

	var moss_batch := _new_batch(moss_mesh)
	var fern_batch := _new_batch(fern_mesh)
	var rock_batch := _new_batch(rock_mesh)
	var moss_transforms: Array[Transform3D] = []
	var fern_transforms: Array[Transform3D] = []
	var rock_transforms: Array[Transform3D] = []
	var moss_colours: Array[Color] = []
	var fern_colours: Array[Color] = []
	var rock_colours: Array[Color] = []

	for index in range(260):
		var angle := rng.randf_range(0.0, TAU)
		var radius := sqrt(rng.randf_range(16.0 * 16.0, 64.0 * 64.0))
		var x := cos(angle) * radius
		var z := sin(angle) * radius
		if bool(host.call("_is_near_forest_route", Vector2(x, z), 2.2)):
			continue
		var y := float(host.call("_terrain_height", x, z))
		var scale := Vector3(rng.randf_range(0.45, 1.5), rng.randf_range(0.16, 0.42), rng.randf_range(0.45, 1.5))
		var basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(scale)
		moss_transforms.append(Transform3D(basis, Vector3(x, y + 0.08, z)))
		var tone := rng.randf_range(0.78, 1.18)
		moss_colours.append(Color(tone, tone * 1.08, tone, 1.0))

	for index in range(190):
		var angle := rng.randf_range(0.0, TAU)
		var radius := sqrt(rng.randf_range(18.0 * 18.0, 63.0 * 63.0))
		var x := cos(angle) * radius
		var z := sin(angle) * radius
		if bool(host.call("_is_near_forest_route", Vector2(x, z), 2.6)):
			continue
		var y := float(host.call("_terrain_height", x, z))
		var scale := Vector3(rng.randf_range(0.45, 1.0), rng.randf_range(0.5, 1.15), rng.randf_range(0.45, 1.0))
		var basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(scale)
		fern_transforms.append(Transform3D(basis, Vector3(x, y + 0.22, z)))
		var tone := rng.randf_range(0.8, 1.12)
		fern_colours.append(Color(tone, tone * 1.08, tone * 0.94, 1.0))

	for index in range(92):
		var angle := rng.randf_range(0.0, TAU)
		var radius := sqrt(rng.randf_range(13.0 * 13.0, 63.0 * 63.0))
		var x := cos(angle) * radius
		var z := sin(angle) * radius
		if bool(host.call("_is_near_forest_route", Vector2(x, z), 2.0)):
			continue
		var y := float(host.call("_terrain_height", x, z))
		var scale := Vector3(rng.randf_range(0.35, 1.25), rng.randf_range(0.28, 0.8), rng.randf_range(0.35, 1.15))
		var basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(scale)
		rock_transforms.append(Transform3D(basis, Vector3(x, y + scale.y * 0.35, z)))
		var tone := rng.randf_range(0.76, 1.16)
		rock_colours.append(Color(tone, tone * 1.02, tone * 1.08, 1.0))

	_set_batch(moss_batch, moss_transforms, moss_colours)
	_set_batch(fern_batch, fern_transforms, fern_colours)
	_set_batch(rock_batch, rock_transforms, rock_colours)
	root.add_child(moss_batch)
	root.add_child(fern_batch)
	root.add_child(rock_batch)


static func _add_waystone(root: Node3D, origin: Vector3, material: Material) -> void:
	var stone := StaticBody3D.new()
	stone.name = "OldWoodlandWaystone"
	stone.position = origin
	var block := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.85, 2.4, 0.38)
	mesh.material = material
	block.mesh = mesh
	block.position.y = 1.2
	block.rotation.z = -0.08
	stone.add_child(block)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = mesh.size
	collision.shape = shape
	collision.position.y = 1.2
	stone.add_child(collision)
	var cap := MeshInstance3D.new()
	var cap_mesh := PrismMesh.new()
	cap_mesh.size = Vector3(1.15, 0.42, 0.55)
	cap_mesh.material = material
	cap.mesh = cap_mesh
	cap.position.y = 2.5
	stone.add_child(cap)
	root.add_child(stone)
