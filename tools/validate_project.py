#!/usr/bin/env python3
"""Lightweight repository integrity checks; Godot remains the GDScript parser."""
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
errors = []

def require_file(relative: str, source: str) -> None:
    if not (ROOT / relative).is_file():
        errors.append(f"{source}: missing referenced file {relative}")

project = (ROOT / "project.godot").read_text(encoding="utf-8")
if 'config/name="The Last Eclipse"' not in project:
    errors.append("project.godot: application name must match The Last Eclipse")
main_scene = re.search(r'^run/main_scene="res://([^"]+)"', project, re.MULTILINE)
if not main_scene:
    errors.append("project.godot: run/main_scene is missing or malformed")
else:
    require_file(main_scene.group(1), "project.godot")

for script in (ROOT / "scripts").glob("*.gd"):
    content = script.read_text(encoding="utf-8")
    for path in re.findall(r'res://([A-Za-z0-9_./-]+)', content):
        require_file(path, str(script.relative_to(ROOT)))

for scene in (ROOT / "scenes").glob("*.tscn"):
    content = scene.read_text(encoding="utf-8")
    for path in re.findall(r'path="res://([^"]+)"', content):
        require_file(path, str(scene.relative_to(ROOT)))

# Guard mobile analogue movement against normalizing every touch to full speed.
player_controller = (ROOT / "scripts" / "player_controller.gd").read_text(encoding="utf-8")
if "var input_strength := clampf(input_vector.length(), 0.0, 1.0)" not in player_controller:
    errors.append("scripts/player_controller.gd: mobile input magnitude is not clamped and preserved")
if "direction = direction.normalized() * input_strength" not in player_controller:
    errors.append("scripts/player_controller.gd: movement heading does not preserve joystick strength")

# The Android HUD must provide a visible, fixed twin-stick controller rather than
# relying on an invisible right-side swipe region.
mobile_controls = (ROOT / "scripts" / "mobile_controls.gd").read_text(encoding="utf-8")
for required in [
    "func _left_stick_center() -> Vector2:",
    "func _right_stick_center() -> Vector2:",
    "var move_vector: Vector2 = Vector2.ZERO",
    "var look_vector: Vector2 = Vector2.ZERO",
    "func _update_move() -> void:",
    "func _update_look() -> void:",
    "var look_delta: Vector2 = Vector2.ZERO",
    "var _look_is_swipe: bool = false",
    "func consume_look_delta() -> Vector2:",
    "look_delta += event.relative",
    "func _draw_stick(center: Vector2, value: Vector2, active: bool, label: String) -> void:",
    '_draw_stick(_left_stick_center(), move_vector, _move_finger != -1, "MOVE")',
    '_draw_stick(_right_stick_center(), look_vector, _look_finger != -1 and not _look_is_swipe, "LOOK")',
]:
    if required not in mobile_controls:
        errors.append(f"scripts/mobile_controls.gd: missing twin-stick controller contract {required}")
if "var look := mobile_controls.look_vector" not in player_controller or "var look_rate := 2.8 * sensitivity_scale" not in player_controller or "mobile_controls.consume_look_delta()" not in player_controller:
    errors.append("scripts/player_controller.gd: camera is not driven by the right virtual stick")


# Load the main script once for the mobile-settings and camp wiring guards.
main_script = (ROOT / "scripts" / "main.gd").read_text(encoding="utf-8")

# Reunion camp staging must remain wired into the main scene.
if 'const REUNION_CAMP_SCRIPT := preload("res://scripts/reunion_camp.gd")' not in main_script:
    errors.append("scripts/main.gd: reunion camp script is not preloaded")
if "_build_reunion_camp()" not in main_script:
    errors.append("scripts/main.gd: reunion camp is not added to the forest scene")
if not (ROOT / "scripts" / "reunion_camp.gd").is_file():
    errors.append("scripts/reunion_camp.gd: missing reunion camp implementation")
else:
    camp_script = (ROOT / "scripts" / "reunion_camp.gd").read_text(encoding="utf-8")
    if "for i in range(5):" not in camp_script:
        errors.append("scripts/reunion_camp.gd: camp must stage five companions beside the player")
    if 'companion.call("update_motion", delta, Vector3.ZERO, 3.5, true)' not in camp_script:
        errors.append("scripts/reunion_camp.gd: companions must remain in the idle animation state")
    if "CampfireLight" not in camp_script:
        errors.append("scripts/reunion_camp.gd: campfire lighting is missing")
    if "Bedroll_" not in camp_script or "SupplyBundle_" not in camp_script:
        errors.append("scripts/reunion_camp.gd: camp resting supplies are missing")
    if "is_instance_valid(companion) and companion.visible" not in camp_script:
        errors.append("scripts/reunion_camp.gd: hidden companions should not receive idle updates")
    if "func reveal_companion(index: int) -> bool:" not in camp_script:
        errors.append("scripts/reunion_camp.gd: companion discovery reveal method is missing")
    if "companion.visible = false" not in camp_script:
        errors.append("scripts/reunion_camp.gd: companions should begin separated from camp")
    if "CampLantern" not in camp_script:
        errors.append("scripts/reunion_camp.gd: camp lantern is missing")
    if "CampfireRest" not in camp_script or "interactable" not in camp_script:
        errors.append("scripts/reunion_camp.gd: optional campfire interaction is missing")
