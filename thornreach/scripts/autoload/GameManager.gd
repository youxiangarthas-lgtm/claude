extends Node
# Global mission state: win/lose tracking and key references other
# scripts need without threading them through the whole scene tree.

signal mission_won
signal mission_lost
signal objective_updated(text)

enum State { PLAYING, WON, LOST }

var state: int = State.PLAYING
var hero = null
var main_hall = null

func register_hero(unit) -> void:
	hero = unit

func register_main_hall(building) -> void:
	main_hall = building
	if building.has_signal("died"):
		building.connect("died", self, "_on_main_hall_lost")

func set_objective(text: String) -> void:
	emit_signal("objective_updated", text)

func win_mission() -> void:
	if state != State.PLAYING:
		return
	state = State.WON
	emit_signal("mission_won")

func lose_mission() -> void:
	if state != State.PLAYING:
		return
	state = State.LOST
	emit_signal("mission_lost")

func _on_main_hall_lost(_building) -> void:
	lose_mission()
