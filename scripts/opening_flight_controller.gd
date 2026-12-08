extends Node3D
## First playable, deterministic arcade flight prototype.
## Story fuel shortage is intentional; ordinary control mistakes remain recoverable.

const VESSEL_SCENE: PackedScene = preload("res://scenes/flying_lighthouse.tscn")
const PILOT_STATION_SCENE: PackedScene = preload("res://scenes/pilot_station.tscn")

@export var forward_acceleration := 2.8
@export var maximum_speed := 24.0
@export var vertical_response := 2.4
@export var maximum_climb_rate := 5.0
@export var yaw_response := 0.62
@export var fuel_burn_per_second := 0.22

var vessel: Node3D
var station: Node
var camera: Camera3D
var thrust := 0.42
var lift := 0.55
var steering := 0.0
var stabilisation := true
var rotor_balance := 0.0
var trim := 0.0
var lantern_output := 0.7
var reserve_routing := 0.0
var speed := 8.0
var vertical_speed := 0.0
var fuel := 100.0
var elapsed := 0.0
var telemetry_clock := 0.0
var wind_strength := 0.0
var wind_direction := 1.0
var lateral_drift_velocity := 0.0
var crosswind_force := 0.0
var drift_stability_time := 0.0
var cloud_material: StandardMaterial3D
var weather_phase := "CALM"
var instrument_anomaly_seen := false
var instrument_anomaly_active := false
var instrument_anomaly_elapsed := 0.0
var flight_heading := 0.0
var tutorial_step := 0
var saw_starboard_turn := false
var saw_stabilisation_off := false


func _ready() -> void:
	_build_world()
	_build_vessel()
	_build_camera()
	_build_station()
	_update_telemetry()
	_update_tutorial()
	_start_from_black()


func _physics_process(delta: float) -> void:
	if vessel == null:
		return
	elapsed += delta
	_update_weather(delta)
	_update_instrument_anomaly(delta)

	var effective_thrust := thrust
	if fuel <= 0.0:
		effective_thrust = minf(thrust, 0.16)
	var thrust_acceleration := effective_thrust * forward_acceleration
	var reserve_boost := reserve_routing * 0.8
	speed = move_toward(speed, minf(maximum_speed, 5.0 + thrust_acceleration * 4.0 + reserve_boost), delta * 2.2)
	flight_heading -= (steering * yaw_response + wind_strength * wind_direction * 0.12) * delta
	vessel.rotation.y = flight_heading
	crosswind_force = wind_strength * wind_direction * 1.35 - rotor_balance * 0.75
	lateral_drift_velocity = move_toward(lateral_drift_velocity, crosswind_force, delta * 0.65)
	if absf(lateral_drift_velocity) < 0.08:
		drift_stability_time += delta
	else:
		drift_stability_time = 0.0
	vessel.position += -vessel.global_basis.z * speed * delta
	vessel.position += vessel.global_basis.x * lateral_drift_velocity * delta

	var desired_climb := (lift - 0.5) * maximum_climb_rate + trim * 1.1
	vertical_speed = move_toward(vertical_speed, desired_climb, delta * vertical_response)
	vessel.position.y += vertical_speed * delta

	var rotor_instability := rotor_balance * 0.18 + wind_strength * wind_direction * 0.08
	var target_roll := rotor_instability + crosswind_force * 0.14
	var target_pitch := (0.5 - lift) * 0.09
	if stabilisation:
		target_roll *= 0.28
		target_pitch *= 0.3
	vessel.rotation.z = lerp_angle(vessel.rotation.z, target_roll, delta * (2.8 if stabilisation else 1.1))
	vessel.rotation.x = lerp_angle(vessel.rotation.x, target_pitch, delta * (2.2 if stabilisation else 0.8))

	if vessel.has_method("set_rotor_speed"):
		vessel.call("set_rotor_speed", 0.35 + effective_thrust * 0.9 + absf(rotor_balance) * 0.2)
	if vessel.has_method("set_lantern_output"):
		vessel.call("set_lantern_output", lantern_output)

	var burn := fuel_burn_per_second * (0.55 + effective_thrust * 0.5 + lantern_output * 0.18 + reserve_routing * 0.75)
	fuel = maxf(0.0, fuel - burn * delta)
	_update_camera(delta)
	telemetry_clock += delta
	if telemetry_clock >= 0.2:
		telemetry_clock = 0.0
		_update_telemetry()
		_update_tutorial()