if 'reunion_camp_memory = camp.get_node_or_null("CampfireRest")' not in main_script:
    errors.append("scripts/main.gd: campfire interaction is not connected to the forest scene")
if "_build_reunion_search()" not in main_script or "func _build_reunion_search() -> void:" not in main_script:
    errors.append("scripts/main.gd: separated crew discovery points are missing")
if "reunion_camp_memory.set" not in main_script:
    errors.append("scripts/main.gd: camp reflection is not updated after full reunion")
if "crew_progress_label = Label.new()" not in main_script or "CREW REUNITED  0/5" not in main_script:
    errors.append("scripts/main.gd: persistent crew reunion progress HUD is missing")
if 'crew_progress_label.text = "CREW REUNITED  %d/5" % count' not in main_script:
    errors.append("scripts/main.gd: crew reunion HUD does not update on discovery")
if 'target.has_meta("companion_index")' not in main_script:
    errors.append("scripts/main.gd: crew discovery interaction is not connected")
if "if target == reunion_camp_memory:" not in main_script:
    errors.append("scripts/main.gd: campfire interaction must not count as a story trace")

# Only explicitly tagged forest evidence points may advance the clue objective.
if 'clue.set_meta("story_trace", true)' not in main_script:
    errors.append("scripts/main.gd: authored clues must be explicitly tagged as story traces")
if 'if not target.has_meta("story_trace") or not bool(target.get_meta("story_trace")):' not in main_script:
    errors.append("scripts/main.gd: ordinary interactables must not advance the forest clue objective")

# Persisted camera sensitivity must reject non-finite values before clamping.
if "func _build_forest_trails() -> void:" not in main_script or "_build_forest_trails()" not in main_script:
    errors.append("scripts/main.gd: authored forest trail blockout is not connected")
if "func _is_near_forest_route(point: Vector2, clearance: float) -> bool:" not in main_script:
    errors.append("scripts/main.gd: procedural placement does not protect authored trail corridors")
if "_is_near_forest_route(point, 3.2)" not in main_script:
    errors.append("scripts/main.gd: tree placement is not excluded from trail corridors")
if "func _create_forest_terrain_mesh(material: StandardMaterial3D) -> ArrayMesh:" not in main_script or "ground_mesh.mesh = _create_forest_terrain_mesh(ground_material)" not in main_script:
    errors.append("scripts/main.gd: generated forest terrain mesh is not connected")
if "ground_mesh.mesh.create_trimesh_shape()" not in main_script:
    errors.append("scripts/main.gd: shaped forest terrain collision is missing")
if "func _build_forest_stream() -> void:" not in main_script or "_build_forest_stream()" not in main_script:
    errors.append("scripts/main.gd: western forest stream blockout is not connected")
if "func _build_stream_crossing() -> void:" not in main_script or "_build_stream_crossing()" not in main_script:
    errors.append("scripts/main.gd: walkable western stream crossing is not connected")
if "OldStoneStreamBridge" not in main_script or "BridgeWalkableCollision" not in main_script:
    errors.append("scripts/main.gd: stone bridge deck or player collision is missing")
if "BridgeRailCollision_" not in main_script or "rail_shape.size = rail_mesh.size" not in main_script:
    errors.append("scripts/main.gd: bridge side rails are missing player collision")
if "var bridge_y := _terrain_height(stream_center_x, -20.0) + 0.10" not in main_script:
    errors.append("scripts/main.gd: stream bridge deck elevation is not aligned to its bank approaches")
if "BridgeLanternPost_" not in main_script or "BridgeLanternGlow_" not in main_script or "lantern_glow_material.emission_enabled = true" not in main_script:
    errors.append("scripts/main.gd: warm bridge marker lanterns are missing")
if "BridgeStonePavers" not in main_script or "pavers.instance_count = 7" not in main_script or "paver_material.vertex_color_use_as_albedo = true" not in main_script:
    errors.append("scripts/main.gd: low-cost stone paver surface is missing from the bridge")
if "Vector2(-24.7, -20.0)" not in main_script or "route_index >= 6" not in main_script:
    errors.append("scripts/main.gd: western crossing trail is not connected to the authored route network")
if "var bank_normal := Vector2(delta.y, -delta.x).normalized()" not in main_script or '"StreamBank_%02d_%s"' not in main_script:
    errors.append("scripts/main.gd: western stream bank shoulders are missing")
