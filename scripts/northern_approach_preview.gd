extends Node3D

const INTERACTABLE_SCRIPT := preload("res://scripts/interactable.gd")
## Provisional greybox for Region D — the northern approach to Edrath.
## Can run as a standalone preview or be embedded beyond the forest's southern edge.

const ROAD_POINTS: Array[Vector2] = [
	Vector2(0.0, -58.0),
	Vector2(1.2, -38.0),
	Vector2(2.0, -18.0),
	Vector2(0.0, 2.0),
	Vector2(-1.8, 22.0),
	Vector2(0.0, 48.0),
	Vector2(0.0, 78.0),
	Vector2(0.0, 105.0),
	Vector2(0.0, 132.0),
	Vector2(0.8, 160.0),
	Vector2(-0.6, 190.0),
	Vector2(0.0, 220.0)
]

var terrain_material: StandardMaterial3D
var road_material: StandardMaterial3D
var stone_material: StandardMaterial3D
var timber_material: StandardMaterial3D
var plaster_material: StandardMaterial3D
var roof_material: StandardMaterial3D

func _ready() -> void:
	_build_materials()
	var embedded := bool(get_meta("embedded_region", false))
	if not embedded:
		_build_environment()
	_build_terrain()
	_build_road()
	_build_roadside_hamlets()
	_build_route_signpost()
	_build_patrol_shelter()
	_build_distant_gate()
	_build_city_entry_block()
	_build_city_district_expansion()
	if not embedded:
		_build_preview_camera()
	print("The Last Eclipse — Northern Approach greybox loaded. Embedded: %s" % str(embedded))

func _build_materials() -> void:
	terrain_material = _material(Color(0.105, 0.145, 0.115), 1.0)
	road_material = _material(Color(0.24, 0.225, 0.19), 1.0)
	stone_material = _material(Color(0.27, 0.29, 0.30), 0.95)
	timber_material = _material(Color(0.20, 0.135, 0.085), 0.95)
	plaster_material = _material(Color(0.39, 0.36, 0.29), 1.0)
	roof_material = _material(Color(0.16, 0.19, 0.20), 0.95)

func _material(color: Color, roughness: float) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.roughness = roughness
	return result

func _build_environment() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.035, 0.055, 0.105)
	sky_material.sky_horizon_color = Color(0.20, 0.23, 0.29)
	sky_material.ground_bottom_color = Color(0.045, 0.055, 0.055)
	sky_material.ground_horizon_color = Color(0.16, 0.18, 0.19)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.34, 0.39, 0.48)
	environment.ambient_light_energy = 0.55
	var world := WorldEnvironment.new()
	world.environment = environment
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38.0, -28.0, 0.0)
	sun.light_color = Color(0.66, 0.72, 0.88)
	sun.light_energy = 0.65
	sun.shadow_enabled = true
	add_child(sun)

func _terrain_height(x: float, z: float) -> float:
	var west_rise := 0.62 * exp(-((x + 30.0) * (x + 30.0) + (z - 4.0) * (z - 4.0)) / 520.0)
	var east_rise := 0.48 * exp(-((x - 28.0) * (x - 28.0) + (z + 8.0) * (z + 8.0)) / 430.0)
	var road_valley := -0.16 * exp(-(x * x) / 95.0)
	return 0.16 * sin(x * 0.075) + 0.13 * cos(z * 0.052) + west_rise + east_rise + road_valley