func _build_world() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.25, 0.34, 0.58)
	environment.ambient_light_energy = 0.8
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.008, 0.018, 0.065)
	sky_material.sky_horizon_color = Color(0.055, 0.09, 0.19)
	sky_material.ground_bottom_color = Color(0.006, 0.01, 0.03)
	sky_material.ground_horizon_color = Color(0.025, 0.045, 0.09)
	sky.sky_material = sky_material
	environment.sky = sky
	var world := WorldEnvironment.new()
	world.environment = environment
	add_child(world)
	var moonlight := DirectionalLight3D.new()
	moonlight.rotation_degrees = Vector3(-38.0, -28.0, 0.0)
	moonlight.light_color = Color(0.48, 0.62, 1.0)
	moonlight.light_energy = 1.15
	add_child(moonlight)
	_build_cloud_layers()


func _build_cloud_layers() -> void:
	var cloud_mesh := SphereMesh.new()
	cloud_mesh.radius = 1.0
	cloud_mesh.height = 2.0
	cloud_mesh.radial_segments = 8
	cloud_mesh.rings = 4
	cloud_material = StandardMaterial3D.new()
	cloud_material.albedo_color = Color(0.055, 0.085, 0.15)
	cloud_material.roughness = 1.0
	cloud_material.emission_enabled = true
	cloud_material.emission = Color(0.012, 0.022, 0.052)
	cloud_material.emission_energy_multiplier = 0.28
	var cloud_bands := [
		Vector3(-24.0, 7.0, -38.0), Vector3(31.0, 12.0, -68.0),
		Vector3(-38.0, 4.0, -102.0), Vector3(18.0, 16.0, -132.0),
		Vector3(-16.0, 9.0, -166.0), Vector3(42.0, 6.0, -198.0),
		Vector3(-44.0, 14.0, -232.0), Vector3(12.0, 5.0, -266.0)
	]
	var lobe_offsets := [Vector3.ZERO, Vector3(2.2, 0.25, -1.1), Vector3(-2.0, -0.2, 1.3)]
	var lobe_scales := [Vector3(7.5, 1.5, 3.8), Vector3(5.0, 1.9, 3.2), Vector3(5.8, 1.35, 3.0)]
	for band_index in range(cloud_bands.size()):
		var band := Node3D.new()
		band.name = "DistantCloudBand_%02d" % band_index
		band.position = cloud_bands[band_index]
		add_child(band)
		for lobe_index in range(lobe_offsets.size()):
			var lobe := MeshInstance3D.new()
			lobe.mesh = cloud_mesh
			lobe.material_override = cloud_material
			lobe.position = lobe_offsets[lobe_index]
			lobe.scale = lobe_scales[lobe_index]
			lobe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			band.add_child(lobe)


