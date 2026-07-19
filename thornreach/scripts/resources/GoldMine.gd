extends "res://scripts/core/ResourceNode.gd"

func _ready() -> void:
	resource_type = "gold"
	amount = 300
	body_color = Color(0.75, 0.65, 0.15)
	radius = 16.0
	._ready()
