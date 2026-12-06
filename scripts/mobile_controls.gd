extends Control
class_name MobileControls

# Fixed twin-stick touch layout: left for movement, right for camera.
var move_vector: Vector2 = Vector2.ZERO
var look_vector: Vector2 = Vector2.ZERO
var look_delta: Vector2 = Vector2.ZERO
var _move_finger: int = -1
var _look_finger: int = -1
var _move_current: Vector2 = Vector2.ZERO
var _look_current: Vector2 = Vector2.ZERO
var _look_is_swipe: bool = false
var _stick_radius: float = 72.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_update_stick_radius()

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_update_stick_radius()
	elif what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_reset_touch_state()

func _update_stick_radius() -> void:
	_stick_radius = clampf(minf(size.x, size.y) * 0.12, 54.0, 78.0)
	queue_redraw()

func _left_stick_center() -> Vector2:
	return Vector2(112.0, size.y - 116.0)

func _right_stick_center() -> Vector2:
	return Vector2(size.x - 112.0, size.y - 116.0)

func _is_touch_blocked(point: Vector2) -> bool:
	# Reserve the pause button and the virtual A/B/X/Y face-button diamond.
	if point.x >= size.x - 90.0 and point.y <= 96.0:
		return true
	if point.x >= size.x - 420.0 and point.x <= size.x - 190.0 and point.y >= size.y - 280.0 and point.y <= size.y - 70.0:
		return true
	return false

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if _is_touch_blocked(event.position):
				return
			if event.position.x <= size.x * 0.48 and event.position.y >= size.y * 0.48 and _move_finger == -1:
				_move_finger = event.index
				_move_current = event.position
				_update_move()
			elif event.position.x >= size.x * 0.52 and _look_finger == -1:
				_look_finger = event.index
				_look_current = event.position
				# Touches near the visible pad behave like a traditional stick.
				# Any other clear area on the right accepts relative swipe-look.
				_look_is_swipe = event.position.distance_to(_right_stick_center()) > _stick_radius * 1.35
				look_delta = Vector2.ZERO
				if _look_is_swipe:
					look_vector = Vector2.ZERO
				else:
					_update_look()
		else:
			if event.index == _move_finger:
				_move_finger = -1
				move_vector = Vector2.ZERO
				queue_redraw()
			if event.index == _look_finger:
				_look_finger = -1
				look_vector = Vector2.ZERO
				_look_is_swipe = false
				queue_redraw()
	elif event is InputEventScreenDrag:
		if event.index == _move_finger:
			_move_current = event.position
			_update_move()
		elif event.index == _look_finger:
			_look_current = event.position
			if _look_is_swipe:
				look_delta += event.relative
			else:
				_update_look()

func reset_input_state() -> void:
	_reset_touch_state()

func _reset_touch_state() -> void:
	_move_finger = -1
	_look_finger = -1
	_look_is_swipe = false
	move_vector = Vector2.ZERO
	look_vector = Vector2.ZERO
	look_delta = Vector2.ZERO
	queue_redraw()

func _update_move() -> void:
	var offset := _move_current - _left_stick_center()
	move_vector = offset.limit_length(_stick_radius) / _stick_radius
	queue_redraw()

func consume_look_delta() -> Vector2:
	# Swipe movement is accumulated by touch events and consumed once per physics frame.
	var delta := look_delta
	look_delta = Vector2.ZERO
	return delta

func _update_look() -> void:
	var offset := _look_current - _right_stick_center()
	look_vector = offset.limit_length(_stick_radius) / _stick_radius
	if look_vector.length() < 0.12:
		look_vector = Vector2.ZERO
	queue_redraw()

func _draw_stick(center: Vector2, value: Vector2, active: bool, label: String) -> void:
	var base_alpha := 0.42 if active else 0.24
	draw_circle(center, _stick_radius, Color(0.025, 0.035, 0.05, base_alpha))
	draw_arc(center, _stick_radius, 0.0, TAU, 48, Color(0.78, 0.82, 0.86, 0.62 if active else 0.34), 2.5)
	draw_arc(center, _stick_radius * 0.56, 0.0, TAU, 40, Color(0.72, 0.77, 0.82, 0.20), 1.2)
	draw_line(center - Vector2(_stick_radius * 0.72, 0.0), center + Vector2(_stick_radius * 0.72, 0.0), Color(0.72, 0.77, 0.82, 0.12), 1.0)
	draw_line(center - Vector2(0.0, _stick_radius * 0.72), center + Vector2(0.0, _stick_radius * 0.72), Color(0.72, 0.77, 0.82, 0.12), 1.0)
	var knob_center := center + value * _stick_radius
	draw_circle(knob_center, _stick_radius * 0.34, Color(0.68, 0.75, 0.82, 0.78 if active else 0.46))
	draw_arc(knob_center, _stick_radius * 0.34, 0.0, TAU, 32, Color(0.92, 0.94, 0.96, 0.72), 1.6)
	if (OS.has_feature("android") or OS.has_feature("ios")) and not active:
		# Keep the pad label inside its base so it does not collide with the HUD hint.
		draw_string(ThemeDB.fallback_font, center + Vector2(-20.0, _stick_radius * 0.72), label, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 12, Color(0.86, 0.89, 0.92, 0.66))

func _draw() -> void:
	if OS.has_feature("android") or OS.has_feature("ios") or _move_finger != -1 or _look_finger != -1:
		_draw_stick(_left_stick_center(), move_vector, _move_finger != -1, "MOVE")
		_draw_stick(_right_stick_center(), look_vector, _look_finger != -1 and not _look_is_swipe, "LOOK")
