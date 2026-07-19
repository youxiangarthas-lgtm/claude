extends StaticBody2D
# Base class for player structures. Handles health, a simple
# procedural visual, and a production queue for training units.

signal died(building)

export var building_name := "Building"
export var max_health := 300.0
export var faction := "player"
export var footprint := Vector2(64, 64)
export var body_color := Color(0.5, 0.4, 0.3)

var health := 0.0
var _queue := [] # array of Dictionaries: {unit_script, cost_gold, cost_timber, build_time, remaining}
var _rect: ColorRect
var _label: Label
var _progress_bg: ColorRect
var _progress_fg: ColorRect

# Populated by subclasses: array of Dictionaries describing what this
# building can train. Example entry:
# {"key": "villager", "name": "Villager", "scene": preload(...),
#  "cost_gold": 40, "cost_timber": 0, "build_time": 6.0}
var train_options := []

func _ready() -> void:
	add_to_group("buildings")
	add_to_group(faction + "_buildings")
	health = max_health
	_build_visuals()

func _build_visuals() -> void:
	_rect = ColorRect.new()
	_rect.rect_size = footprint
	_rect.rect_position = -footprint / 2.0
	_rect.color = body_color
	add_child(_rect)

	_label = Label.new()
	_label.text = building_name
	_label.rect_position = Vector2(-footprint.x / 2.0, -footprint.y / 2.0 - 16)
	add_child(_label)

	_progress_bg = ColorRect.new()
	_progress_bg.rect_size = Vector2(footprint.x, 5)
	_progress_bg.rect_position = Vector2(-footprint.x / 2.0, footprint.y / 2.0 + 4)
	_progress_bg.color = Color(0.1, 0.1, 0.1)
	_progress_bg.visible = false
	add_child(_progress_bg)

	_progress_fg = ColorRect.new()
	_progress_fg.rect_size = Vector2(0, 5)
	_progress_fg.rect_position = _progress_bg.rect_position
	_progress_fg.color = Color(0.9, 0.8, 0.2)
	add_child(_progress_fg)

func take_damage(amount: float, attacker = null) -> void:
	if health <= 0:
		return
	health -= amount
	if health <= 0:
		die()

func die() -> void:
	emit_signal("died", self)
	queue_free()

func queue_unit(key: String) -> bool:
	var opt = _find_option(key)
	if opt == null:
		return false
	if not ResourceManager.spend(opt.cost_gold, opt.cost_timber):
		return false
	_queue.append({"opt": opt, "remaining": opt.build_time})
	_progress_bg.visible = true
	return true

func _find_option(key: String):
	for opt in train_options:
		if opt.key == key:
			return opt
	return null

func _process(delta: float) -> void:
	if _queue.empty():
		return
	var job = _queue[0]
	job.remaining -= delta
	var frac: float = 1.0 - clamp(job.remaining / job.opt.build_time, 0.0, 1.0)
	_progress_fg.rect_size.x = footprint.x * frac
	if job.remaining <= 0:
		_spawn_unit(job.opt)
		_queue.pop_front()
		if _queue.empty():
			_progress_bg.visible = false
			_progress_fg.rect_size.x = 0

func _spawn_unit(opt) -> void:
	var unit_script = opt.scene
	var unit = unit_script.new()
	get_parent().add_child(unit)
	var offset := Vector2(randf() * 40 - 20, footprint.y / 2.0 + 24 + randf() * 20)
	unit.global_position = global_position + offset
	unit.move_to(global_position + Vector2(0, footprint.y / 2.0 + 60))
