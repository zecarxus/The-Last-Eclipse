extends Control
class_name MobileControls

var move_vector: Vector2 = Vector2.ZERO
var look_delta: Vector2 = Vector2.ZERO
var look_sensitivity: float = 0.006
var _move_finger: int = -1
var _look_finger: int = -1
var _move_origin: Vector2 = Vector2.ZERO
var _move_current: Vector2 = Vector2.ZERO
var _stick_radius: float = 78.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_stick_radius = clampf(minf(size.x, size.y) * 0.12, 54.0, 96.0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_stick_radius = clampf(minf(size.x, size.y) * 0.12, 54.0, 96.0)
	elif what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		# Desktop window focus and Android application focus are distinct
		# lifecycle notifications. Clear both touch slots for either case.
		_reset_touch_state()

func _is_touch_blocked(point: Vector2) -> bool:
	# Keep the top-right camera/pause controls and bottom-right inspection area
	# out of the look zone, even if a user begins a drag directly on them.
	if point.x >= size.x - 190.0 and point.y <= 96.0:
		return true
	if point.x >= size.x - 190.0 and point.y >= size.y - 140.0:
		return true
	return false

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if _is_touch_blocked(event.position):
				return
			if event.position.x < size.x * 0.45 and _move_finger == -1:
				_move_finger = event.index
				_move_origin = event.position
				_move_current = event.position
				_update_move()
			elif event.position.x >= size.x * 0.45 and event.position.y < size.y - 140.0 and _look_finger == -1:
				_look_finger = event.index
		else:
			if event.index == _move_finger:
				_move_finger = -1
				move_vector = Vector2.ZERO
				queue_redraw()
			if event.index == _look_finger:
				_look_finger = -1
	elif event is InputEventScreenDrag:
		if event.index == _move_finger:
			_move_current = event.position
			_update_move()
		elif event.index == _look_finger:
			look_delta += event.screen_relative * look_sensitivity

func reset_input_state() -> void:
	# Public reset hook used when gameplay is paused or the app loses focus.
	# Prevent a held finger from leaving movement/camera input stuck on resume.
	_move_finger = -1
	_look_finger = -1
	move_vector = Vector2.ZERO
	look_delta = Vector2.ZERO
	queue_redraw()

func _reset_touch_state() -> void:
	reset_input_state()

func consume_look_delta() -> Vector2:
	var result := look_delta
	look_delta = Vector2.ZERO
	return result

func _update_move() -> void:
	var offset := _move_current - _move_origin
	move_vector = Vector2(offset.x, offset.y).limit_length(_stick_radius) / _stick_radius
	queue_redraw()

func _draw() -> void:
	if _move_finger != -1:
		draw_circle(_move_origin, _stick_radius, Color(0.08, 0.10, 0.13, 0.34))
		draw_arc(_move_origin, _stick_radius, 0.0, TAU, 48, Color(0.75, 0.78, 0.82, 0.7), 3.0)
		draw_circle(_move_origin + move_vector * _stick_radius, 25.0, Color(0.82, 0.84, 0.86, 0.75))
