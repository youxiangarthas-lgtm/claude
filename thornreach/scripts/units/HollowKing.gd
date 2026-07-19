extends "res://scripts/core/EnemyUnit.gd"
# Karneth, the Hollow King -- the mission's final boss. Periodically
# slams the ground, damaging every player unit near his target.

export var slam_damage := 25.0
export var slam_cooldown := 6.0
export var slam_radius := 90.0

var _slam_timer := 0.0

func _ready() -> void:
	unit_name = "Karneth"
	max_health = 520
	move_speed = 55
	attack_damage = 16
	attack_range = 36
	attack_cooldown = 1.2
	aggro_range = 340
	xp_value = 0
	body_color = Color(0.15, 0.05, 0.22)
	body_radius = 20
	._ready()

func _physics_process(delta: float) -> void:
	._physics_process(delta)
	if health <= 0:
		return
	_slam_timer -= delta
	if attack_target != null and is_instance_valid(attack_target):
		var dist: float = global_position.distance_to(attack_target.global_position)
		if dist <= slam_radius and _slam_timer <= 0:
			_slam_timer = slam_cooldown
			_hollow_slam()

func _hollow_slam() -> void:
	for n in get_tree().get_nodes_in_group("player_units"):
		if is_instance_valid(n) and global_position.distance_to(n.global_position) <= slam_radius:
			n.take_damage(slam_damage, self)

func die() -> void:
	.die()
	GameManager.win_mission()
