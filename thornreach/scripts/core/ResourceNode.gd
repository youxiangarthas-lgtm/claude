extends StaticBody2D
# A harvestable timber grove or gold vein. Villagers deplete it over time.

export var resource_type := "timber" # "timber" or "gold"
export var amount := 500
export var body_color := Color(0.3, 0.5, 0.2)
export var radius := 14.0

func _ready() -> void:
	add_to_group("resource_nodes")
	_build_visual()

func _build_visual() -> void:
	var poly := Polygon2D.new()
	var pts := PoolVector2Array()
	for i in range(6):
		var ang := TAU * float(i) / 6.0
		pts.append(Vector2(cos(ang), sin(ang)) * radius)
	poly.polygon = pts
	poly.color = body_color
	add_child(poly)

	var label := Label.new()
	label.text = "T" if resource_type == "timber" else "G"
	label.rect_position = Vector2(-4, -9)
	add_child(label)

func harvest(amount_requested: int) -> int:
	var taken: int = min(amount_requested, amount)
	amount -= taken
	if amount <= 0:
		queue_free()
	return taken
