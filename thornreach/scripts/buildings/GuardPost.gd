extends "res://scripts/core/Building.gd"
# Trains the player's combat units: Militia Guard and Bowman.

const MilitiaGuardScript = preload("res://scripts/units/MilitiaGuard.gd")
const BowmanScript = preload("res://scripts/units/Bowman.gd")

func _ready() -> void:
	building_name = "Guard Post"
	max_health = 250
	footprint = Vector2(64, 64)
	body_color = Color(0.4, 0.35, 0.45)
	train_options = [
		{"key": "militia", "name": "Militia Guard", "scene": MilitiaGuardScript, "cost_gold": 30, "cost_timber": 15, "build_time": 7.0},
		{"key": "bowman", "name": "Bowman", "scene": BowmanScript, "cost_gold": 25, "cost_timber": 20, "build_time": 7.0},
	]
	._ready()