if "var pieces := maxi(1, int(ceil(segment_length / 1.5)))" not in main_script or "var piece_start := start.lerp(finish, t0)" not in main_script:
    errors.append("scripts/main.gd: forest trail ribbons are not subdivided to follow terrain elevation")
if "Vector2(0.0, 41.0)" not in main_script or "2.0 if route_index >= 6 else 1.55" not in main_script:
    errors.append("scripts/main.gd: southbound forest exit trail is missing")

if "if is_finite(parsed_sensitivity):" not in main_script:
    errors.append("scripts/main.gd: saved camera sensitivity is not checked for finite values")
if "clampf(parsed_sensitivity, 0.001, 0.006)" not in main_script:
    errors.append("scripts/main.gd: saved camera sensitivity is not clamped to the supported range")

# The northern approach must exist as a separate, previewable authored-region greybox.
approach_script_path = ROOT / "scripts" / "northern_approach_preview.gd"
approach_scene_path = ROOT / "scenes" / "northern_approach_preview.tscn"
if not approach_script_path.is_file() or not approach_scene_path.is_file():
    errors.append("northern approach: preview script and scene must both exist")
else:
    approach_script = approach_script_path.read_text(encoding="utf-8")
    for required in [
        "func _build_terrain() -> void:",
        "func _build_road() -> void:",
        "func _build_roadside_hamlets() -> void:",
        "func _build_route_signpost() -> void:",
        "func _build_patrol_shelter() -> void:",
        "func _build_distant_gate() -> void:",
        "func _build_city_entry_block() -> void:",
        "func _build_city_district_expansion() -> void:",
        "func _build_public_well() -> void:",
        "func _build_registry_petition_chest() -> void:",
        "func _build_lanternwright_workbench() -> void:",
        "RegistryPetitionChest",
        "LanternwrightWorkbench",
        "func _build_street_lantern(x: float, z: float) -> void:",
        "func _build_district_noticeboard() -> void:",
        "Crown Registry",
        "Lanternwright Hall",
        "North Quarter Residence",
        "Mason's Residence",
        "NorthWardPublicWell",
        "CrownRoadLantern_",
        "NorthWardNoticeboard",
        "func _build_market_stall() -> void:",
        "func _build_citizen(origin: Vector3, title: String, spoken_text: String, clothing_color: Color) -> void:",
        "EdrathNorthernGateSilhouette",
        "mesh.create_trimesh_shape()",
    ]:
        if required not in approach_script:
            errors.append(f"northern approach: missing greybox feature {required}")
    approach_scene = approach_scene_path.read_text(encoding="utf-8")
    if "embedded_region" not in approach_script or "z_start := -54.0" not in approach_script:
        errors.append("northern approach: embedded terrain must begin beyond the forest edge")
    if 'const INTERACTABLE_SCRIPT := preload("res://scripts/interactable.gd")' not in approach_script or 'shelter.set("display_name", "Northern Road Patrol Noticeboard")' not in approach_script or 'shelter.add_to_group("interactables")' not in approach_script:
        errors.append("northern approach: patrol noticeboard is not registered as an inspectable clue")
    if "old western track is closed by order of the Crown" not in approach_script or "do not follow anyone who calls from the fields" not in approach_script:
        errors.append("northern approach: patrol noticeboard lore text is incomplete")
    if 'signpost.set("display_name", "Edrath Road Sign")' not in approach_script or 'signpost.add_to_group("interactables")' not in approach_script or "KEEP TO THE LANTERNS" not in approach_script:
        errors.append("northern approach: physical route signpost is not registered or its warning is missing")
    if "var z_end := 235.0" not in approach_script or "Vector2(0.0, 220.0)" not in approach_script:
        errors.append("Edrath district: road and terrain must continue through the expanded north ward")
    if "_build_city_district_expansion()" not in approach_script or "WellCollisionBody" not in approach_script or "LanternPostCollision" not in approach_script or "NoticeboardCollision" not in approach_script or "PetitionChestCollision" not in approach_script or "WorkbenchCollision" not in approach_script:
        errors.append("Edrath district: civic landmarks, work props and solid obstacle collision must be connected")
    if 'chest.add_to_group("interactables")' not in approach_script or 'bench.add_to_group("interactables")' not in approach_script or 'chest.set("description",' not in approach_script or 'bench.set("description",' not in approach_script:
        errors.append("Edrath district: registry and lanternwright fixtures must use the shared inspection system")
    if 'gate, "GateWallLeft"' not in approach_script or 'gate, "GateWallRight"' not in approach_script or 'gate, "GateWall"' in approach_script:
        errors.append("Edrath entry: northern gate must retain an open central passage")
    for required_citizen in ["North Gate Guard", "Market Seller", "Workshop Hand", "NorthGateMarketStall"]:
        if required_citizen not in approach_script:
            errors.append(f"Edrath entry: missing inhabited-street element {required_citizen}")
    if 'citizen.add_to_group("interactables")' not in approach_script or 'citizen.set("description", spoken_text)' not in approach_script:
        errors.append("Edrath entry: citizen placeholders must use the shared inspection system")
    if 'house.set("display_name", label)' not in approach_script or 'house.set("description", _house_description(label))' not in approach_script or 'house.add_to_group("interactables")' not in approach_script:
        errors.append("Edrath buildings: building shells must be inspectable through the shared interaction system")
    for facade_feature in ["func _house_description(label: String) -> String:", '"RoofRidge"', '"DoorFrame"', '"EntryStepCollision"', '"ChimneyCollision"', '"BuildingNameplate"']:
        if facade_feature not in approach_script:
            errors.append(f"Edrath buildings: missing facade/interaction feature {facade_feature}")
    for required_collision in [
        "func _add_box_collision(parent: Node3D, body_name: String, local_position: Vector3, dimensions: Vector3) -> void:",
        '_add_box_collision(house, "HouseCollision"',
        '_add_box_collision(stall, "CounterCollision"',
        '_add_box_collision(gate, "GateLintelCollision"',
        'collision_body.name = "CitizenCollisionBody"',
        'collision.name = "CitizenCollision"',
    ]:
        if required_collision not in approach_script:
            errors.append(f"Edrath entry: missing street collision feature {required_collision}")
    if 'path="res://scripts/northern_approach_preview.gd"' not in approach_scene:
        errors.append("northern approach: preview scene is not connected to its script")

