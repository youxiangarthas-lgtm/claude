extends Node
# Mission 1: "The Wards of Thorncrest" -- original short campaign
# scenario. Handles intro dialogue, staged Hollowed waves, and the
# win/lose narration.

const HuskScript = preload("res://scripts/units/Husk.gd")
const BlightlingScript = preload("res://scripts/units/Blightling.gd")

var spawn_point := Vector2(1150, 420)

var world: Node2D
var hud

var _elapsed := 0.0
var _wave_index := 0
var _wave_timers := [15.0, 45.0, 80.0]
var _wave_comp := [
	[{"t": "husk", "n": 2}],
	[{"t": "husk", "n": 2}, {"t": "blightling", "n": 1}],
	[{"t": "husk", "n": 3}, {"t": "blightling", "n": 2}],
]

func setup(world_node: Node2D, hud_node) -> void:
	world = world_node
	hud = hud_node

func _ready() -> void:
	GameManager.connect("mission_won", self, "_on_won")
	GameManager.connect("mission_lost", self, "_on_lost")
	call_deferred("_show_intro")

func _show_intro() -> void:
	GameManager.set_objective("Gather Gold and Timber, muster your forces, and defend the Hearth Hall.")
	if hud:
		hud.queue_dialogue([
			{"speaker": "Mira Ashwood", "text": "The wards over Thorncrest are failing. Something is stirring beyond the tree line."},
			{"speaker": "Elder Renna", "text": "The Hollowed are waking again, Mira. Rebuild our defenses before they reach the Hearth Hall."},
			{"speaker": "Mira Ashwood", "text": "Then let's not waste daylight. Gather what we need -- I'll hold the line."},
		])

func _process(delta: float) -> void:
	if GameManager.state != GameManager.State.PLAYING:
		return
	_elapsed += delta
	if _wave_index < _wave_timers.size() and _elapsed >= _wave_timers[_wave_index]:
		_spawn_wave(_wave_comp[_wave_index])
		_wave_index += 1
		if _wave_index >= _wave_timers.size():
			GameManager.set_objective("The Hollowed waves have thinned. Seek out Karneth, the Hollow King, at the Rift to the east.")

func _spawn_wave(comp: Array) -> void:
	if hud:
		hud.queue_dialogue([{"speaker": "Elder Renna", "text": "More of them are coming! Defend the Hall!"}])
	var hall = GameManager.main_hall
	for entry in comp:
		for i in range(entry.n):
			var u
			if entry.t == "husk":
				u = HuskScript.new()
			else:
				u = BlightlingScript.new()
			world.add_child(u)
			u.global_position = spawn_point + Vector2(randf() * 60 - 30, randf() * 60 - 30)
			if hall and is_instance_valid(hall):
				u.move_to(hall.global_position)

func _on_won() -> void:
	GameManager.set_objective("Victory! Karneth has fallen and Thorncrest is safe.")
	if hud:
		hud.show_end_banner("Victory", "Karneth the Hollow King has fallen. Thorncrest is safe... for now.")

func _on_lost() -> void:
	GameManager.set_objective("Defeat. The Hearth Hall has fallen.")
	if hud:
		hud.show_end_banner("Defeat", "The Hearth Hall has fallen, and Thorncrest is lost.")
