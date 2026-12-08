extends Control
const FLIGHT := "res://scenes/opening_flight_prototype.tscn"
var roster: Label
var status: Label
var ready_button: Button
var launch_button: Button
var invite: Label
var is_ready := false

func _ready() -> void:
	_build()
	NetworkSession.roster_changed.connect(_refresh)
	NetworkSession.lobby_changed.connect(_refresh)
	NetworkSession.session_state_changed.connect(_on_state)
	NetworkSession.game_start_requested.connect(_start_flight)
	_refresh(NetworkSession.players)

func _build() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.012, 0.022, 0.052)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(500, 470)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	panel.add_child(box)
	var title := Label.new()
	title.text = "EXPEDITION LOBBY"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	box.add_child(title)
	invite = Label.new()
	invite.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(invite)
	roster = Label.new()
	roster.custom_minimum_size.y = 190
	roster.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(roster)
	status = Label.new()
	status.text = "Waiting for the crew."
	box.add_child(status)
	ready_button = Button.new()
	ready_button.text = "READY"
	ready_button.custom_minimum_size.y = 52
	ready_button.pressed.connect(_toggle_ready)
	box.add_child(ready_button)
	launch_button = Button.new()
	launch_button.text = "PLAY — BEGIN EXPEDITION"
	launch_button.custom_minimum_size.y = 58
	launch_button.pressed.connect(_host_start)
	box.add_child(launch_button)
	var leave := Button.new()
	leave.text = "LEAVE CREW"
	leave.pressed.connect(_leave)
	box.add_child(leave)

func _toggle_ready() -> void:
	is_ready = not is_ready
	NetworkSession.set_local_ready(is_ready)
	ready_button.text = "CANCEL READY" if is_ready else "READY"
	_refresh(NetworkSession.players)

func _host_start() -> void:
	if not NetworkSession.request_start_game():
		status.text = "Everyone must be connected and ready before launch."

func _refresh(_players: Dictionary) -> void:
	if not is_instance_valid(roster):
		return
	var lines: Array[String] = []
	for key in NetworkSession.players.keys():
		var peer_id := int(key)
		var player_name := str(NetworkSession.players[peer_id])
		var ready := bool(NetworkSession.ready_players.get(peer_id, false))
		lines.append("%s  /  %s" % [player_name, "READY" if ready else "NOT READY"])
	lines.sort()
	roster.text = "CREW  %d / %d\n\n%s" % [NetworkSession.players.size(), NetworkSession.MAX_PLAYERS, "\n".join(lines)]
	var local_addresses := PackedStringArray()
	if NetworkSession.is_host():
		for address in IP.get_local_addresses():
			if address.contains(".") and not address.begins_with("127."):
				local_addresses.append(address)
	invite.text = "INVITE ADDRESS (same Wi-Fi): %s:%d" % [local_addresses[0] if not local_addresses.is_empty() else "unavailable", NetworkSession.DEFAULT_PORT] if NetworkSession.is_host() else "Connected to the expedition owner."
	launch_button.visible = NetworkSession.is_host()
	launch_button.disabled = not NetworkSession.everyone_ready()

func _on_state(state_name: String, detail: String) -> void:
	if is_instance_valid(status):
		status.text = detail
	if state_name == "offline" and is_inside_tree():
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _start_flight() -> void:
	get_tree().change_scene_to_file(FLIGHT)

func _leave() -> void:
	NetworkSession.leave_session()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