main_script = (ROOT / "scripts" / "main.gd").read_text(encoding="utf-8")
for required in [
    'preload("res://scenes/northern_approach_preview.tscn")',
    "func _integrate_northern_approach() -> void:",
    'approach.set_meta("embedded_region", true)',
    "approach.position = Vector3(0.0, 0.0, 100.0)",
    "_integrate_northern_approach()",
]:
    if required not in main_script:
        errors.append(f"northern approach: main scene integration missing {required}")

# The flying lighthouse must remain a reusable, previewable scene with its defining silhouette.
lighthouse_script_path = ROOT / "scripts" / "flying_lighthouse.gd"
lighthouse_scene_path = ROOT / "scenes" / "flying_lighthouse.tscn"
lighthouse_preview_path = ROOT / "scenes" / "flying_lighthouse_preview.tscn"
if not lighthouse_script_path.is_file() or not lighthouse_scene_path.is_file() or not lighthouse_preview_path.is_file():
    errors.append("flying lighthouse: reusable scene, script and preview scene must all exist")
else:
    lighthouse_script = lighthouse_script_path.read_text(encoding="utf-8")
    for required in ["func _build_rotor(", "FlightRotor_%02d", "GreatLanternGlow", "func _build_glider_boat(", "range(6)", "rotor_nodes"]:
        if required not in lighthouse_script:
            errors.append(f"scripts/flying_lighthouse.gd: missing defining vessel feature {required}")
    preview_script = (ROOT / "scripts" / "flying_lighthouse_preview.gd").read_text(encoding="utf-8")
    if 'preload("res://scenes/flying_lighthouse.tscn")' not in preview_script or "camera.current = true" not in preview_script:
        errors.append("scripts/flying_lighthouse_preview.gd: standalone preview does not instantiate the vessel and activate its camera")

# The pilot station is a reusable UI prototype with explicit primary/secondary control signals.
pilot_script_path = ROOT / "scripts" / "pilot_station.gd"
pilot_scene_path = ROOT / "scenes" / "pilot_station.tscn"
pilot_preview_path = ROOT / "scenes" / "pilot_station_preview.tscn"
if not pilot_script_path.is_file() or not pilot_scene_path.is_file() or not pilot_preview_path.is_file():
    errors.append("pilot station: reusable script, scene and preview scene must all exist")
else:
    pilot_script = pilot_script_path.read_text(encoding="utf-8")
    for required in [
        "signal thrust_changed(value: float)",
        "signal lift_changed(value: float)",
        "signal steering_changed(value: float)",
        "signal stabilisation_changed(enabled: bool)",
        "signal rotor_balance_changed(value: float)",
        "signal trim_changed(value: float)",
        "signal lantern_output_changed(value: float)",
        "signal reserve_routing_changed(value: float)",
        '"PRIMARY FLIGHT CONTROLS"',
        '"SECONDARY SYSTEMS"',
        "func update_telemetry(values: Dictionary) -> void:",
        "func set_instruction(value: String) -> void:",
    ]:
        if required not in pilot_script:
            errors.append(f"scripts/pilot_station.gd: missing pilot-station contract {required}")
    pilot_preview = pilot_preview_path.read_text(encoding="utf-8")
    if 'path="res://scenes/pilot_station.tscn"' not in pilot_preview:
        errors.append("scenes/pilot_station_preview.tscn: reusable pilot station scene is not instanced")

