extends Control
# All on-screen UI: resource bar, objective text, selection/building
# panel, hero ability bar, dialogue box and the victory/defeat banner.
# Built entirely from code so the mission needs no external UI scenes.

var main = null # set by Main.gd right after instancing

var _gold_label: Label
var _timber_label: Label
var _objective_label: Label

var _selection_panel: Panel
var _selection_label: Label
var _train_buttons := []

var _hero_panel: Panel
var _hero_title: Label
var _hero_hp_bg: ColorRect
var _hero_hp_fg: ColorRect
var _hero_mp_bg: ColorRect
var _hero_mp_fg: ColorRect
var _ability_buttons := {}
var _hero = null
var _hero_bound := false

var _dialogue_panel: Panel
var _dialogue_speaker: Label
var _dialogue_text: Label
var _dialogue_queue := []

var _end_panel: Panel
var _end_title: Label
var _end_text: Label

var _selection_box_rect = null

func _ready() -> void:
	set_anchors_and_margins_preset(Control.PRESET_WIDE)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_topbar()
	_build_selection_panel()
	_build_hero_panel()
	_build_dialogue_panel()
	_build_end_panel()
	ResourceManager.connect("resources_changed", self, "_on_resources_changed")
	GameManager.connect("objective_updated", self, "_on_objective_updated")
	_on_resources_changed(ResourceManager.gold, ResourceManager.timber)

# ---------------------------------------------------------------- top bar
func _build_topbar() -> void:
	var bar := Panel.new()
	bar.rect_position = Vector2(0, 0)
	bar.rect_size = Vector2(1280, 44)
	add_child(bar)

	_gold_label = Label.new()
	_gold_label.rect_position = Vector2(16, 12)
	bar.add_child(_gold_label)

	_timber_label = Label.new()
	_timber_label.rect_position = Vector2(160, 12)
	bar.add_child(_timber_label)

	_objective_label = Label.new()
	_objective_label.rect_position = Vector2(320, 12)
	_objective_label.rect_size = Vector2(940, 24)
	bar.add_child(_objective_label)

func _on_resources_changed(gold: int, timber: int) -> void:
	_gold_label.text = "Gold: %d" % gold
	_timber_label.text = "Timber: %d" % timber

func _on_objective_updated(text: String) -> void:
	_objective_label.text = "Objective: " + text

# --------------------------------------------------------- selection panel
func _build_selection_panel() -> void:
	_selection_panel = Panel.new()
	_selection_panel.rect_position = Vector2(0, 566)
	_selection_panel.rect_size = Vector2(420, 154)
	add_child(_selection_panel)

	_selection_label = Label.new()
	_selection_label.rect_position = Vector2(12, 8)
	_selection_label.rect_size = Vector2(396, 60)
	_selection_label.autowrap = true
	_selection_panel.add_child(_selection_label)
	_selection_label.text = "No selection"

func _process(_delta: float) -> void:
	_update_selection_label()
	if not _hero_bound and GameManager.hero:
		_bind_hero(GameManager.hero)
	if _hero_bound and is_instance_valid(_hero):
		_update_hero_bars()
	if _selection_box_rect != null:
		update()

func _draw() -> void:
	if _selection_box_rect != null:
		draw_rect(_selection_box_rect, Color(1, 1, 0.3, 0.25), true)
		draw_rect(_selection_box_rect, Color(1, 1, 0.3, 0.8), false, 1.5)

func set_selection_box(rect) -> void:
	_selection_box_rect = rect
	update()

func _update_selection_label() -> void:
	var units: Array = SelectionManager.get_player_selected()
	if units.empty():
		return
	if units.size() == 1 and is_instance_valid(units[0]):
		var u = units[0]
		_selection_label.text = "%s\nHP: %d / %d" % [u.unit_name, int(u.health), int(u.max_health)]
	else:
		_selection_label.text = "%d units selected" % units.size()

func show_building(building) -> void:
	for b in _train_buttons:
		b.queue_free()
	_train_buttons.clear()
	if building == null:
		_selection_label.text = "No selection"
		return
	_selection_label.text = "%s\nHP: %d / %d" % [building.building_name, int(building.health), int(building.max_health)]
	var y := 70
	for opt in building.train_options:
		var btn := Button.new()
		btn.text = "%s (G:%d T:%d)" % [opt.name, opt.cost_gold, opt.cost_timber]
		btn.rect_position = Vector2(12, y)
		btn.rect_size = Vector2(396, 28)
		btn.connect("pressed", self, "_on_train_pressed", [building, opt.key])
		_selection_panel.add_child(btn)
		_train_buttons.append(btn)
		y += 34

func _on_train_pressed(building, key: String) -> void:
	if is_instance_valid(building):
		building.queue_unit(key)

