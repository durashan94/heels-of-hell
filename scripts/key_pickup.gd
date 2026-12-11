extends Node2D
## A floor key uses the same feet-based collection idea as earnings.
var player: Node2D
var key_id: String = "vip_key"
var display_name: String = "VIP KEY"
var collect_distance: float = 38.0

func _ready() -> void:
	var label = Label.new()
	label.position = Vector2(-110,-48)
	label.size = Vector2(220,38)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.text = "%s\nWalk heels into ring" % display_name
	label.add_theme_font_size_override("font_size",18)
	add_child(label)

func _physics_process(_delta: float) -> void:
	if RunState.collected_keys.has(key_id):
		queue_free()
		return
	if is_instance_valid(player) and global_position.distance_to(player.global_position) <= collect_distance:
		if RunState.collect_key(key_id):
			queue_free()

func _draw() -> void:
	draw_arc(Vector2.ZERO, collect_distance,0,TAU,48,Color("ffd575"),2)
	draw_arc(Vector2(-12,-3),9,0,TAU,24,Color("ffe9a3"),5)
	draw_line(Vector2(-3,-3),Vector2(22,-3),Color("ffe9a3"),5)
	draw_line(Vector2(14,-3),Vector2(14,6),Color("ffe9a3"),5)
	draw_line(Vector2(22,-3),Vector2(22,6),Color("ffe9a3"),5)