# The opening-flight prototype must connect the vessel, pilot station and live telemetry.
flight_script_path = ROOT / "scripts" / "opening_flight_controller.gd"
flight_scene_path = ROOT / "scenes" / "opening_flight_prototype.tscn"
if not flight_script_path.is_file() or not flight_scene_path.is_file():
    errors.append("opening flight: controller script and prototype scene must exist")
else:
    flight_script = flight_script_path.read_text(encoding="utf-8")
    for required in [
        'preload("res://scenes/flying_lighthouse.tscn")',
        'preload("res://scenes/pilot_station.tscn")',
        "func _physics_process(delta: float) -> void:",
        "func _update_telemetry() -> void:",
        "func _update_tutorial() -> void:",
        "saw_starboard_turn",
        "saw_stabilisation_off",
        "func _on_thrust_changed(value: float) -> void:",
        "func _on_lift_changed(value: float) -> void:",
        "func _on_steering_changed(value: float) -> void:",
        "fuel_burn_per_second",
        "lateral_drift_velocity",
        "drift_stability_time",
        "drift_stability_time = 0.0",
        "crosswind_force = wind_strength * wind_direction * 1.35 - rotor_balance * 0.75",
        "_build_cloud_layers",
        "DistantCloudBand_%02d",
        "func _update_weather(delta: float) -> void:",
        "func _update_instrument_anomaly(delta: float) -> void:",
        '"WIND RISING"',
        '"SQUALL"',
        '"AFTERSTORM"',
        "instrument_anomaly_active",
        '"SIGNAL LOST"',
        '"INSTRUMENT FAULT — The compass and great-lantern readings are disagreeing.',
        "cloud_material.albedo_color = Color(0.055, 0.085, 0.15).lerp",
        "CROSSWIND — Open SECONDARY SYSTEMS",
        "DRIFT %s",
        "station.call(\"update_telemetry\""
    ]:
        if required not in flight_script:
            errors.append(f"scripts/opening_flight_controller.gd: missing flight integration contract {required}")
    if 'path="res://scripts/opening_flight_controller.gd"' not in flight_scene_path.read_text(encoding="utf-8"):
        errors.append("scenes/opening_flight_prototype.tscn: flight controller is not attached")

# Session cleanup must clear transient readiness and per-peer chat throttles.
session_script_path = ROOT / "scripts" / "network_session.gd"
if not session_script_path.is_file():
    errors.append("network session: scripts/network_session.gd is missing")
else:
    session_script = session_script_path.read_text(encoding="utf-8")
    for required in [
        "_chat_last_sent_msec.clear()",
        "_chat_last_sent_msec.erase(peer_id)",
        "ready_players.clear()",
        "lobby_changed.emit(players.duplicate(true))",
    ]:
        if required not in session_script:
            errors.append(f"scripts/network_session.gd: missing session cleanup contract {required}")
    reset_start = session_script.find("func _reset_after_connection_error")
    reset_end = session_script.find("\nfunc _broadcast_roster", reset_start)
    reset_body = session_script[reset_start:reset_end] if reset_start >= 0 and reset_end > reset_start else ""
    if "ready_players.clear()" not in reset_body or "_chat_last_sent_msec.clear()" not in reset_body:
        errors.append("scripts/network_session.gd: connection failure must clear readiness and chat throttle state")

# Validate local Markdown links and reject accidental escaped line breaks.
for markdown in [ROOT / "README.md", *((ROOT / "docs").glob("*.md"))]:
    content = markdown.read_text(encoding="utf-8")
    relative_markdown = markdown.relative_to(ROOT)
    if r"\n" in content:
        errors.append(f"{relative_markdown}: contains a literal escaped newline; use a real line break")
    for target in re.findall(r"\[[^\]]*\]\(([^)]+)\)", content):
        target = target.strip().split("#", 1)[0]
        if not target or target.startswith(("https://", "http://", "mailto:")):
            continue
        if target.startswith("<") and target.endswith(">"):
            target = target[1:-1]
        linked_path = (markdown.parent / target).resolve()
        if not linked_path.exists():
            errors.append(f"{relative_markdown}: broken local Markdown link {target}")

# Private session lobby controls must remain connected to the session manager.
if "func _build_network_panel(layer: CanvasLayer) -> void:" not in main_script:
    errors.append("scripts/main.gd: private session panel builder is missing")
if "NetworkSession.session_state_changed.connect(_on_network_state_changed)" not in main_script:
    errors.append("scripts/main.gd: network status signal is not connected")
if "HOST PRIVATE SESSION" not in main_script or "JOIN SESSION" not in main_script:
    errors.append("scripts/main.gd: host/join lobby actions are missing")

