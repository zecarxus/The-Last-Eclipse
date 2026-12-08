extends Control
const LOBBY := "res://scenes/crew_lobby.tscn"
var name_input: LineEdit
var address_input: LineEdit
var status_label: Label
var joining := false

func _ready() -> void:
	_build()
	NetworkSession.session_state_changed.connect(_on_state)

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
	panel.custom_minimum_size = Vector2(420, 480)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	var title := Label.new()
	title.text = "THE LAST ECLIPSE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	box.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "PRIVATE EXPEDITION  /  SIX PLACES"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(subtitle)
	name_input = LineEdit.new()
	name_input.placeholder_text = "Your crew name"
	name_input.max_length = 20
	name_input.text = NetworkSession.local_player_name
	box.add_child(name_input)
	var host := Button.new()
	host.text = "CREATE PRIVATE CREW"
	host.custom_minimum_size.y = 54
	host.pressed.connect(_host)
	box.add_child(host)
	box.add_child(HSeparator.new())
	var join_title := Label.new()
	join_title.text = "JOIN AN EXISTING CREW"
	box.add_child(join_title)
	address_input = LineEdit.new()
	address_input.placeholder_text = "Host IP address (current build: same Wi-Fi)"
	box.add_child(address_input)
	var join := Button.new()
	join.text = "JOIN CREW"
	join.custom_minimum_size.y = 48
	join.pressed.connect(_join)
	box.add_child(join)
	status_label = Label.new()
	status_label.text = "Share the host address with invited players. Internet relay is not configured yet."
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(status_label)
	var footer := Label.new()
	footer.text = "FIRST-PERSON CO-OP  /  2–6 PLAYERS"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(footer)

func _host() -> void:
	var result: Error = NetworkSession.create_host(NetworkSession.DEFAULT_PORT, name_input.text)
	if result == OK:
		get_tree().change_scene_to_file(LOBBY)
	else:
		status_label.text = "Could not create crew (error %d)." % result

func _join() -> void:
	var address := address_input.text.strip_edges()
	if address.is_empty():
		status_label.text = "Enter the host address first."
		return
	var result: Error = NetworkSession.join_session(address, NetworkSession.DEFAULT_PORT, name_input.text)
	if result == OK:
		joining = true
		status_label.text = "Connecting to the crew..."
	else:
		status_label.text = "Could not connect (error %d)." % result

func _on_state(state_name: String, detail: String) -> void:
	if state_name == "connected" and joining:
		joining = false
		get_tree().change_scene_to_file(LOBBY)
	elif state_name == "offline" and joining:
		joining = false
		status_label.text = detail
