extends Node
# Tracks which player-controlled units are currently box/click selected.

signal selection_changed(units)

var selected_units := []

func select_units(units: Array) -> void:
	clear_selection()
	for u in units:
		if is_instance_valid(u) and u.has_method("set_selected"):
			u.set_selected(true)
			selected_units.append(u)
	emit_signal("selection_changed", selected_units)

func add_unit(u) -> void:
	if is_instance_valid(u) and not selected_units.has(u):
		u.set_selected(true)
		selected_units.append(u)
		emit_signal("selection_changed", selected_units)

func deselect(u) -> void:
	if selected_units.has(u):
		selected_units.erase(u)
		if is_instance_valid(u):
			u.set_selected(false)
		emit_signal("selection_changed", selected_units)

func clear_selection() -> void:
	for u in selected_units:
		if is_instance_valid(u):
			u.set_selected(false)
	selected_units.clear()

func get_player_selected() -> Array:
	var out := []
	for u in selected_units:
		if is_instance_valid(u):
			out.append(u)
	return out
