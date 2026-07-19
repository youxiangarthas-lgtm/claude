extends "res://scripts/core/Unit.gd"
# Basic melee defender trained at the Guard Post.

func _ready() -> void:
	unit_name = "Militia Guard"
	max_health = 80
	move_speed = 85
	attack_damage = 9
	attack_range = 30
	attack_cooldown = 0.9
	body_color = Color(0.35, 0.45, 0.78)
	body_radius = 13
	._ready()