func _update_weather(delta: float) -> void:
	var target_strength := 0.18
	var target_direction := 1.0
	if elapsed >= 18.0 and elapsed < 34.0:
		weather_phase = "WIND RISING"
		target_strength = 0.34
	elif elapsed >= 34.0 and elapsed < 54.0:
		weather_phase = "SQUALL"
		target_strength = 0.62
		target_direction = -1.0
	elif elapsed >= 54.0:
		weather_phase = "AFTERSTORM"
		target_strength = 0.38
		target_direction = -1.0
	else:
		weather_phase = "CALM"
	var gust := 0.07 * sin(elapsed * (0.42 if weather_phase == "SQUALL" else 0.2))
	wind_strength = move_toward(wind_strength, target_strength + gust, delta * (0.12 if weather_phase == "SQUALL" else 0.055))
	wind_direction = move_toward(wind_direction, target_direction, delta * (0.22 if weather_phase == "SQUALL" else 0.08))
	if cloud_material != null:
		var storm_mix := 0.0
		if weather_phase == "WIND RISING":
			storm_mix = 0.3
		elif weather_phase == "SQUALL":
			storm_mix = 0.85
		elif weather_phase == "AFTERSTORM":
			storm_mix = 0.48
		cloud_material.albedo_color = Color(0.055, 0.085, 0.15).lerp(Color(0.018, 0.026, 0.055), storm_mix)
		cloud_material.emission = Color(0.012, 0.022, 0.052).lerp(Color(0.004, 0.007, 0.018), storm_mix)


func _update_instrument_anomaly(delta: float) -> void:
	if not instrument_anomaly_seen and elapsed >= 44.0:
		instrument_anomaly_seen = true
		instrument_anomaly_active = true
		instrument_anomaly_elapsed = 0.0
	if instrument_anomaly_active:
		instrument_anomaly_elapsed += delta
		if instrument_anomaly_elapsed >= 5.5:
			instrument_anomaly_active = false


func _build_vessel() -> void:
	vessel = VESSEL_SCENE.instantiate()
	vessel.name = "PlayableFlyingLighthouse"
	add_child(vessel)
	vessel.position = Vector3.ZERO


func _build_camera() -> void:
	# The opening is experienced from the pilot's position, not as a detached
	# third-person chase camera. The camera inherits vessel pitch, roll and yaw.
	camera = Camera3D.new()
	camera.name = "PilotViewCamera"
	camera.position = Vector3(0.0, -0.82, -2.55)
	camera.fov = 76.0
	camera.near = 0.06
	camera.far = 260.0
	vessel.add_child(camera)
	camera.current = true


func _build_station() -> void:
	var layer := CanvasLayer.new()
	layer.name = "PilotHUD"
	add_child(layer)
	station = PILOT_STATION_SCENE.instantiate()
	layer.add_child(station)
	station.connect("thrust_changed", Callable(self, "_on_thrust_changed"))
	station.connect("lift_changed", Callable(self, "_on_lift_changed"))
	station.connect("steering_changed", Callable(self, "_on_steering_changed"))
	station.connect("stabilisation_changed", Callable(self, "_on_stabilisation_changed"))
	station.connect("rotor_balance_changed", Callable(self, "_on_rotor_balance_changed"))
	station.connect("trim_changed", Callable(self, "_on_trim_changed"))
	station.connect("lantern_output_changed", Callable(self, "_on_lantern_output_changed"))
	station.connect("reserve_routing_changed", Callable(self, "_on_reserve_routing_changed"))


func _update_camera(delta: float) -> void:
	# PilotViewCamera is parented to the vessel and follows its attitude directly.
	# A small speed-linked FOV shift adds motion without a costly post-process.
	if camera:
		var target_fov := 76.0 + clampf(speed / maximum_speed, 0.0, 1.0) * 3.0
		camera.fov = lerpf(camera.fov, target_fov, clampf(delta * 2.0, 0.0, 1.0))


func _update_telemetry() -> void:
	if station == null:
		return
	var heading_degrees := fposmod(rad_to_deg(flight_heading), 360.0)
	var compass := _compass_direction(heading_degrees)
	if instrument_anomaly_active and int(elapsed * 6.0) % 2 == 0:
		compass = "— —"
	var reserve_text := "CRITICAL" if fuel <= 12.0 else ("LOW" if fuel <= 30.0 else "STABLE")
	var lantern_text := "STRAINED" if lantern_output < 0.3 else ("BRIGHT" if lantern_output > 0.82 else "Stable")
	if instrument_anomaly_active:
		lantern_text = "SIGNAL LOST" if int(elapsed * 6.0) % 2 == 0 else "UNREADABLE"
	if fuel <= 0.0:
		reserve_text = "DEPLETED"
	station.call("update_telemetry", {
		"heading": compass,
		"altitude": "%d m" % roundi(840.0 + vessel.position.y * 10.0),
		"speed": "%d m/s" % roundi(speed),
		"fuel": "%d%% %s" % [roundi(fuel), reserve_text],
		"wind": "%s %d m/s · %s · DRIFT %s" % ["W" if wind_direction < 0.0 else "E", roundi(wind_strength * 18.0), weather_phase, "RIGHT" if lateral_drift_velocity > 0.035 else ("LEFT" if lateral_drift_velocity < -0.035 else "STABLE")],
		"lantern": lantern_text
	})



