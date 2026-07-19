extends "res://scripts/core/Building.gd"
# The player's town center: trains Villagers and is the resource
# drop-off point. Losing this building ends the mission in defeat.

const VillagerScript = preload("res://scripts/units/Villager.gd")

func _ready() -> void:
	building_name = "Hearth Hall"
	max_health = 400
	footprint = Vector2(72, 72)
	body_color = Color(0.55, 0.42, 0.28)
	train_options = [
		{"key": "villager", "name": "Villager", "scene": VillagerScript, "cost_gold": 40, "cost_timber": 0, "build_time": 6.0},
	]
	._ready()
	add_to_group("hearth_hall")
	GameManager.register_main_hall(self)
