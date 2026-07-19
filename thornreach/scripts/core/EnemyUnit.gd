extends "res://scripts/core/Unit.gd"
# Shared behaviour for every Hollowed creature: scan for the nearest
# player unit or building within aggro range and chase/attack it.

export var aggro_range := 260.0
export var xp_value := 10

var _scan_timer := 0.0

func _ready() -> void:
	faction = "enemy"
	._ready()

func _physics_process(delta: float) -> void:
	if health <= 0:
		return
	_scan_timer -= delta
	if attack_target == null and _scan_timer <= 0:
		_scan_timer = 0.4
		attack_target = _find_target()
	._physics_process(delta)

func _find_target():
	var best = null
	var best_dist: float = aggro_range
	for group in ["player_units", "player_buildings"]:
		for n in get_tree().get_nodes_in_group(group):
			if not is_instance_valid(n):
				continue
			var d: float = global_position.distance_to(n.global_position)
			if d < best_dist:
				best_dist = d
				best = n
	return best

func die() -> void:
	if GameManager.hero and is_instance_valid(GameManager.hero):
		GameManager.hero.gain_xp(xp_value)
	.die()