network_script = (ROOT / "scripts" / "network_session.gd").read_text(encoding="utf-8")

# Private crew text chat must use the existing host-authoritative session.
if "signal chat_message_received(peer_id: int, player_name: String, message: String)" not in network_script:
    errors.append("scripts/network_session.gd: crew chat message signal is missing")
if "func send_chat_message(message: String) -> bool:" not in network_script:
    errors.append("scripts/network_session.gd: crew chat sender is missing")
if "func _submit_chat_message(message: String) -> void:" not in network_script:
    errors.append("scripts/network_session.gd: client-to-host chat RPC is missing")
if "func _receive_chat_message(peer_id: int, sender_name: String, message: String) -> void:" not in network_script:
    errors.append("scripts/network_session.gd: host-to-client chat relay is missing")
if 'cleaned = cleaned.substr(0, 180)' not in network_script:
    errors.append("scripts/network_session.gd: chat message length bound is missing")
if "NetworkSession.chat_message_received.connect(_on_network_chat_message_received)" not in main_script:
    errors.append("scripts/main.gd: crew chat signal is not connected")
if 'chat_heading.text = "CREW TEXT CHAT"' not in main_script or "chat_send_button.pressed.connect(_on_network_chat_send_pressed)" not in main_script:
    errors.append("scripts/main.gd: crew chat UI controls are missing")
if "func _on_network_chat_message_received(_peer_id: int, player_name: String, message: String) -> void:" not in main_script:
    errors.append("scripts/main.gd: crew chat transcript handler is missing")

# Multiplayer session foundation must remain registered and bounded to six players.
network_script = (ROOT / "scripts" / "network_session.gd").read_text(encoding="utf-8")
if 'NetworkSession="*res://scripts/network_session.gd"' not in project:
    errors.append("project.godot: NetworkSession autoload is missing")
if "signal transform_received(peer_id: int, world_position: Vector3, yaw: float)" not in network_script:
    errors.append("scripts/network_session.gd: replicated player transform signal is missing")
if "func send_player_transform(world_position: Vector3, yaw: float) -> void:" not in network_script:
    errors.append("scripts/network_session.gd: local player transform sender is missing")
if "func _submit_player_transform(world_position: Vector3, yaw: float) -> void:" not in network_script:
    errors.append("scripts/network_session.gd: host transform receiver is missing")
if "func _relay_player_transform(peer_id: int, world_position: Vector3, yaw: float) -> void:" not in network_script:
    errors.append("scripts/network_session.gd: host transform relay is missing")
if "func _sync_remote_player_roster(roster: Dictionary) -> void:" not in main_script or "func _create_remote_player(peer_id: int, display_name: String) -> void:" not in main_script:
    errors.append("scripts/main.gd: remote player presence proxies are missing")
if "func _on_remote_transform_received(peer_id: int, world_position: Vector3, yaw: float) -> void:" not in main_script:
    errors.append("scripts/main.gd: remote player transform handler is missing")

if "const MAX_PLAYERS: int = 6" not in network_script:
    errors.append("scripts/network_session.gd: private session limit must remain six")
if "candidate.create_server(port, MAX_PLAYERS - 1)" not in network_script:
    errors.append("scripts/network_session.gd: host must reserve five remote slots")
if '@rpc("any_peer", "call_remote", "reliable")' not in network_script:
    errors.append("scripts/network_session.gd: client join registration RPC is missing")



# The six expedition loadouts must remain distinct and every member must carry
# a whisper-link communicator. The current UI is a read-only roster preview.
loadout_path = ROOT / "scripts" / "crew_loadouts.gd"
if not loadout_path.is_file():
    errors.append("scripts/crew_loadouts.gd: missing six-member inventory registry")
else:
    loadouts = loadout_path.read_text(encoding="utf-8")
    if loadouts.count('"id":') != 6:
        errors.append("scripts/crew_loadouts.gd: exactly six crew profiles are required")
    if loadouts.count('"name": "Whisper-link communicator"') != 6:
        errors.append("scripts/crew_loadouts.gd: every crew profile must include its own communicator")
    if "static func get_profile(index: int) -> Dictionary:" not in loadouts:
        errors.append("scripts/crew_loadouts.gd: indexed crew profile lookup is missing")

if "func _build_inventory_panel(layer: CanvasLayer) -> void:" not in main_script:
    errors.append("scripts/main.gd: crew inventory panel is missing")
if "func _toggle_inventory_panel() -> void:" not in main_script:
    errors.append("scripts/main.gd: inventory panel toggle is missing")
if 'preload("res://scripts/crew_loadouts.gd")' not in main_script:
    errors.append("scripts/main.gd: crew loadout registry is not connected")
if 'get_node_or_null("CrewBarbecue")' not in main_script:
    errors.append("scripts/main.gd: barbecue interaction is not connected")
