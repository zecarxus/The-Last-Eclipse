extends Node3D
## Reusable low-poly flying lighthouse blockout.
## This is a visual vehicle prototype; flight physics and cockpit controls are separate work.

@export var rotor_speed := 0.72
@export var animate_rotors := true

var rotor_nodes: Array[Node3D] = []
var lantern_light: OmniLight3D


func _ready() -> void:
	_build_vessel()


func _process(delta: float) -> void:
	if not animate_rotors:
		return
	for index in range(rotor_nodes.size()):
		var rotor := rotor_nodes[index]
		if is_instance_valid(rotor):
			var direction := -1.0 if index % 2 == 0 else 1.0
			rotor.rotation.z += delta * rotor_speed * direction


func set_rotor_speed(value: float) -> void:
	rotor_speed = clampf(value, 0.1, 1.8)


func set_lantern_output(value: float) -> void:
	if is_instance_valid(lantern_light):
		lantern_light.light_energy = lerpf(0.25, 3.0, clampf(value, 0.0, 1.0))


func _build_vessel() -> void:
	var dark_iron := _material(Color(0.105, 0.12, 0.16), 0.82, 0.35)
	var old_stone := _material(Color(0.24, 0.25, 0.27), 0.94)
	var warm_brass := _material(Color(0.48, 0.32, 0.15), 0.62, 0.72)
	var lantern_glass := _material(Color(0.38, 0.66, 0.92, 0.42), 0.18, 0.22, true)
	var sailcloth := _material(Color(0.19, 0.22, 0.25), 0.96)
	var warm_glow := _material(Color(1.0, 0.69, 0.31), 0.32, 0.12, false, true)

	# The broad lower hull makes the silhouette read as a vessel, not a tower
	# placed on an ordinary boat.
	_add_box("LowerKeel", Vector3(5.6, 0.7, 4.0), Vector3(0.0, -2.25, 0.0), dark_iron)
	_add_box("MainDeck", Vector3(7.2, 0.38, 5.2), Vector3(0.0, -1.65, 0.0), old_stone)
	_add_cylinder("CentralTower", 1.45, 1.85, 6.4, Vector3(0.0, 1.55, 0.0), old_stone)
	_add_cylinder("TowerFoot", 2.15, 1.72, 0.72, Vector3(0.0, -1.1, 0.0), dark_iron)

	# Narrow vertical ribs and a projecting gallery give the structure its
	# unmistakable lighthouse profile.
	_add_cylinder("LanternGallery", 2.0, 2.0, 0.34, Vector3(0.0, 4.75, 0.0), warm_brass)
	_add_cylinder("LanternLowerRim", 1.72, 1.72, 0.24, Vector3(0.0, 5.05, 0.0), dark_iron)
	_add_cylinder("LanternGlass", 1.38, 1.38, 1.72, Vector3(0.0, 6.0, 0.0), lantern_glass)
	_add_cylinder("LanternUpperRim", 1.68, 1.68, 0.24, Vector3(0.0, 6.94, 0.0), warm_brass)
	_add_cylinder("LanternRoof", 0.18, 1.85, 0.72, Vector3(0.0, 7.38, 0.0), dark_iron)
	_add_cylinder("RoofFinial", 0.08, 0.08, 0.85, Vector3(0.0, 8.15, 0.0), warm_brass)

	for post_index in range(8):
		var angle := TAU * float(post_index) / 8.0
		var post := _add_box("LanternFrame_%02d" % post_index, Vector3(0.13, 1.75, 0.13), Vector3(cos(angle) * 1.42, 6.0, sin(angle) * 1.42), warm_brass)
		post.rotation.y = -angle

	# Four clearly separated windmill-like flight mechanisms. Their opposite
	# rotation directions make the machine feel engineered, not decorative.
	var rotor_positions: Array[Vector3] = [
		Vector3(4.0, 4.05, 0.0),
		Vector3(-4.0, 4.05, 0.0),
		Vector3(0.0, 4.05, 3.65),
		Vector3(0.0, 4.05, -3.65)
	]
	for rotor_index in range(rotor_positions.size()):
		_build_rotor(rotor_index, rotor_positions[rotor_index], warm_brass, dark_iron, sailcloth)

	# Six small gliding boats are attached below the platform, one for each
	# member of the crew. They are emergency craft, not ordinary lifeboats.
	for boat_index in range(6):
		var angle := TAU * float(boat_index) / 6.0
		var boat_position := Vector3(cos(angle) * 3.35, -4.05, sin(angle) * 2.85)
		_build_glider_boat(boat_index, boat_position, dark_iron, sailcloth, warm_brass)

	# A small ring of warm windows gives the vessel a lived-in scale.
	for window_index in range(10):
		var angle := TAU * float(window_index) / 10.0
		var window := _add_box("WarmWindow_%02d" % window_index, Vector3(0.22, 0.48, 0.08), Vector3(cos(angle) * 1.48, 1.35, sin(angle) * 1.48), warm_glow)
		window.rotation.y = -angle

	lantern_light = OmniLight3D.new()
	lantern_light.name = "GreatLanternGlow"
	lantern_light.position = Vector3(0.0, 6.0, 0.0)
	lantern_light.light_color = Color(0.52, 0.72, 1.0)
	lantern_light.light_energy = 2.2
	lantern_light.omni_range = 19.0
	add_child(lantern_light)


