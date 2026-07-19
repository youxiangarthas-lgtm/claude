extends Node
# Tracks the player's stockpiled resources for the mission.

signal resources_changed(gold, timber)

var gold := 50
var timber := 30

func add_gold(amount: int) -> void:
	gold += amount
	emit_signal("resources_changed", gold, timber)

func add_timber(amount: int) -> void:
	timber += amount
	emit_signal("resources_changed", gold, timber)

func can_afford(cost_gold: int, cost_timber: int) -> bool:
	return gold >= cost_gold and timber >= cost_timber

func spend(cost_gold: int, cost_timber: int) -> bool:
	if not can_afford(cost_gold, cost_timber):
		return false
	gold -= cost_gold
	timber -= cost_timber
	emit_signal("resources_changed", gold, timber)
	return true
