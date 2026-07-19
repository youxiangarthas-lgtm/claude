extends Node2D
# Mission entry point: builds the battlefield, owns the camera, and
# routes all mouse/keyboard input into unit orders and hero abilities.

const HeroScript = preload("res://scripts/units/Hero.gd")
const VillagerScript = preload("res://scripts/units/Villager.gd")
const HollowKingScript = preload("res://scripts/units/HollowKing.gd")
const HearthHallScript = preload("res://scripts/buildings/HearthHall.gd")
const GuardPostScript = preload("res://scripts/buildings/GuardPost.gd")
const TimberNodeScript = preload("res://scripts/resources/TimberNode.gd")
const GoldMineScript = preload("res://scripts/resources/GoldMine.gd")
const HUDScript = preload("res://scripts/ui/HUD.gd")
const Mission01Script = preload("res://scripts/mission/Mission01.gd")

const WORLD_SIZE := Vector2(1400, 900)
const CAM_SPEED := 420.0

var world: Node2D
var camera: Camera2D
var hud
var mission

var pending_ability = null # null | "precise_shot" | "storm_of_arrows"
var selected_building = null

var _dragging := false
var _drag_start_world := Vector2.ZERO
var _drag_start_screen := Vector2.ZERO

func _ready() -> void:
	_build_world_visuals()
	_build_camera()
	_spawn_scenario()
	_build_hud()
	mission = Mission01Script.new()
	mission.setup(world, hud)
	add_child(mission)

func _build_world_visuals() -> void:
	world = Node2D.new()
	add_child(world)

	var ground := ColorRect.new()
	ground.rect_position = Vector2.ZERO
	ground.rect_size = WORLD_SIZE
	ground.color = Color(0.16, 0.24, 0.14)
	world.add_child(ground)

	var rift := ColorRect.new()
	rift.rect_position = Vector2(950, 480)
	rift.rect_size = Vector2(400, 340)
	rift.color = Color(0.12, 0.08, 0.16)
	world.add_child(rift)

	var rift_label := Label.new()
	rift_label.text = "The Hollow Rift"
	rift_label.rect_position = Vector2(1050, 460)
	world.add_child(rift_label)

func _build_camera() -> void:
	camera = Camera2D.new()
	camera.current = true
	camera.position = Vector2(260, 260)
	add_child(camera)

func _spawn_scenario() -> void:
	var hall = HearthHallScript.new()
	world.add_child(hall)
	hall.global_position = Vector2(220, 220)

	var post = GuardPostScript.new()
	world.add_child(post)
	post.global_position = Vector2(370, 280)

	var timber1 = TimberNodeScript.new()
	world.add_child(timber1)
	timber1.global_position = Vector2(90, 130)

	var timber2 = TimberNodeScript.new()
	world.add_child(timber2)
	timber2.global_position = Vector2(110, 340)

	var gold1 = GoldMineScript.new()
	world.add_child(gold1)
	gold1.global_position = Vector2(320, 110)

	var hero = HeroScript.new()
	world.add_child(hero)
	hero.global_position = Vector2(230, 270)
	SelectionManager.select_units([hero])

	for i in range(2):
		var v = VillagerScript.new()
		world.add_child(v)
		v.global_position = Vector2(180 + i * 40, 260 + i * 30)

	var king = HollowKingScript.new()
	world.add_child(king)
	king.global_position = Vector2(1150, 650)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = HUDScript.new()
	hud.main = self
	layer.add_child(hud)

func activate_ability(key: String) -> void:
	var hero = GameManager.hero
	if hero == null or not is_instance_valid(hero):
		return
	match key:
		"precise_shot":
			pending_ability = "precise_shot"
		"storm_of_arrows":
			pending_ability = "storm_of_arrows"
		"rally_cry":
			hero.cast_rally_cry()
			pending_ability = null

