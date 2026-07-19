extends KinematicBody2D
# Base class for every controllable creature (villagers, soldiers,
# the hero and every Hollowed enemy). Visuals are simple procedural
# shapes so the mission runs without external art assets.

signal died(unit)
signal health_changed(unit, current, max_health)

export var unit_name := "Unit"
export var max_health := 50.0
export var move_speed := 90.0
export var attack_damage := 5.0
export var attack_range := 26.0
export var attack_cooldown := 1.0
export var vision_range := 220.0
export var faction := "player" # "player" or "enemy"
export var body_color := Color(0.25, 0.55, 0.85)
export var body_radius := 12.0

var health := 0.0
var target_position = null
var attack_target = null
var is_selected := false

var _attack_timer := 0.0
var _buff_timer := 0.0
var _buff_damage_mult := 1.0
var _body: Polygon2D
var _selection_ring: Node2D
var _health_bg: ColorRect
var _health_fg: ColorRect
var _label: Label

func _ready() -> void:
	add_to_group("units")
	add_to_group(faction + "_units")
	health = max_health
	_build_visuals()

func _build_visuals() -> void:
	var pts := PoolVector2Array()
	var sides := 8
	for i in range(sides):
		var ang := TAU * float(i) / float(sides)
		pts.append(Vector2(cos(ang), sin(ang)) * body_radius)
	_body = Polygon2D.new()
	_body.polygon = pts
	_body.color = body_color
	add_child(_body)

	_label = Label.new()
	_label.text = unit_name.substr(0, 1)
	_label.rect_position = Vector2(-4, -9)
	_label.add_color_override("font_color", Color(1, 1, 1))
	add_child(_label)

	_selection_ring = Node2D.new()
	_selection_ring.visible = false
	_selection_ring.connect("draw", self, "_draw_selection_ring")
	add_child(_selection_ring)
	_selection_ring.z_index = -1

	_health_bg = ColorRect.new()
	_health_bg.rect_size = Vector2(body_radius * 2.2, 4)
	_health_bg.rect_position = Vector2(-body_radius * 1.1, -body_radius - 12)
	_health_bg.color = Color(0.1, 0.1, 0.1)
	add_child(_health_bg)

	_health_fg = ColorRect.new()
	_health_fg.rect_size = Vector2(body_radius * 2.2, 4)
	_health_fg.rect_position = _health_bg.rect_position
	_health_fg.color = Color(0.2, 0.85, 0.3) if faction == "player" else Color(0.75, 0.2, 0.25)
	add_child(_health_fg)

func _draw_selection_ring() -> void:
	_selection_ring.draw_arc(Vector2.ZERO, body_radius + 6, 0, TAU, 24, Color(1, 0.9, 0.2), 2.0, true)

func set_selected(value: bool) -> void:
	is_selected = value
	if _selection_ring:
		_selection_ring.visible = value

func move_to(pos: Vector2) -> void:
	attack_target = null
	target_position = pos

func order_attack(target) -> void:
	attack_target = target
	target_position = null

func apply_rally_buff(duration: float) -> void:
	_buff_damage_mult = 1.5
	_buff_timer = duration

func take_damage(amount: float, attacker = null) -> void:
	if health <= 0:
		return
	health -= amount
	emit_signal("health_changed", self, health, max_health)
	_update_health_bar()
	if health <= 0:
		die()

func die() -> void:
	if is_selected:
		SelectionManager.deselect(self)
	emit_signal("died", self)
	queue_free()

func _update_health_bar() -> void:
	if not _health_fg:
		return
	var frac: float = clamp(health / max_health, 0.0, 1.0)
	_health_fg.rect_size.x = body_radius * 2.2 * frac

func _physics_process(delta: float) -> void:
	if health <= 0:
		return
	_attack_timer -= delta

	if _buff_timer > 0:
		_buff_timer -= delta
		if _buff_timer <= 0:
			_buff_damage_mult = 1.0

	if attack_target != null:
		if not is_instance_valid(attack_target) or attack_target.health <= 0:
			attack_target = null
		else:
			var dist: float = global_position.distance_to(attack_target.global_position)
			if dist <= attack_range:
				target_position = null
				if _attack_timer <= 0:
					_do_attack(attack_target)
					_attack_timer = attack_cooldown
			else:
				target_position = attack_target.global_position

	if target_position != null:
		var dir: Vector2 = target_position - global_position
		if dir.length() > 4:
			move_and_slide(dir.normalized() * move_speed)
		else:
			target_position = null

func _do_attack(target) -> void:
	target.take_damage(attack_damage * _buff_damage_mult, self)
