extends SceneTree
# Headless smoke test that FAILS (exit code 1) on the things that produced the
# grey screen: no player, no current camera, player falling through terrain.
# Run: godot --headless --path . --script res://tools/headless_check.gd

func _initialize() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	var main := packed.instantiate()
	root.add_child(main)
	await process_frame
	var failures: Array[String] = []
	var player := main.get("player") as Node3D
	if player == null:
		failures.append("player is null")
	else:
		var start_y := player.global_position.y
		for i in range(180):
			await physics_frame
		var terrain_y: float = main.call("_terrain_height", player.global_position.x, player.global_position.z)
		print("player y=%.2f terrain y=%.2f on_floor=%s" % [player.global_position.y, terrain_y, str((player as CharacterBody3D).is_on_floor())])
		if player.global_position.y < terrain_y - 1.0:
			failures.append("player fell through terrain (start %.2f, now %.2f)" % [start_y, player.global_position.y])
		if not (player as CharacterBody3D).is_on_floor():
			failures.append("player is not on the floor after 3 s")
	var cam := root.get_viewport().get_camera_3d()
	if cam == null:
		failures.append("no current Camera3D")
	else:
		print("current camera: ", cam.get_path(), " at ", cam.global_position)
		if player and not player.is_ancestor_of(cam):
			failures.append("current camera is not the player camera: %s" % cam.get_path())
	var cams := 0
	for n in main.find_children("*", "Camera3D", true, false):
		cams += 1
	print("Camera3D count: ", cams)
	if failures.is_empty():
		print("HEADLESS CHECK: PASS")
		quit(0)
	else:
		for f in failures:
			printerr("HEADLESS CHECK FAIL: ", f)
		quit(1)