if 'barbecue_memory.set("interaction_enabled", true)' not in main_script:
    errors.append("scripts/main.gd: barbecue must unlock after the full crew reunites")

camp_script_path = ROOT / "scripts" / "reunion_camp.gd"
if camp_script_path.is_file():
    camp_script = camp_script_path.read_text(encoding="utf-8")
    if "func _build_barbecue() -> void:" not in camp_script or '"CrewBarbecue"' not in camp_script:
        errors.append("scripts/reunion_camp.gd: reunion barbecue and interaction are missing")

presentation_path = ROOT / "scripts" / "player_presentation.gd"
if presentation_path.is_file():
    presentation_script = presentation_path.read_text(encoding="utf-8")
    if '"FieldCommunicator"' not in presentation_script or '"CommunicatorIndicator"' not in presentation_script:
        errors.append("scripts/player_presentation.gd: visible crew communicator prop is missing")


# The Researcher's plate camera records a first piece of crew evidence in the
# underground chamber. Evidence is shown in a lightweight in-game journal.
if 'inspect_button.text = "A"' not in main_script or 'view_mode_button.text = "B"' not in main_script or 'inventory_button.text = "X"' not in main_script or 'evidence_button.text = "Y"' not in main_script:
    errors.append("scripts/main.gd: A/B/X/Y virtual face-button actions are not mapped")
if "Vector2(width - 338.0, height - 126.0)" not in main_script or "Vector2(width - 276.0, height - 188.0)" not in main_script or "Vector2(width - 400.0, height - 188.0)" not in main_script or "Vector2(width - 338.0, height - 250.0)" not in main_script:
    errors.append("scripts/main.gd: virtual ABXY button diamond layout is incomplete")
if "virtual A/B/X/Y face-button diamond" not in mobile_controls:
    errors.append("scripts/mobile_controls.gd: face-button touch targets are not excluded from stick capture")
if 'func _toggle_view_mode() -> void:' not in main_script or 'view_mode_button.text = "B"' not in main_script:
    errors.append("scripts/main.gd: B face-button label must remain stable after switching views")
if "func _style_face_button(button: Button, accent: Color) -> void:" not in main_script or "normal.corner_radius_top_left = 28" not in main_script:
    errors.append("scripts/main.gd: ABXY controls are missing the circular gamepad button styling")
if 'help_label.text = "L STICK / WASD: MOVE   •   R STICK / SWIPE / MOUSE: LOOK"' not in main_script:
    errors.append("scripts/main.gd: controller movement and camera hints are missing")

if "func _build_evidence_panel(layer: CanvasLayer) -> void:" not in main_script:
    errors.append("scripts/main.gd: crew evidence panel is missing")
if "func _record_evidence(title: String, description: String) -> void:" not in main_script:
    errors.append("scripts/main.gd: evidence recording function is missing")
if 'Plate 01 — The Sixfold Inscription' not in main_script:
    errors.append("scripts/main.gd: first camera evidence entry is missing")
if "func _toggle_evidence_panel() -> void:" not in main_script:
    errors.append("scripts/main.gd: evidence journal toggle is missing")
if "evidence_button.visible = true" not in main_script:
    errors.append("scripts/main.gd: evidence button does not unlock after discovery")

# Blender asset generator must remain syntactically valid without importing bpy.
blender_generator_path = ROOT / "tools" / "blender" / "generate_edrath_kit.py"
if not blender_generator_path.is_file():
    errors.append("Blender pipeline: Edrath asset generator is missing")
else:
    blender_generator = blender_generator_path.read_text(encoding="utf-8")
    for required in [
        "def build_registry_module(mats):",
        "def build_petition_chest(mats):",
        "def build_lanternwright_bench(mats):",
        'export_format="GLB"',
        "assets/generated/edrath_north_ward_kit.glb",
    ]:
        if required not in blender_generator:
            errors.append(f"Blender pipeline: generator missing {required}")
    try:
        compile(blender_generator, str(blender_generator_path), "exec")
    except SyntaxError as exc:
        errors.append(f"Blender pipeline: generator has Python syntax error at line {exc.lineno}: {exc.msg}")

# Android private-test export must stay reproducible and ARM64-only for the
# Samsung Galaxy A04s. Signing credentials are injected by CI, never committed.
android_preset_path = ROOT / "export_presets.cfg"
android_workflow_path = ROOT / ".github" / "workflows" / "android-debug-export.yml"
if not android_preset_path.is_file():
    errors.append("Android export: export_presets.cfg is missing")
else:
    android_preset = android_preset_path.read_text(encoding="utf-8")
    for required in [
        'name="Android"',
        'platform="Android"',
        'package/unique_name="com.zecarxus.thelasteclipse"',
        'architectures/arm64-v8a=true',
        'permissions/internet=true',
        'gradle_build/use_gradle_build=false',
    ]:
        if required not in android_preset:
            errors.append(f"Android export: preset missing {required}")
    if "keystore/" in android_preset or "password" in android_preset.lower():
        errors.append("Android export: signing credentials must not be committed in export_presets.cfg")