func _build_rotor(index: int, rotor_position: Vector3, brass: Material, iron: Material, cloth: Material) -> void:
	var mount := Node3D.new()
	mount.name = "FlightRotor_%02d" % index
	mount.position = rotor_position
	mount.rotation.y = float(index) * PI * 0.5
	add_child(mount)
	rotor_nodes.append(mount)

	var hub := MeshInstance3D.new()
	hub.name = "RotorHub"
	var hub_mesh := SphereMesh.new()
	hub_mesh.radius = 0.48
	hub_mesh.height = 0.96
	hub_mesh.radial_segments = 8
	hub_mesh.rings = 4
	hub.mesh = hub_mesh
	hub.material_override = brass
	mount.add_child(hub)

	var shaft := _add_child_box(mount, "RotorShaft", Vector3(0.38, 0.38, 1.45), Vector3.ZERO, iron)
	shaft.rotation.y = PI * 0.5

	for blade_index in range(4):
		var angle := TAU * float(blade_index) / 4.0
		var blade := _add_child_box(mount, "RotorBlade_%02d" % blade_index, Vector3(0.34, 2.35, 0.52), Vector3(sin(angle) * 1.28, cos(angle) * 1.28, 0.0), cloth)
		blade.rotation.z = -angle
		var brace := _add_child_box(mount, "RotorBrace_%02d" % blade_index, Vector3(0.16, 1.3, 0.24), Vector3(sin(angle) * 0.72, cos(angle) * 0.72, 0.0), brass)
		brace.rotation.z = -angle


func _build_glider_boat(index: int, boat_position: Vector3, iron: Material, cloth: Material, brass: Material) -> void:
	var boat := Node3D.new()
	boat.name = "EmergencyGlider_%02d" % index
	boat.position = boat_position
	boat.rotation.y = atan2(-boat_position.x, -boat_position.z)
	add_child(boat)

	_add_child_box(boat, "GliderHull", Vector3(1.15, 0.34, 2.65), Vector3.ZERO, iron)
	_add_child_box(boat, "GliderRim", Vector3(1.3, 0.12, 2.82), Vector3(0.0, 0.22, 0.0), brass)
	_add_child_box(boat, "FoldedWing", Vector3(3.4, 0.10, 0.72), Vector3(0.0, 0.48, -0.12), cloth)
	_add_child_box(boat, "Seat", Vector3(0.72, 0.3, 0.55), Vector3(0.0, 0.48, 0.42), iron)
	var tether := _add_child_box(boat, "ReleaseTether", Vector3(0.07, 1.15, 0.07), Vector3(0.0, 0.85, 0.0), brass)
	tether.rotation.z = 0.12 if index % 2 == 0 else -0.12


func _material(color: Color, roughness: float, metallic: float = 0.0, transparent: bool = false, emission: bool = false) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.roughness = roughness
	result.metallic = metallic
	if transparent:
		result.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emission:
		result.emission_enabled = true
		result.emission = color
		result.emission_energy_multiplier = 1.1
	return result


func _add_box(node_name: String, dimensions: Vector3, node_position: Vector3, material: Material) -> MeshInstance3D:
	return _add_child_box(self, node_name, dimensions, node_position, material)


func _add_child_box(parent: Node3D, node_name: String, dimensions: Vector3, node_position: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	instance.mesh = mesh
	instance.material_override = material
	instance.position = node_position
	parent.add_child(instance)
	return instance


func _add_cylinder(node_name: String, top_radius: float, bottom_radius: float, height: float, node_position: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = bottom_radius
	mesh.height = height
	mesh.radial_segments = 12
	instance.mesh = mesh
	instance.material_override = material
	instance.position = node_position
	add_child(instance)
	return instance
