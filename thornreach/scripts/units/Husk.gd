extends "res://scripts/core/EnemyUnit.gd"
# Slow, sturdy melee thrall of the Hollowed.

func _ready() -> void:
	unit_name = "Husk"
	max_health = 55
	move_speed = 68
	attack_damage = 8
	attack_range = 28
	attack_cooldown = 1.0
	xp_value = 8
	body_color = Color(0.35, 0.2, 0.4)
	body_radius = 12
	._ready()