func _build_terrain() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half := 70.0
	var z_end := 235.0
	var step := 2.0
	var z_start := -54.0 if bool(get_meta("embedded_region", false)) else -half
	var z_count := int((z_end - z_start) / step)
	var x_count := int((half * 2.0) / step)
	for zi in range(z_count):
		for xi in range(x_count):
			var x0 := -half + float(xi) * step
			var x1 := x0 + step
			var z0 := z_start + float(zi) * step
			var z1 := z0 + step
			var a := Vector3(x0, _terrain_height(x0, z0), z0)
			var b := Vector3(x0, _terrain_height(x0, z1), z1)
			var c := Vector3(x1, _terrain_height(x1, z0), z0)
			var d := Vector3(x1, _terrain_height(x1, z1), z1)
			# Clockwise from above: terrain front faces point toward the player.
			_add_triangle(surface, a, c, b)
			_add_triangle(surface, c, d, b)
	var mesh := surface.commit()
	var ground := StaticBody3D.new()
	ground.name = "ApproachTerrain"
	var visual := MeshInstance3D.new()
	visual.name = "RollingGround"
	visual.mesh = mesh
	visual.material_override = terrain_material
	ground.add_child(visual)
	var collision := CollisionShape3D.new()
	collision.name = "TerrainCollision"
	collision.shape = mesh.create_trimesh_shape()
	ground.add_child(collision)
	add_child(ground)

