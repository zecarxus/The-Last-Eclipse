extends SceneTree
## Numerical acceptance probe for the authored forest height field.
## This validates the sampled profile and landmarks, not visual appearance or
## actual character traversal on a device.

const MAIN_SCENE := preload("res://scenes/main.tscn")
const SAMPLE_STEP := 0.25
const MAX_ACCEPTED_SLOPE_DEGREES := 28.0

func _initialize() -> void:
	call_deferred("_run_probe")

func _run_probe() -> void:
	var scene := MAIN_SCENE.instantiate()
	root.add_child(scene)
	await process_frame

	var min_height := INF
	var max_height := -INF
	var max_slope_degrees := 0.0
	var sample_count := 0
	for z_index in range(361):
		var z := -45.0 + float(z_index) * SAMPLE_STEP
		for x_index in range(361):
			var x := -45.0 + float(x_index) * SAMPLE_STEP
			var height := float(scene.call("_terrain_height", x, z))
			var dx := (float(scene.call("_terrain_height", x + SAMPLE_STEP, z)) - float(scene.call("_terrain_height", x - SAMPLE_STEP, z))) / (2.0 * SAMPLE_STEP)
			var dz := (float(scene.call("_terrain_height", x, z + SAMPLE_STEP)) - float(scene.call("_terrain_height", x, z - SAMPLE_STEP))) / (2.0 * SAMPLE_STEP)
			var slope_degrees := rad_to_deg(atan(Vector2(dx, dz).length()))
			min_height = minf(min_height, height)
			max_height = maxf(max_height, height)
			max_slope_degrees = maxf(max_slope_degrees, slope_degrees)
			sample_count += 1

	print("FOREST_TERRAIN_PROBE samples=%d step=%.2fm min_y=%.3fm max_y=%.3fm max_slope=%.2fdeg" % [sample_count, SAMPLE_STEP, min_height, max_height, max_slope_degrees])
	var landmarks := {
		"camp": Vector2(0.0, 0.6),
		"watchtower": Vector2(0.0, -12.0),
		"stairwell": Vector2(4.5, -16.0),
		"stream_crossing": Vector2(-24.7, -20.0),
		"caravan": Vector2(-5.5, -28.0),
		"north_ridge": Vector2(2.0, -15.0),
		"western_shelf": Vector2(-28.0, -18.0)
	}
	for landmark_name in landmarks:
		var point: Vector2 = landmarks[landmark_name]
		var y := float(scene.call("_terrain_height", point.x, point.y))
		print("FOREST_LANDMARK %s x=%.2f z=%.2f y=%.3f" % [landmark_name, point.x, point.y, y])

	if max_slope_degrees > MAX_ACCEPTED_SLOPE_DEGREES:
		push_error("Forest terrain exceeds %.1f degree slope gate (measured %.2f)." % [MAX_ACCEPTED_SLOPE_DEGREES, max_slope_degrees])
	quit(1 if max_slope_degrees > MAX_ACCEPTED_SLOPE_DEGREES else 0)