if not android_workflow_path.is_file():
    errors.append("Android export: dedicated debug APK workflow is missing")
else:
    android_workflow = android_workflow_path.read_text(encoding="utf-8")
    for required in [
        "workflow_dispatch:",
        "GODOT_VERSION: 4.4.1",
        '"ndk;23.2.8568313"',
        '"cmake;3.10.2.4988404"',
        "Godot_v",
        "android_debug.apk",
        '--export-debug "Android"',
        "lib/arm64-v8a/",
        "actions/upload-artifact@v4",
    ]:
        if required not in android_workflow:
            errors.append(f"Android export: workflow missing {required}")

# New owner-approved launch flow: menu -> ready lobby -> host-synchronised flight.
for required_path in [
    "scenes/main_menu.tscn",
    "scripts/main_menu.gd",
    "scenes/crew_lobby.tscn",
    "scripts/crew_lobby.gd",
]:
    require_file(required_path, "opening flow")
menu_script = (ROOT / "scripts" / "main_menu.gd").read_text(encoding="utf-8")
lobby_script = (ROOT / "scripts" / "crew_lobby.gd").read_text(encoding="utf-8")
if 'run/main_scene="res://scenes/main_menu.tscn"' not in project:
    errors.append("project.godot: launch scene must be the private crew main menu")
if 'NetworkSession.create_host(' not in menu_script or 'NetworkSession.join_session(' not in menu_script:
    errors.append("main menu: host and join actions must use NetworkSession")
if 'NetworkSession.set_local_ready(' not in lobby_script or 'NetworkSession.request_start_game()' not in lobby_script:
    errors.append("crew lobby: Ready and host Play must use NetworkSession")
if 'NetworkSession.game_start_requested.connect(_start_flight)' not in lobby_script or 'res://scenes/opening_flight_prototype.tscn' not in lobby_script:
    errors.append("crew lobby: synchronized start must route peers to the opening flight")
if "func everyone_ready() -> bool:" not in network_script or "func request_start_game() -> bool:" not in network_script:
    errors.append("network session: host launch must be gated by the ready state of every connected player")
if 'signal lobby_changed(players: Dictionary)' not in network_script or 'signal game_start_requested' not in network_script:
    errors.append("network session: lobby state and synchronized game-start signals are missing")
if 'view_mode_button.visible = false' not in main_script:
    errors.append("forest HUD: third-person view toggle must be hidden for FPP-only design")
if 'var is_first_person: bool = true' not in player_controller or 'func set_first_person(_enabled: bool) -> void:' not in player_controller:
    errors.append("player controller: first-person-only camera policy is not enforced")
understory_source = main_script
for required in [
    "func _build_forest_understory() -> void:",
    "func _sample_understory_point(rng: RandomNumberGenerator) -> Vector2:",
    "func _create_understory_fern_mesh() -> ArrayMesh:",
    "ForestUnderstoryFerns",
    "ForestUnderstoryStones",
    "fern_multimesh.instance_count = 96",
    "stone_multimesh.instance_count = 72",
    "_is_near_forest_route(point, 2.65)",
    "absf(point.x - stream_x) < 2.1",
]:
    if required not in understory_source:
        errors.append(f"forest understory: missing batched-dressing contract {required}")
if "_build_forest_understory()" not in understory_source:
    errors.append("forest understory: batched dressing is not connected to environment construction")

lighthouse_source = (ROOT / "scripts" / "flying_lighthouse.gd").read_text(encoding="utf-8")
for required in [
    "func _add_torus(",
    "func _add_child_sphere(",
    "DeckPerimeterRail",
    "LanternGalleryRail",
    "TowerButtress_",
    "RotorArm_",
    "CarvedGliderHull",
    "RaisedBow",
    "WingRib_",
]:
    if required not in lighthouse_source:
        errors.append(f"flying lighthouse: missing art-pass feature {required}")
if "low-poly flying lighthouse blockout" in lighthouse_source:
    errors.append("flying lighthouse: source still labels the vessel as a low-poly blockout")

flight_source = flight_script_path.read_text(encoding="utf-8")
if "func _start_from_black() -> void:" not in flight_source:
    errors.append("opening flight: black-to-flight opening fade is missing")
if 'camera.name = "PilotViewCamera"' not in flight_source or "vessel.add_child(camera)" not in flight_source:
    errors.append("opening flight: camera must use the first-person pilot viewpoint attached to the vessel")

if errors:
    print("Repository integrity checks failed:")
    for error in errors:
        print(f" - {error}")
    sys.exit(1)

print("Repository integrity checks passed.")

