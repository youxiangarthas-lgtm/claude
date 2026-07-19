extends "res://scripts/core/ResourceNode.gd"

func _ready() -> void:
	resource_type = "timber"
	amount = 400
	body_color = Color(0.25, 0.45, 0.2)
	radius = 14.0
	._ready()
