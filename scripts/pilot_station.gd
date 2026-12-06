extends Control
## Reusable mobile-first pilot station UI.
## Emits control intent; it does not simulate flight physics or move the vessel.

signal thrust_changed(value: float)
signal lift_changed(value: float)
signal steering_changed(value: float)
signal stabilisation_changed(enabled: bool)
signal rotor_balance_changed(value: float)
signal trim_changed(value: float)
signal lantern_output_changed(value: float)
signal reserve_routing_changed(value: float)

var telemetry_labels: Dictionary = {}
var secondary_panel: PanelContainer
var secondary_toggle: Button
var stabilisation_button: Button
var instruction_label: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_interface()


func update_telemetry(values: Dictionary) -> void:
	for key in telemetry_labels:
		if values.has(key):
			telemetry_labels[key].text = str(values[key])


func set_instruction(value: String) -> void:
	if is_instance_valid(instruction_label):
		instruction_label.text = value


func _build_interface() -> void:
	var backdrop := ColorRect.new()
	backdrop.name = "DeckBackdrop"
	backdrop.color = Color(0.025, 0.045, 0.075, 0.78)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)

	var margin := MarginContainer.new()
	margin.name = "SafeMargin"
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_bottom", 18)
	add_child(margin)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	margin.add_child(layout)

	var header := HBoxContainer.new()
	layout.add_child(header)
	var heading := _label("FLIGHT DECK  /  LANTERN CLASS", 23, Color(0.82, 0.9, 1.0))
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(heading)
	secondary_toggle = Button.new()
	secondary_toggle.text = "SECONDARY SYSTEMS  ▾"
	secondary_toggle.custom_minimum_size = Vector2(210, 48)
	secondary_toggle.pressed.connect(_toggle_secondary)
	header.add_child(secondary_toggle)

	var telemetry_panel := _panel()
	layout.add_child(telemetry_panel)
	var telemetry_row := HBoxContainer.new()
	telemetry_row.add_theme_constant_override("separation", 8)
	telemetry_panel.add_child(telemetry_row)
	_add_telemetry(telemetry_row, "HEADING", "heading", "NNE")
	_add_telemetry(telemetry_row, "ALTITUDE", "altitude", "840 m")
	_add_telemetry(telemetry_row, "SPEED", "speed", "18 m/s")
	_add_telemetry(telemetry_row, "FUEL RESERVE", "fuel", "72%")
	_add_telemetry(telemetry_row, "WIND", "wind", "W 4 m/s")
	_add_telemetry(telemetry_row, "LANTERN", "lantern", "Stable")

	var control_row := HBoxContainer.new()
	control_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	control_row.add_theme_constant_override("separation", 12)
	layout.add_child(control_row)

	var primary_panel := _panel()
	primary_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	primary_panel.size_flags_stretch_ratio = 1.8
	control_row.add_child(primary_panel)
	var primary_layout := VBoxContainer.new()
	primary_layout.add_theme_constant_override("separation", 10)
	primary_panel.add_child(primary_layout)
	primary_layout.add_child(_label("PRIMARY FLIGHT CONTROLS", 17, Color(0.68, 0.82, 1.0)))

	var primary_grid := GridContainer.new()
	primary_grid.columns = 2
	primary_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	primary_grid.add_theme_constant_override("h_separation", 18)
	primary_grid.add_theme_constant_override("v_separation", 8)
	primary_layout.add_child(primary_grid)
	_add_control_slider(primary_grid, "THRUST", 0.0, 1.0, 0.01, 0.42, thrust_changed)
	_add_control_slider(primary_grid, "LIFT", 0.0, 1.0, 0.01, 0.55, lift_changed)
	_add_control_slider(primary_grid, "STEERING", -1.0, 1.0, 0.01, 0.0, steering_changed)

	stabilisation_button = Button.new()
	stabilisation_button.text = "STABILISATION  ON"
	stabilisation_button.toggle_mode = true
	stabilisation_button.button_pressed = true
	stabilisation_button.custom_minimum_size = Vector2(0, 76)
	stabilisation_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stabilisation_button.toggled.connect(_on_stabilisation_toggled)
	primary_grid.add_child(stabilisation_button)

	secondary_panel = _panel()
	secondary_panel.custom_minimum_size.x = 310
	secondary_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	control_row.add_child(secondary_panel)
	var secondary_layout := VBoxContainer.new()
	secondary_layout.add_theme_constant_override("separation", 8)
	secondary_panel.add_child(secondary_layout)
	secondary_layout.add_child(_label("SECONDARY SYSTEMS", 17, Color(0.85, 0.7, 0.48)))
	_add_control_slider(secondary_layout, "ROTOR BALANCE", -1.0, 1.0, 0.01, 0.0, rotor_balance_changed)
	_add_control_slider(secondary_layout, "TRIM", -1.0, 1.0, 0.01, 0.0, trim_changed)
	_add_control_slider(secondary_layout, "LANTERN OUTPUT", 0.0, 1.0, 0.01, 0.7, lantern_output_changed)
	_add_control_slider(secondary_layout, "RESERVE ROUTING", 0.0, 1.0, 0.01, 0.0, reserve_routing_changed)
	secondary_panel.visible = false

	instruction_label = _label("DEPARTURE CHECK — Build forward speed with the thrust control.", 14, Color(0.84, 0.78, 0.62))
	instruction_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(instruction_label)


func _toggle_secondary() -> void:
	secondary_panel.visible = not secondary_panel.visible
	secondary_toggle.text = "SECONDARY SYSTEMS  ▴" if secondary_panel.visible else "SECONDARY SYSTEMS  ▾"


func _on_stabilisation_toggled(enabled: bool) -> void:
	stabilisation_button.text = "STABILISATION  ON" if enabled else "STABILISATION  OFF"
	stabilisation_changed.emit(enabled)


func _panel() -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.075, 0.105, 0.15, 0.96)
	style.border_color = Color(0.24, 0.34, 0.46, 0.8)
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.content_margin_left = 14
	style.content_margin_top = 12
	style.content_margin_right = 14
	style.content_margin_bottom = 12
	panel.add_theme_stylebox_override("panel", style)
	return panel


func _label(value: String, font_size: int, tint: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", tint)
	return label


func _add_telemetry(parent: HBoxContainer, caption: String, key: String, initial: String) -> void:
	var cell := VBoxContainer.new()
	cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cell.add_theme_constant_override("separation", 2)
	parent.add_child(cell)
	cell.add_child(_label(caption, 11, Color(0.55, 0.69, 0.82)))
	var value := _label(initial, 17, Color(0.91, 0.95, 1.0))
	cell.add_child(value)
	telemetry_labels[key] = value


func _add_control_slider(parent: Control, caption: String, minimum: float, maximum: float, increment: float, initial: float, output_signal: Signal) -> void:
	var group := VBoxContainer.new()
	group.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	group.add_theme_constant_override("separation", 4)
	parent.add_child(group)
	group.add_child(_label(caption, 12, Color(0.69, 0.79, 0.9)))
	var slider := HSlider.new()
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = increment
	slider.value = initial
	slider.custom_minimum_size = Vector2(0, 38)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value_changed.connect(func(value: float) -> void:
		output_signal.emit(value)
	)
	group.add_child(slider)