func _update_tutorial() -> void:
	if station == null:
		return
	if instrument_anomaly_active and tutorial_step >= 5:
		station.call("set_instruction", "INSTRUMENT FAULT — The compass and great-lantern readings are disagreeing. Keep the helm steady; the crew is checking the signal.")
		return
	if instrument_anomaly_seen and tutorial_step >= 5:
		station.call("set_instruction", "SIGNAL RESTORED — The readings have returned, but the route instruments briefly recorded a direction that was not on the chart.")
		return
	match tutorial_step:
		0:
			station.call("set_instruction", "DEPARTURE CHECK — Raise thrust above 50% to build forward speed.")
			if thrust >= 0.5:
				tutorial_step = 1
		1:
			station.call("set_instruction", "LIFT — Raise lift above 60% and let the lighthouse begin climbing.")
			if lift >= 0.6 and vessel.position.y > 0.35:
				tutorial_step = 2
		2:
			station.call("set_instruction", "STEERING — Turn gently to starboard, then bring the helm back to centre.")
			if steering > 0.25:
				saw_starboard_turn = true
			if saw_starboard_turn and absf(steering) < 0.08:
				tutorial_step = 3
		3:
			station.call("set_instruction", "STABILISATION — Switch it off briefly, then turn it back on.")
			if not stabilisation:
				saw_stabilisation_off = true
			if saw_stabilisation_off and stabilisation:
				drift_stability_time = 0.0
				tutorial_step = 4
		4:
			station.call("set_instruction", "CROSSWIND — Open SECONDARY SYSTEMS. Adjust ROTOR BALANCE until drift reads STABLE, then hold it there.")
			if drift_stability_time >= 1.5:
				tutorial_step = 5
		_:
			station.call("set_instruction", "FAMILIARISATION COMPLETE — The lighthouse is responding to your controls. Keep an eye on wind and reserve as the route continues.")


func _compass_direction(degrees: float) -> String:
	var directions := ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
	return directions[int(roundi(degrees / 45.0)) % directions.size()]


func _on_thrust_changed(value: float) -> void:
	thrust = clampf(value, 0.0, 1.0)


func _on_lift_changed(value: float) -> void:
	lift = clampf(value, 0.0, 1.0)


func _on_steering_changed(value: float) -> void:
	steering = clampf(value, -1.0, 1.0)


func _on_stabilisation_changed(enabled: bool) -> void:
	stabilisation = enabled


func _on_rotor_balance_changed(value: float) -> void:
	rotor_balance = clampf(value, -1.0, 1.0)


func _on_trim_changed(value: float) -> void:
	trim = clampf(value, -1.0, 1.0)


func _on_lantern_output_changed(value: float) -> void:
	lantern_output = clampf(value, 0.0, 1.0)


func _on_reserve_routing_changed(value: float) -> void:
	reserve_routing = clampf(value, 0.0, 1.0)

func _start_from_black() -> void:
	var layer := CanvasLayer.new()
	layer.name = "OpeningFade"
	layer.layer = 100
	add_child(layer)
	var cover := ColorRect.new()
	cover.name = "BlackOpeningFrame"
	cover.color = Color.BLACK
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(cover)
	var tween := create_tween()
	tween.tween_property(cover, "color:a", 0.0, 2.4)
	tween.tween_callback(layer.queue_free)