func _process(delta: float) -> void:
	var move := Vector2.ZERO
	if Input.is_key_pressed(KEY_A):
		move.x -= 1
	if Input.is_key_pressed(KEY_D):
		move.x += 1
	if Input.is_key_pressed(KEY_W):
		move.y -= 1
	if Input.is_key_pressed(KEY_S):
		move.y += 1
	if move != Vector2.ZERO:
		camera.position += move.normalized() * CAM_SPEED * delta
		camera.position.x = clamp(camera.position.x, 300, WORLD_SIZE.x - 300)
		camera.position.y = clamp(camera.position.y, 250, WORLD_SIZE.y - 250)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.scancode == KEY_1:
			activate_ability("precise_shot")
		elif event.scancode == KEY_2:
			activate_ability("rally_cry")
		elif event.scancode == KEY_3:
			activate_ability("storm_of_arrows")
		elif event.scancode == KEY_ESCAPE:
			pending_ability = null

	if event is InputEventMouseButton:
		var world_pos: Vector2 = get_global_mouse_position()
		if event.button_index == BUTTON_LEFT:
			if event.pressed:
				_dragging = true
				_drag_start_world = world_pos
				_drag_start_screen = get_viewport().get_mouse_position()
			else:
				_dragging = false
				if hud:
					hud.set_selection_box(null)
				_on_left_release(world_pos)
		elif event.button_index == BUTTON_RIGHT and event.pressed:
			_on_right_click(world_pos)

	if event is InputEventMouseMotion and _dragging:
		if hud:
			hud.set_selection_box(Rect2(_drag_start_screen, get_viewport().get_mouse_position() - _drag_start_screen))

func _on_left_release(world_pos: Vector2) -> void:
	var drag_dist: float = _drag_start_world.distance_to(world_pos)

	if pending_ability != null:
		var hero = GameManager.hero
		if hero and is_instance_valid(hero):
			if pending_ability == "precise_shot":
				var target = _pick_enemy_at(world_pos)
				if target:
					hero.cast_precise_shot(target)
			elif pending_ability == "storm_of_arrows":
				hero.cast_storm_of_arrows(world_pos)
		pending_ability = null
		return

	if drag_dist > 12:
		_box_select(_drag_start_world, world_pos)
		return

	var clicked = _pick_at(world_pos)
	if clicked and clicked.is_in_group("player_buildings"):
		SelectionManager.clear_selection()
		selected_building = clicked
		if hud:
			hud.show_building(clicked)
	elif clicked and clicked.is_in_group("player_units"):
		selected_building = null
		if hud:
			hud.show_building(null)
		SelectionManager.select_units([clicked])
	else:
		selected_building = null
		if hud:
			hud.show_building(null)
		SelectionManager.clear_selection()

func _box_select(a: Vector2, b: Vector2) -> void:
	var rect := Rect2(a, Vector2.ZERO).expand(b)
	var picked := []
	for n in get_tree().get_nodes_in_group("player_units"):
		if is_instance_valid(n) and rect.has_point(n.global_position):
			picked.append(n)
	if picked.empty():
		return
	selected_building = null
	if hud:
		hud.show_building(null)
	SelectionManager.select_units(picked)

func _on_right_click(world_pos: Vector2) -> void:
	var selected: Array = SelectionManager.get_player_selected()
	if selected.empty():
		return
	var clicked = _pick_at(world_pos)
	for u in selected:
		if not is_instance_valid(u):
			continue
		if clicked and clicked.is_in_group("enemy_units"):
			u.order_attack(clicked)
		elif clicked and clicked.is_in_group("resource_nodes") and u.has_method("gather_from"):
			u.gather_from(clicked)
		elif clicked and clicked.is_in_group("resource_nodes"):
			u.move_to(clicked.global_position)
		else:
			u.move_to(world_pos)

func _pick_at(world_pos: Vector2):
	for n in get_tree().get_nodes_in_group("units"):
		if is_instance_valid(n) and n.global_position.distance_to(world_pos) <= n.body_radius + 4:
			return n
	for n in get_tree().get_nodes_in_group("buildings"):
		if is_instance_valid(n):
			var half: Vector2 = n.footprint / 2.0
			var local: Vector2 = world_pos - n.global_position
			if abs(local.x) <= half.x and abs(local.y) <= half.y:
				return n
	for n in get_tree().get_nodes_in_group("resource_nodes"):
		if is_instance_valid(n) and n.global_position.distance_to(world_pos) <= n.radius + 4:
			return n
	return null

func _pick_enemy_at(world_pos: Vector2):
	for n in get_tree().get_nodes_in_group("enemy_units"):
		if is_instance_valid(n) and n.global_position.distance_to(world_pos) <= n.body_radius + 6:
			return n
	return null
