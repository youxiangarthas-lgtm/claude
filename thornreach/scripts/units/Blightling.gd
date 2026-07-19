extends "res://scripts/core/EnemyUnit.gd"
# Fragile ranged spitter of the Hollowed.

func _ready() -> void:
	unit_name = "Blightling"
	max_health = 28
	move_speed = 78
	attack_damage = 6
	attack_range = 120
	attack_cooldown = 1.3
	xp_value = 10
	body_color = Color(0.5, 0.15, 0.5)
	body_radius = 9
	._ready()
