extends "res://scripts/core/Unit.gd"
# Gathers Timber or Gold and hauls it back to the Hearth Hall.

export var gather_amount := 10
export var gather_time := 2.0

var assigned_node = null
var carrying_type = null
var carrying_amount := 0
var _gather_timer := 0.0
var _state := "idle" # idle, to_node, gathering, to_hall

func _ready() -> void:
	unit_name = "Villager"
	max_health = 30
	move_speed = 80
	attack_damage = 0
	attack_range = 0
	body_color = Color(0.75, 0.68, 0.4)
	body_radius = 9
	._ready()

func gather_from(node) -> void:
	assigned_node = node
	carrying_type = null
	carrying_amount = 0
	_state = "to_node"
	.move_to(node.global_position)

func _physics_process(delta: float) -> void:
	._physics_process(delta)
	if health <= 0:
		return
	match _state:
		"to_node":
			if assigned_node == null or not is_instance_valid(assigned_node):
				_state = "idle"
				return
			if global_position.distance_to(assigned_node.global_position) <= 30:
				target_position = null
				_state = "gathering"
				_gather_timer = gather_time
		"gathering":
			if assigned_node == null or not is_instance_valid(assigned_node):
				_state = "idle"
				return
			_gather_timer -= delta
			if _gather_timer <= 0:
				carrying_type = assigned_node.resource_type
				carrying_amount = assigned_node.harvest(gather_amount)
				var hall = _find_hall()
				if hall:
					_state = "to_hall"
					.move_to(hall.global_position)
				else:
					_state = "idle"
		"to_hall":
			var hall = _find_hall()
			if hall == null:
				_state = "idle"
				return
			if global_position.distance_to(hall.global_position) <= 44:
				target_position = null
				if carrying_type == "timber":
					ResourceManager.add_timber(carrying_amount)
				else:
					ResourceManager.add_gold(carrying_amount)
				carrying_amount = 0
				carrying_type = null
				if assigned_node and is_instance_valid(assigned_node):
					_state = "to_node"
					.move_to(assigned_node.global_position)
				else:
					_state = "idle"

func move_to(pos: Vector2) -> void:
	assigned_node = null
	_state = "idle"
	.move_to(pos)

func _find_hall():
	var halls = get_tree().get_nodes_in_group("hearth_hall")
	if halls.size() > 0:
		return halls[0]
	return null
