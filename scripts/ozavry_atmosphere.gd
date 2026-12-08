extends RefCounted

const ProceduralTextures := preload("res://scripts/procedural_textures.gd")


static func apply_eclipse_atmosphere(
	parent: Node3D,
	world_env: WorldEnvironment,
	moon_light: DirectionalLight3D,
	height_fn: Callable
) -> void:
	# Deep cold indigo-cobalt shadows paired with bruised violet-magenta horizon glow.
	var env := world_env.environment
	env.background_mode = Environment.BG_SKY
	env.fog_enabled = true
	env.fog_light_color = Color(0.11, 0.12, 0.28)
	env.fog_density = 0.0155
	env.fog_sun_scatter = 0.16
	env.fog_aerial_perspective = 0.42

	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.012, 0.014, 0.055)
	sky_mat.sky_horizon_color = Color(0.14, 0.11, 0.29)
	sky_mat.ground_bottom_color = Color(0.008, 0.010, 0.028)
	sky_mat.ground_horizon_color = Color(0.055, 0.050, 0.135)
	sky.sky_material = sky_mat
	env.sky = sky

	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.22, 0.25, 0.48)
	env.ambient_light_energy = 0.68
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC

	if moon_light:
		moon_light.rotation_degrees = Vector3(-42.0, -28.0, 0.0)
		moon_light.light_color = Color(0.56, 0.60, 0.96)
		moon_light.light_energy = 0.48

	_build_sky_eclipse(parent)
	_build_distant_cathedral_silhouettes(parent, height_fn)
	_build_drifting_mist_layers(parent, height_fn)


static func build_cathedral_elder_tree(
	parent: Node3D,
	at: Vector3,
	tree_height: float,
	rng: RandomNumberGenerator
) -> void:
	# Colossal 18-30m elder trees framing the sky so FPP feels tiny beneath them.
	var trunk_body := StaticBody3D.new()
	trunk_body.name = "ElderTreeCollision"
	trunk_body.position = at
	var col := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 0.95
	shape.height = tree_height
	col.shape = shape
	col.position.y = tree_height * 0.5
	trunk_body.add_child(col)
	parent.add_child(trunk_body)

	var tree_visual := Node3D.new()
	tree_visual.name = "WindSwayTree"
	tree_visual.position = at
	tree_visual.set_meta("wind_phase", rng.randf_range(0.0, TAU))
	tree_visual.set_meta("wind_strength", rng.randf_range(0.003, 0.007))
	tree_visual.add_to_group("wind_sway")

	var bark_mat := ProceduralTextures.get_pine_bark_material()
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.34
	trunk_mesh.bottom_radius = 1.05
	trunk_mesh.height = tree_height
	trunk_mesh.radial_segments = 8
	trunk_mesh.rings = 1
	trunk_mesh.material = bark_mat
	trunk.mesh = trunk_mesh
	trunk.position.y = tree_height * 0.5
	trunk.rotation = Vector3(rng.randf_range(-0.03, 0.03), rng.randf_range(0.0, TAU), rng.randf_range(-0.03, 0.03))
	tree_visual.add_child(trunk)

	# Four massive buttress roots anchoring the trunk into the moss.
	for r in range(4):
		var angle := (float(r) / 4.0) * TAU + rng.randf_range(-0.25, 0.25)
		var buttress := MeshInstance3D.new()
		var bmesh := BoxMesh.new()
		bmesh.size = Vector3(0.45, 1.45, 1.55)
		bmesh.material = bark_mat
		buttress.mesh = bmesh
		buttress.position = Vector3(sin(angle) * 0.85, 0.45, cos(angle) * 0.85)
		buttress.rotation = Vector3(0.42, angle, 0.0)
		tree_visual.add_child(buttress)

	# High misty indigo-violet canopy tiers far overhead.
	var canopy_mat := StandardMaterial3D.new()
	canopy_mat.albedo_color = Color(0.032, 0.048, 0.115)
	canopy_mat.roughness = 0.96

	for tier in range(3):
		var frac := lerpf(0.62, 0.98, float(tier) / 2.0)
		var bough := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		var bottom_r := lerpf(4.8, 2.2, float(tier) / 2.0)
		cone.top_radius = 0.15 if tier == 2 else bottom_r * 0.32
		cone.bottom_radius = bottom_r
		cone.height = lerpf(5.2, 3.6, float(tier) / 2.0)
		cone.radial_segments = 8
		cone.rings = 1
		cone.material = canopy_mat
		bough.mesh = cone
		bough.position = Vector3(rng.randf_range(-0.35, 0.35), tree_height * frac, rng.randf_range(-0.35, 0.35))
		bough.rotation.y = rng.randf_range(0.0, TAU)
		tree_visual.add_child(bough)

	# Subtle bruised-violet luminous canopy wisps high in the branches.
	var canopy_mist := MeshInstance3D.new()
	var mist_quad := QuadMesh.new()
	mist_quad.size = Vector2(9.0, 5.5)
	mist_quad.material = ProceduralTextures.get_soft_mist_material(Color(0.38, 0.22, 0.58, 0.12))
	canopy_mist.mesh = mist_quad
	canopy_mist.position = Vector3(0, tree_height * 0.72, 0)
	tree_visual.add_child(canopy_mist)

	parent.add_child(tree_visual)