# -------------------------------------------------------------- hero panel
func _build_hero_panel() -> void:
	_hero_panel = Panel.new()
	_hero_panel.rect_position = Vector2(860, 566)
	_hero_panel.rect_size = Vector2(420, 154)
	add_child(_hero_panel)

	_hero_title = Label.new()
	_hero_title.rect_position = Vector2(12, 6)
	_hero_panel.add_child(_hero_title)

	_hero_hp_bg = ColorRect.new()
	_hero_hp_bg.rect_position = Vector2(12, 28)
	_hero_hp_bg.rect_size = Vector2(396, 10)
	_hero_hp_bg.color = Color(0.1, 0.1, 0.1)
	_hero_panel.add_child(_hero_hp_bg)

	_hero_hp_fg = ColorRect.new()
	_hero_hp_fg.rect_position = Vector2(12, 28)
	_hero_hp_fg.rect_size = Vector2(396, 10)
	_hero_hp_fg.color = Color(0.2, 0.85, 0.3)
	_hero_panel.add_child(_hero_hp_fg)

	_hero_mp_bg = ColorRect.new()
	_hero_mp_bg.rect_position = Vector2(12, 42)
	_hero_mp_bg.rect_size = Vector2(396, 8)
	_hero_mp_bg.color = Color(0.1, 0.1, 0.1)
	_hero_panel.add_child(_hero_mp_bg)

	_hero_mp_fg = ColorRect.new()
	_hero_mp_fg.rect_position = Vector2(12, 42)
	_hero_mp_fg.rect_size = Vector2(396, 8)
	_hero_mp_fg.color = Color(0.25, 0.45, 0.9)
	_hero_panel.add_child(_hero_mp_fg)

	var defs := [
		{"key": "precise_shot", "label": "1) Precise Shot", "x": 12},
		{"key": "rally_cry", "label": "2) Rally Cry", "x": 148},
		{"key": "storm_of_arrows", "label": "3) Storm of Arrows", "x": 284},
	]
	for d in defs:
		var btn := Button.new()
		btn.text = d.label
		btn.rect_position = Vector2(d.x, 62)
		btn.rect_size = Vector2(128, 40)
		btn.connect("pressed", self, "_on_ability_pressed", [d.key])
		_hero_panel.add_child(btn)
		var cd_label := Label.new()
		cd_label.rect_position = Vector2(d.x, 104)
		cd_label.rect_size = Vector2(128, 40)
		cd_label.autowrap = true
		_hero_panel.add_child(cd_label)
		_ability_buttons[d.key] = {"button": btn, "label": cd_label}

func _on_ability_pressed(key: String) -> void:
	if main:
		main.activate_ability(key)

func _bind_hero(hero) -> void:
	_hero = hero
	_hero_bound = true
	hero.connect("level_up", self, "_on_hero_level_up")

func _on_hero_level_up(new_level: int) -> void:
	_dialogue_queue.append({"speaker": "Mira Ashwood", "text": "I feel stronger. Level %d." % new_level})
	_maybe_show_next_dialogue()

func _update_hero_bars() -> void:
	_hero_title.text = "%s -- Lv.%d (%d/%d XP)" % [_hero.unit_name, _hero.level, _hero.xp, _hero.xp_to_next]
	_hero_hp_fg.rect_size.x = 396 * clamp(_hero.health / _hero.max_health, 0.0, 1.0)
	_hero_mp_fg.rect_size.x = 396 * clamp(_hero.mana / _hero.max_mana, 0.0, 1.0)
	for key in _ability_buttons.keys():
		var entry = _ability_buttons[key]
		var cd: float = _hero.cooldowns[key]
		if cd > 0:
			entry.label.text = "%.1fs" % cd
		elif _hero.mana < _hero.COSTS[key]:
			entry.label.text = "need mana"
		else:
			entry.label.text = "ready"

# ---------------------------------------------------------------- dialogue
func _build_dialogue_panel() -> void:
	_dialogue_panel = Panel.new()
	_dialogue_panel.rect_position = Vector2(240, 470)
	_dialogue_panel.rect_size = Vector2(800, 84)
	_dialogue_panel.visible = false
	add_child(_dialogue_panel)

	_dialogue_speaker = Label.new()
	_dialogue_speaker.rect_position = Vector2(12, 6)
	_dialogue_panel.add_child(_dialogue_speaker)

	_dialogue_text = Label.new()
	_dialogue_text.rect_position = Vector2(12, 28)
	_dialogue_text.rect_size = Vector2(776, 48)
	_dialogue_text.autowrap = true
	_dialogue_panel.add_child(_dialogue_text)

	var next_btn := Button.new()
	next_btn.text = "Continue"
	next_btn.rect_position = Vector2(680, 4)
	next_btn.rect_size = Vector2(110, 24)
	next_btn.connect("pressed", self, "_on_dialogue_continue")
	_dialogue_panel.add_child(next_btn)

func queue_dialogue(lines: Array) -> void:
	for l in lines:
		_dialogue_queue.append(l)
	_maybe_show_next_dialogue()

func _maybe_show_next_dialogue() -> void:
	if _dialogue_panel.visible:
		return
	if _dialogue_queue.empty():
		return
	var line = _dialogue_queue.pop_front()
	_dialogue_speaker.text = line.speaker
	_dialogue_text.text = line.text
	_dialogue_panel.visible = true

func _on_dialogue_continue() -> void:
	_dialogue_panel.visible = false
	_maybe_show_next_dialogue()

# --------------------------------------------------------------- end banner
func _build_end_panel() -> void:
	_end_panel = Panel.new()
	_end_panel.rect_position = Vector2(390, 260)
	_end_panel.rect_size = Vector2(500, 200)
	_end_panel.visible = false
	add_child(_end_panel)

	_end_title = Label.new()
	_end_title.rect_position = Vector2(20, 20)
	_end_panel.add_child(_end_title)

	_end_text = Label.new()
	_end_text.rect_position = Vector2(20, 60)
	_end_text.rect_size = Vector2(460, 100)
	_end_text.autowrap = true
	_end_panel.add_child(_end_text)

func show_end_banner(title: String, text: String) -> void:
	_end_title.text = title
	_end_text.text = text
	_end_panel.visible = true