func _add_triangle(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	surface.set_normal(Vector3.UP)
	surface.add_vertex(a)
	surface.set_normal(Vector3.UP)
	surface.add_vertex(b)
	surface.set_normal(Vector3.UP)
	surface.add_vertex(c)

func _build_road() -> void:
	var root := Node3D.new()
	root.name = "OldRoadBecomingMaintainedRoad"
	add_child(root)
	for route_index in range(ROAD_POINTS.size() - 1):
		var start := ROAD_POINTS[route_index]
		var finish := ROAD_POINTS[route_index + 1]
		var delta := finish - start
		var pieces := maxi(1, int(ceil(delta.length() / 2.5)))
		for piece_index in range(pieces):
			var t0 := float(piece_index) / float(pieces)
			var t1 := float(piece_index + 1) / float(pieces)
			var p0 := start.lerp(finish, t0)
			var p1 := start.lerp(finish, t1)
			var segment_delta := p1 - p0
			var midpoint := (p0 + p1) * 0.5
			var segment := MeshInstance3D.new()
			var strip := BoxMesh.new()
			strip.size = Vector3(4.8, 0.09, segment_delta.length() + 0.12)
			strip.material = road_material
			segment.mesh = strip
			segment.position = Vector3(midpoint.x, _terrain_height(midpoint.x, midpoint.y) + 0.055, midpoint.y)
			segment.rotation.y = atan2(segment_delta.x, segment_delta.y)
			root.add_child(segment)

func _build_roadside_hamlets() -> void:
	_build_house(Vector3(-12.0, _terrain_height(-12.0, -1.0), -1.0), 0.18, 1.0, "North Road Farm")
	_build_house(Vector3(15.0, _terrain_height(15.0, 10.0), 10.0), -0.12, 0.9, "Roadside Cottage")
	_build_house(Vector3(-16.0, _terrain_height(-16.0, 19.0), 19.0), 0.32, 0.82, "Wayfarer Store")

func _build_house(origin: Vector3, yaw: float, scale_factor: float, label: String) -> void:
	var house := Node3D.new()
	house.name = label.replace(" ", "")
	house.position = origin
	house.rotation.y = yaw
	house.scale = Vector3.ONE * scale_factor
	house.set_script(INTERACTABLE_SCRIPT)
	house.set("display_name", label)
	house.set("description", _house_description(label))
	house.add_to_group("interactables")
	add_child(house)
	_add_box(house, "PlasterWalls", Vector3(0.0, 1.45, 0.0), Vector3(6.0, 2.9, 5.0), plaster_material)
	_add_box_collision(house, "HouseCollision", Vector3(0.0, 1.45, 0.0), Vector3(6.0, 2.9, 5.0))
	_add_box(house, "TimberFrame", Vector3(0.0, 2.75, 0.0), Vector3(6.25, 0.18, 5.25), timber_material)
	_add_box(house, "Roof", Vector3(0.0, 3.25, 0.0), Vector3(6.8, 0.42, 5.8), roof_material)
	_add_box(house, "RoofRidge", Vector3(0.0, 3.52, 0.0), Vector3(6.25, 0.16, 0.22), timber_material)
	_add_box(house, "DoorFrame", Vector3(0.0, 0.88, 2.59), Vector3(1.22, 1.82, 0.16), timber_material)
	_add_box(house, "Door", Vector3(0.0, 0.82, 2.69), Vector3(0.95, 1.65, 0.12), plaster_material)
	_add_box(house, "DoorHandle", Vector3(0.31, 0.86, 2.77), Vector3(0.08, 0.12, 0.05), stone_material)
	_add_box(house, "WindowLeft", Vector3(-1.9, 1.7, 2.57), Vector3(0.82, 0.72, 0.10), stone_material)
	_add_box(house, "WindowRight", Vector3(1.9, 1.7, 2.57), Vector3(0.82, 0.72, 0.10), stone_material)
	_add_box(house, "WindowLintelLeft", Vector3(-1.9, 2.12, 2.60), Vector3(1.0, 0.12, 0.16), timber_material)
	_add_box(house, "WindowLintelRight", Vector3(1.9, 2.12, 2.60), Vector3(1.0, 0.12, 0.16), timber_material)
	_add_box(house, "EntryStep", Vector3(0.0, 0.12, 2.95), Vector3(1.55, 0.24, 0.72), stone_material)
	_add_box_collision(house, "EntryStepCollision", Vector3(0.0, 0.12, 2.95), Vector3(1.55, 0.24, 0.72))
	_add_box(house, "Chimney", Vector3(-2.15, 4.05, -1.35), Vector3(0.72, 1.25, 0.72), stone_material)
	_add_box_collision(house, "ChimneyCollision", Vector3(-2.15, 4.05, -1.35), Vector3(0.72, 1.25, 0.72))
	var nameplate := Label3D.new()
	nameplate.name = "BuildingNameplate"
	nameplate.text = label.to_upper()
	nameplate.position = Vector3(0.0, 2.42, 2.78)
	nameplate.font_size = 20
	nameplate.modulate = Color(0.88, 0.82, 0.68)
	nameplate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	house.add_child(nameplate)

func _house_description(label: String) -> String:
	match label:
		"North Gate Inn":
			return "A modest inn for travellers arriving by the northern road. Its shutters are open, though the common room seems quieter than a road-facing inn ought to be."
		"Crown Road Workshop":
			return "A Crown-contracted workshop for hinges, cart fittings and road repairs. A slate by the door lists routine maintenance orders and a growing backlog of lantern brackets."
		"Edrath Storehouse":
			return "A Crown storehouse for road provisions and market supplies. Its loading doors are barred from the street; stamped inventory marks suggest the contents are carefully accounted for."
		"Crown Registry":
			return "The north ward's registry annex. Residents bring tenancy records, trade permissions and petitions here before they reach the central offices."
		"Lanternwright Hall":
			return "A craft hall responsible for maintaining the Crown's road lanterns. Spare glass, brass fittings and soot-darkened tools are visible through the high windows."
		"North Quarter Residence":
			return "A family residence above the north ward's busy road. A small household mark has been carved beside the door, worn smooth by years of passing hands."
		"Mason's Residence":
			return "A mason's home, built with heavier stonework than its neighbours. A stack of dressed blocks rests beneath the side wall, ready for the next repair contract."
		"North Road Farm":
			return "A small roadside farm supplying vegetables and grain to the northern market. The fields beyond the house are modest, but carefully tended."
		"Roadside Cottage":
			return "A quiet cottage set back from the road. Its repaired roof and fresh firewood suggest someone still tends the place, even when travellers are scarce."
		"Wayfarer Store":
			return "A little provisions store serving caravans before they reach Edrath's gate. Several empty hooks hang beneath the eaves where travel goods once stood."
		_:
			return "A building in Edrath's northern ward. Its purpose is known to the people who live and work along this road."

func _build_route_signpost() -> void:
	var signpost := Node3D.new()
	signpost.name = "NorthernRoadSignpost"
	signpost.position = Vector3(2.5, _terrain_height(2.5, 43.0), 43.0)
	signpost.set_script(INTERACTABLE_SCRIPT)
	signpost.set("display_name", "Edrath Road Sign")
	signpost.set("description", "A weathered sign points north toward Edrath and the Crown's northern gate. A smaller arrow points west toward the old track, but someone has crossed it out with black tar. Beneath the arrows, a fresh line reads: KEEP TO THE LANTERNS.")
	signpost.add_to_group("interactables")
	add_child(signpost)
	_add_box(signpost, "SignpostFooting", Vector3(0.0, 0.12, 0.0), Vector3(0.82, 0.24, 0.82), stone_material)
	_add_box(signpost, "SignpostPole", Vector3(0.0, 1.55, 0.0), Vector3(0.22, 3.1, 0.22), timber_material)
	_add_box(signpost, "NorthArrowBoard", Vector3(0.0, 2.48, 0.0), Vector3(2.65, 0.62, 0.16), timber_material)
	_add_box(signpost, "WestArrowBoard", Vector3(-0.24, 1.72, 0.0), Vector3(2.15, 0.54, 0.16), timber_material)
	var north_label := Label3D.new()
	north_label.name = "NorthRouteLabel"
	north_label.text = "EDRATH  →"
	north_label.position = Vector3(0.0, 2.48, -0.12)
	north_label.font_size = 38
	north_label.modulate = Color(0.88, 0.82, 0.65)
	north_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	signpost.add_child(north_label)
	var west_label := Label3D.new()
	west_label.name = "OldTrackLabel"
	west_label.text = "←  OLD TRACK"
	west_label.position = Vector3(-0.24, 1.72, -0.12)
	west_label.font_size = 30
	west_label.modulate = Color(0.66, 0.57, 0.48)
	west_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	signpost.add_child(west_label)
	var warning := Label3D.new()
	warning.name = "LanternWarning"
	warning.text = "KEEP TO THE LANTERNS"
	warning.position = Vector3(0.0, 0.92, -0.12)
	warning.font_size = 20
	warning.modulate = Color(0.83, 0.72, 0.51)
	warning.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	signpost.add_child(warning)

func _build_patrol_shelter() -> void:
	var shelter := Node3D.new()
	shelter.name = "RoadPatrolShelter"
	shelter.position = Vector3(6.0, _terrain_height(6.0, 29.0), 29.0)
	shelter.set_script(INTERACTABLE_SCRIPT)
	shelter.set("display_name", "Northern Road Patrol Noticeboard")
	shelter.set("description", "A rain-darkened patrol notice is pinned beneath the Edrath seal. The road is open to licensed merchants and sworn company escorts. Travellers are advised to keep to the marked road after dusk; the old western track is closed by order of the Crown. A smaller note, written in a different hand, warns: If the lanterns along the road are dark, do not follow anyone who calls from the fields.")
	shelter.add_to_group("interactables")
	add_child(shelter)
	for x in [-3.2, 3.2]:
		for z in [-2.4, 2.4]:
			_add_box(shelter, "ShelterPost", Vector3(x, 1.8, z), Vector3(0.32, 3.6, 0.32), timber_material)
	_add_box(shelter, "ShelterRoof", Vector3(0.0, 3.75, 0.0), Vector3(7.2, 0.42, 5.6), roof_material)
	_add_box(shelter, "PatrolTable", Vector3(0.0, 0.95, 0.0), Vector3(3.2, 0.18, 1.1), timber_material)
	_add_box(shelter, "NoticeBoard", Vector3(0.0, 1.85, -2.1), Vector3(2.4, 1.35, 0.18), stone_material)

func _build_distant_gate() -> void:
	var gate := Node3D.new()
	gate.name = "EdrathNorthernGateSilhouette"
	gate.position = Vector3(0.0, _terrain_height(0.0, 62.0), 62.0)
	add_child(gate)
	for x in [-7.0, 7.0]:
		_add_box(gate, "GateTower", Vector3(x, 7.0, 0.0), Vector3(4.2, 14.0, 4.2), stone_material)
		_add_box_collision(gate, "GateTowerCollision", Vector3(x, 7.0, 0.0), Vector3(4.2, 14.0, 4.2))
		_add_box(gate, "TowerCap", Vector3(x, 14.3, 0.0), Vector3(5.0, 0.7, 5.0), roof_material)
	_add_box(gate, "GateLintel", Vector3(0.0, 10.5, 0.0), Vector3(11.0, 2.4, 3.8), stone_material)
	_add_box_collision(gate, "GateLintelCollision", Vector3(0.0, 10.5, 0.0), Vector3(11.0, 2.4, 3.8))
	_add_box(gate, "GateWallLeft", Vector3(-5.5, 3.2, -1.4), Vector3(3.0, 6.4, 1.8), stone_material)
	_add_box_collision(gate, "GateWallLeftCollision", Vector3(-5.5, 3.2, -1.4), Vector3(3.0, 6.4, 1.8))
	_add_box(gate, "GateWallRight", Vector3(5.5, 3.2, -1.4), Vector3(3.0, 6.4, 1.8), stone_material)
	_add_box_collision(gate, "GateWallRightCollision", Vector3(5.5, 3.2, -1.4), Vector3(3.0, 6.4, 1.8))
	var sign := Label3D.new()
	sign.name = "GatePreviewLabel"
	sign.text = "EDRATH  •  NORTH GATE"
	sign.position = Vector3(0.0, 12.4, 2.2)
	sign.font_size = 44
	sign.modulate = Color(0.78, 0.82, 0.84)
	gate.add_child(sign)


func _build_city_entry_block() -> void:
	# The first street is deliberately small: it establishes an inhabited,
	# functioning kingdom without pretending the whole city is complete.
	_build_house(Vector3(-13.0, _terrain_height(-13.0, 88.0), 88.0), 0.18, 0.9, "North Gate Inn")
	_build_house(Vector3(14.0, _terrain_height(14.0, 104.0), 104.0), -0.12, 0.85, "Crown Road Workshop")
	_build_house(Vector3(-15.0, _terrain_height(-15.0, 123.0), 123.0), 0.32, 0.82, "Edrath Storehouse")
	_build_market_stall()
	_build_citizen(Vector3(2.4, _terrain_height(2.4, 55.0), 55.0), "North Gate Guard", "The guard checks the road with a tired, practised look. 'Keep your papers ready. The Crown has tightened entry rules since the last caravan failed to arrive. If you're bound for the city, use the main street and don't wander into the old western quarter.'", Color(0.22, 0.28, 0.34))
	_build_citizen(Vector3(-2.0, _terrain_height(-2.0, 91.0), 91.0), "Market Seller", "The seller is arranging ordinary goods beneath a patched awning. 'Fresh lamp oil, dried apples, needles, and travel bread. Nothing exotic today, I'm afraid. The northern road has been quiet.'", Color(0.42, 0.25, 0.16))
	_build_citizen(Vector3(2.0, _terrain_height(2.0, 114.0), 114.0), "Workshop Hand", "A workshop hand wipes soot from their palms. 'The Crown wants every road lantern checked before dusk. More work for us, less sleep for everyone else.'", Color(0.27, 0.32, 0.25))


func _build_city_district_expansion() -> void:
	# A second stretch of the northern ward: civic services, craft and homes.
	# All structures remain provisional greybox and sit outside the road corridor.
	_build_house(Vector3(14.0, _terrain_height(14.0, 153.0), 153.0), -0.16, 0.92, "Crown Registry")
	_build_house(Vector3(-15.0, _terrain_height(-15.0, 168.0), 168.0), 0.22, 0.94, "Lanternwright Hall")
	_build_house(Vector3(15.0, _terrain_height(15.0, 194.0), 194.0), -0.28, 0.86, "North Quarter Residence")
	_build_house(Vector3(-14.0, _terrain_height(-14.0, 216.0), 216.0), 0.12, 0.88, "Mason's Residence")
	_build_public_well()
	_build_district_noticeboard()
	_build_registry_petition_chest()
	_build_lanternwright_workbench()
	for z in [145.0, 174.0, 203.0, 229.0]:
		_build_street_lantern(-6.2, z)
		_build_street_lantern(6.2, z)

func _build_registry_petition_chest() -> void:
	var chest := Node3D.new()
	chest.name = "RegistryPetitionChest"
	chest.position = Vector3(8.9, _terrain_height(8.9, 158.0), 158.0)
	chest.set_script(INTERACTABLE_SCRIPT)
	chest.set("display_name", "Crown Registry Petition Chest")
	chest.set("description", "A locked civic chest stands beside the registry annex. Its brass-edged lid bears the Crown seal; a narrow slot accepts folded petitions, while a slate records that applications are sorted each morning. Most entries concern tenancy, market licences and repairs to the northern road.")
	chest.add_to_group("interactables")
	add_child(chest)
	_add_box(chest, "ChestBody", Vector3(0.0, 0.55, 0.0), Vector3(1.8, 0.95, 1.15), timber_material)
	_add_box(chest, "ChestLid", Vector3(0.0, 1.08, 0.0), Vector3(1.88, 0.18, 1.22), stone_material)
	_add_box(chest, "ChestFrontBand", Vector3(0.0, 0.58, 0.59), Vector3(1.72, 0.72, 0.08), stone_material)
	_add_box(chest, "CrownSeal", Vector3(0.0, 0.72, 0.65), Vector3(0.22, 0.24, 0.06), plaster_material)
	_add_box_collision(chest, "PetitionChestCollision", Vector3(0.0, 0.58, 0.0), Vector3(1.92, 1.18, 1.28))

func _build_lanternwright_workbench() -> void:
	var bench := Node3D.new()
	bench.name = "LanternwrightWorkbench"
	bench.position = Vector3(-8.9, _terrain_height(-8.9, 173.0), 173.0)
	bench.set_script(INTERACTABLE_SCRIPT)
	bench.set("display_name", "Lanternwright Workbench")
	bench.set("description", "A workbench holds a disassembled Crown road lantern, spare glass and carefully sorted brass fittings. A chalked work order asks for six replacement housings before the next patrol rotation. The tools are laid out as if their owner stepped away only moments ago.")
	bench.add_to_group("interactables")
	add_child(bench)
	_add_box(bench, "WorkbenchTop", Vector3(0.0, 1.05, 0.0), Vector3(3.2, 0.18, 1.25), timber_material)
	for x in [-1.38, 1.38]:
		for z in [-0.48, 0.48]:
			_add_box(bench, "WorkbenchLeg", Vector3(x, 0.5, z), Vector3(0.16, 1.0, 0.16), timber_material)
	_add_box(bench, "ToolRackBack", Vector3(0.0, 1.72, -0.48), Vector3(2.5, 1.15, 0.12), stone_material)
	_add_box(bench, "SpareLanternHousing", Vector3(-0.78, 1.48, 0.02), Vector3(0.48, 0.52, 0.48), plaster_material)
	_add_box(bench, "BrassFittingsTray", Vector3(0.62, 1.18, 0.05), Vector3(0.78, 0.08, 0.56), stone_material)
	_add_box_collision(bench, "WorkbenchCollision", Vector3(0.0, 0.58, 0.0), Vector3(3.25, 1.22, 1.3))
func _build_public_well() -> void:
	var well := Node3D.new()
	well.name = "NorthWardPublicWell"
	well.position = Vector3(-8.8, _terrain_height(-8.8, 181.0), 181.0)
	well.set_script(INTERACTABLE_SCRIPT)
	well.set("display_name", "North Ward Public Well")
	well.set("description", "A shared stone well serves the houses beyond the market street. A Crown notice asks residents to report any change in the water's taste or colour to the registry.")
	well.add_to_group("interactables")
	add_child(well)
	var ring := MeshInstance3D.new()
	ring.name = "WellStoneRim"
	var ring_mesh := CylinderMesh.new()
	ring_mesh.top_radius = 1.05
	ring_mesh.bottom_radius = 1.18
	ring_mesh.height = 1.0
	ring_mesh.material = stone_material
	ring.mesh = ring_mesh
	ring.position.y = 0.5
	well.add_child(ring)
	var body := StaticBody3D.new()
	body.name = "WellCollisionBody"
	var collision := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 1.12
	shape.height = 1.0
	collision.shape = shape
	collision.position.y = 0.5
	body.add_child(collision)
	well.add_child(body)
	var dark_water := MeshInstance3D.new()
	dark_water.name = "WaterSurface"
	var water_mesh := CylinderMesh.new()
	water_mesh.top_radius = 0.82
	water_mesh.bottom_radius = 0.82
	water_mesh.height = 0.035
	water_mesh.material = roof_material
	dark_water.mesh = water_mesh
	dark_water.position.y = 0.91
	well.add_child(dark_water)

func _build_street_lantern(x: float, z: float) -> void:
	var post := Node3D.new()
	post.name = "CrownRoadLantern_%03d" % int(z)
	post.position = Vector3(x, _terrain_height(x, z), z)
	add_child(post)
	_add_box(post, "LanternPost", Vector3(0.0, 2.0, 0.0), Vector3(0.20, 4.0, 0.20), timber_material)
	_add_box_collision(post, "LanternPostCollision", Vector3(0.0, 2.0, 0.0), Vector3(0.28, 4.0, 0.28))
	_add_box(post, "LanternArm", Vector3(0.42, 3.55, 0.0), Vector3(0.95, 0.14, 0.14), timber_material)
	var housing := MeshInstance3D.new()
	housing.name = "LanternHousing"
	var housing_mesh := BoxMesh.new()
	housing_mesh.size = Vector3(0.52, 0.62, 0.52)
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(0.72, 0.54, 0.28)
	glow.emission_enabled = true
	glow.emission = Color(0.55, 0.30, 0.10)
	glow.emission_energy_multiplier = 0.7
	housing_mesh.material = glow
	housing.mesh = housing_mesh
	housing.position = Vector3(0.82, 3.25, 0.0)
	post.add_child(housing)

func _build_district_noticeboard() -> void:
	var board := Node3D.new()
	board.name = "NorthWardNoticeboard"
	board.position = Vector3(8.8, _terrain_height(8.8, 181.0), 181.0)
	board.set_script(INTERACTABLE_SCRIPT)
	board.set("display_name", "North Ward Civic Noticeboard")
	board.set("description", "The Crown Registry posts market-day notices, water inspections and requests for skilled labour here. One recent notice asks for lanternwright apprentices; another records the closure of the old western track.")
	board.add_to_group("interactables")
	add_child(board)
	_add_box(board, "NoticeboardFrame", Vector3(0.0, 1.45, 0.0), Vector3(2.4, 2.1, 0.18), timber_material)
	_add_box_collision(board, "NoticeboardCollision", Vector3(0.0, 1.45, 0.0), Vector3(2.5, 2.2, 0.24))
	_add_box(board, "NoticeboardFace", Vector3(0.0, 1.45, 0.11), Vector3(2.12, 1.78, 0.035), plaster_material)

func _build_market_stall() -> void:
	var stall := Node3D.new()
	stall.name = "NorthGateMarketStall"
	stall.position = Vector3(-5.0, _terrain_height(-5.0, 91.0), 91.0)
	add_child(stall)
	_add_box(stall, "Counter", Vector3(0.0, 0.82, 0.0), Vector3(3.8, 1.45, 1.35), timber_material)
	_add_box_collision(stall, "CounterCollision", Vector3(0.0, 0.82, 0.0), Vector3(3.8, 1.45, 1.35))
	_add_box(stall, "Awning", Vector3(0.0, 2.05, 0.0), Vector3(4.4, 0.18, 2.4), roof_material)
	for x in [-1.55, 1.55]:
		_add_box(stall, "AwningPost", Vector3(x, 1.5, -0.78), Vector3(0.14, 3.0, 0.14), timber_material)
	for x in [-1.0, 0.0, 1.0]:
		var crate := MeshInstance3D.new()
		crate.name = "MarketCrate"
		var crate_mesh := BoxMesh.new()
		crate_mesh.size = Vector3(0.62, 0.42, 0.58)
		crate_mesh.material = plaster_material
		crate.mesh = crate_mesh
		crate.position = Vector3(x, 1.68, 0.0)
		stall.add_child(crate)

func _build_citizen(origin: Vector3, title: String, spoken_text: String, clothing_color: Color) -> void:
	var citizen := Node3D.new()
	citizen.name = title.replace(" ", "")
	citizen.position = origin
	citizen.set_script(INTERACTABLE_SCRIPT)
	citizen.set("display_name", title)
	citizen.set("description", spoken_text)
	citizen.add_to_group("interactables")
	add_child(citizen)
	var collision_body := StaticBody3D.new()
	collision_body.name = "CitizenCollisionBody"
	var collision := CollisionShape3D.new()
	collision.name = "CitizenCollision"
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.32
	capsule.height = 1.7
	collision.shape = capsule
	collision.position.y = 0.85
	collision_body.add_child(collision)
	citizen.add_child(collision_body)
	var clothing := StandardMaterial3D.new()
	clothing.albedo_color = clothing_color
	clothing.roughness = 0.95
	var body := MeshInstance3D.new()
	body.name = "ClothingSilhouette"
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.34
	body_mesh.height = 1.35
	body_mesh.material = clothing
	body.mesh = body_mesh
	body.position = Vector3(0.0, 0.92, 0.0)
	citizen.add_child(body)
	var head := MeshInstance3D.new()
	head.name = "HeadSilhouette"
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.23
	head_mesh.height = 0.46
	head_mesh.material = plaster_material
	head.mesh = head_mesh
	head.position = Vector3(0.0, 1.78, 0.0)
	citizen.add_child(head)
	var name_label := Label3D.new()
	name_label.name = "CitizenLabel"
	name_label.text = title
	name_label.position = Vector3(0.0, 2.25, 0.0)
	name_label.font_size = 24
	name_label.modulate = Color(0.84, 0.84, 0.78)
	name_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	citizen.add_child(name_label)

func _add_box_collision(parent: Node3D, body_name: String, local_position: Vector3, dimensions: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = body_name
	body.position = local_position
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	parent.add_child(body)

func _add_box(parent: Node3D, node_name: String, local_position: Vector3, dimensions: Vector3, material: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var box := BoxMesh.new()
	box.size = dimensions
	box.material = material
	mesh_instance.mesh = box
	mesh_instance.position = local_position
	parent.add_child(mesh_instance)

func _build_preview_camera() -> void:
	var camera := Camera3D.new()
	camera.name = "ApproachPreviewCamera"
	camera.position = Vector3(0.0, 13.0, -48.0)
	camera.fov = 62.0
	add_child(camera)
	# look_at() and make_current() are safest after the camera enters the tree.
	camera.look_at(Vector3(0.0, 2.0, 78.0), Vector3.UP)
	camera.make_current()
