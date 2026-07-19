extends "res://scripts/core/Unit.gd"
# Basic ranged attacker trained at the Guard Post.

func _ready() -> void:
	unit_name = "Bowman"
	max_health = 45
	move_speed = 95
	attack_damage = 7
	attack_range = 150
	attack_cooldown = 1.1
	body_color = Color(0.3, 0.65, 0.55)
	body_radius = 10
	._ready()
