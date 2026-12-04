extends Node3D

@export var display_name: String = "Unknown"
@export_multiline var description: String = "Nothing unusual."
var inspected: bool = false

func interact() -> String:
	inspected = true
	return description
