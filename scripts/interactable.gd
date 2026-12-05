extends Node3D

@export var display_name: String = "Unknown"
@export_multiline var description: String = "Nothing unusual."
@export var interaction_enabled: bool = true
var inspected: bool = false

func interact() -> String:
	if not interaction_enabled:
		return "There is nothing more to learn here yet."
	if inspected:
		return description

	inspected = true
	var marker_label := get_node_or_null("MarkerLabel") as Label3D
	if marker_label:
		marker_label.text = "✓"
		marker_label.modulate = Color(0.55, 0.88, 0.62)
	return description
