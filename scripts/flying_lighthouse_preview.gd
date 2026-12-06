extends Node3D
## Standalone editor/runtime preview for the reusable flying-lighthouse blockout.

const LIGHTHOUSE_SCENE: PackedScene = preload("res://scenes/flying_lighthouse.tscn")


func _ready() -> void:
	var vessel := LIGHTHOUSE_SCENE.instantiate()
	vessel.name = "FlyingLighthouse"
	add_child(vessel)

	var camera := Camera3D.new()
	camera.name = "PreviewCamera"
	camera.position = Vector3(19.0, 11.5, 23.0)
	camera.fov = 48.0
	camera.far = 140.0
	add_child(camera)
	camera.look_at(Vector3(0.0, 1.3, 0.0), Vector3.UP)
	camera.current = true

	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.background_color = Color(0.012, 0.02, 0.065)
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
	moonlight.name = "CoolMoonlight"
	moonlight.rotation_degrees = Vector3(-38.0, -28.0, 0.0)
	moonlight.light_color = Color(0.48, 0.62, 1.0)
	moonlight.light_energy = 1.15
	moonlight.shadow_enabled = true
	add_child(moonlight)
