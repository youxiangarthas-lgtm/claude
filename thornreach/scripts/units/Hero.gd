extends "res://scripts/core/Unit.gd"
# Mira Ashwood, Ranger of Thorncrest -- the player's hero unit.
# Three abilities on hotkeys 1/2/3, driven from Main.gd.

signal level_up(new_level)
signal mana_changed(current, max_mana)
signal cooldowns_changed(cooldowns)

export var max_mana := 100.0
export var mana_regen := 3.0
export var xp_to_next_base := 100

var mana := 0.0
var level := 1
var xp := 0
var xp_to_next := 100

var cooldowns := {"precise_shot": 0.0, "rally_cry": 0.0, "storm_of_arrows": 0.0}
const COSTS := {"precise_shot": 15.0, "rally_cry": 25.0, "storm_of_arrows": 45.0}
const COOLDOWN_TIME := {"precise_shot": 3.0, "rally_cry": 12.0, "storm_of_arrows": 20.0}
const STORM_RADIUS := 110.0
const STORM_DAMAGE := 45.0
const PRECISE_MULT := 2.5

func _ready() -> void:
	unit_name = "Mira"
	max_health = 120
	move_speed = 100
	attack_damage = 10
	attack_range = 150
	attack_cooldown = 0.8
	body_color = Color(0.85, 0.75, 0.25)
	body_radius = 14
	._ready()
	mana = max_mana
	xp_to_next = xp_to_next_base
	GameManager.register_hero(self)

func _process(delta: float) -> void:
	if health <= 0:
		return
	mana = min(max_mana, mana + mana_regen * delta)
	emit_signal("mana_changed", mana, max_mana)
	var changed := false
	for k in cooldowns.keys():
		if cooldowns[k] > 0:
			cooldowns[k] = max(0.0, cooldowns[k] - delta)
			changed = true
	if changed:
		emit_signal("cooldowns_changed", cooldowns)

func gain_xp(amount: int) -> void:
	if health <= 0:
		return
	xp += amount
	while xp >= xp_to_next:
		xp -= xp_to_next
		level += 1
		max_health += 20
		health = max_health
		max_mana += 15
		mana = max_mana
		attack_damage += 2
		xp_to_next = xp_to_next_base + (level - 1) * 40
		emit_signal("level_up", level)

func can_cast(key: String) -> bool:
	return cooldowns[key] <= 0 and mana >= COSTS[key]

func _spend(key: String) -> void:
	mana -= COSTS[key]
	cooldowns[key] = COOLDOWN_TIME[key]
	emit_signal("cooldowns_changed", cooldowns)

func cast_precise_shot(target) -> void:
	if target == null or not is_instance_valid(target) or not can_cast("precise_shot"):
		return
	_spend("precise_shot")
	target.take_damage(attack_damage * PRECISE_MULT, self)

func cast_rally_cry() -> void:
	if not can_cast("rally_cry"):
		return
	_spend("rally_cry")
	for n in get_tree().get_nodes_in_group("player_units"):
		if is_instance_valid(n) and n.has_method("apply_rally_buff") and global_position.distance_to(n.global_position) <= 200:
			n.apply_rally_buff(6.0)

func cast_storm_of_arrows(point: Vector2) -> void:
	if not can_cast("storm_of_arrows"):
		return
	_spend("storm_of_arrows")
	for n in get_tree().get_nodes_in_group("enemy_units"):
		if is_instance_valid(n) and n.global_position.distance_to(point) <= STORM_RADIUS:
			n.take_damage(STORM_DAMAGE, self)