static func _build_sky_eclipse(parent: Node3D) -> void:
	var eclipse_root := Node3D.new()
	eclipse_root.name = "TheLastEclipseCelestial"
	eclipse_root.position = Vector3(-55.0, 145.0, -210.0)

	var corona := MeshInstance3D.new()
	var corona_quad := QuadMesh.new()
	corona_quad.size = Vector2(54.0, 54.0)
	corona_quad.material = ProceduralTextures.get_eclipse_corona_material()
	corona.mesh = corona_quad
	corona.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	eclipse_root.add_child(corona)

	var dark_moon := MeshInstance3D.new()
	var moon_mesh := SphereMesh.new()
	moon_mesh.radius = 9.0
	moon_mesh.height = 18.0
	moon_mesh.radial_segments = 16
	moon_mesh.rings = 8
	var moon_mat := StandardMaterial3D.new()
	moon_mat.albedo_color = Color(0.006, 0.008, 0.020)
	moon_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	moon_mesh.material = moon_mat
	dark_moon.mesh = moon_mesh
	dark_moon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	eclipse_root.add_child(dark_moon)

	parent.add_child(eclipse_root)


static func _build_distant_cathedral_silhouettes(parent: Node3D, height_fn: Callable) -> void:
	# Distant colossal gothic monoliths & dead spires fading into the horizon mist.
	var sil_mat := StandardMaterial3D.new()
	sil_mat.albedo_color = Color(0.025, 0.028, 0.068)
	sil_mat.roughness = 1.0

	var rng := RandomNumberGenerator.new()
	rng.seed = 31907
	var spires := Node3D.new()
	spires.name = "DistantHorizonSpires"

	for i in range(18):
		var angle := (float(i) / 18.0) * TAU + rng.randf_range(-0.1, 0.1)
		var dist := rng.randf_range(56.0, 88.0)
		var x := cos(angle) * dist
		var z := sin(angle) * dist
		var h := rng.randf_range(22.0, 44.0)
		var w := rng.randf_range(2.2, 4.6)
		var spire := MeshInstance3D.new()
		var smesh := CylinderMesh.new()
		smesh.top_radius = w * 0.18
		smesh.bottom_radius = w
		smesh.height = h
		smesh.radial_segments = 6
		smesh.material = sil_mat
		spire.mesh = smesh
		spire.position = Vector3(x, float(height_fn.call(0.0, 0.0)) + h * 0.42, z)
		spire.rotation = Vector3(rng.randf_range(-0.06, 0.06), rng.randf_range(0.0, TAU), rng.randf_range(-0.06, 0.06))
		spire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		spires.add_child(spire)

	parent.add_child(spires)


static func _build_drifting_mist_layers(parent: Node3D, height_fn: Callable) -> void:
	var mist_mats := [
		ProceduralTextures.get_soft_mist_material(Color(0.24, 0.26, 0.56, 0.14)),
		ProceduralTextures.get_soft_mist_material(Color(0.38, 0.22, 0.52, 0.12))
	]
	var rng := RandomNumberGenerator.new()
	rng.seed = 88412
	for i in range(14):
		var x := rng.randf_range(-34.0, 34.0)
		var z := rng.randf_range(-36.0, 12.0)
		var y := float(height_fn.call(x, z)) + rng.randf_range(1.6, 5.5)
		var mist := MeshInstance3D.new()
		mist.name = "AmbientMote"
		var quad := QuadMesh.new()
		var w := rng.randf_range(8.5, 15.0)
		quad.size = Vector2(w, w * 0.55)
		quad.material = mist_mats[i % mist_mats.size()]
		mist.mesh = quad
		var home := Vector3(x, y, z)
		mist.position = home
		mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mist.set_meta("mote_home", home)
		mist.set_meta("mote_phase", rng.randf_range(0.0, TAU))
		mist.set_meta("mote_drift", rng.randf_range(0.45, 1.15))
		mist.add_to_group("ambient_motes")
		parent.add_child(mist)