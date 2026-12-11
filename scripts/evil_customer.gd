extends Node2D
## Authored story antagonist, separate from the friendly paying customers.
signal transformed_at(floor_position: Vector2)
var player: Node2D
var record: Dictionary
var role: String = "evil_customer"
var label: Label
var transforming: bool = false
var remaining: float = 0
var revealed_flag: String
var cast_art = preload("res://scripts/cast_art.gd").new()

func _ready() -> void:
	cast_art.setup("reveals","guard" if record.has("preview_name") else "client")
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	revealed_flag = str(record.revealed_flag)
	label = Label.new()
	label.position = Vector2(-180,-170)
	label.size = Vector2(360,72)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size",18)
	add_child(label)
	if RunState.story_flags.has(revealed_flag):
		begin_transformation()

func is_player_near() -> bool:
	return not transforming and is_instance_valid(player) and global_position.distance_to(player.global_position) <= float(record.interaction_distance)

func begin_transformation() -> void:
	if transforming or RunState.defeated:
		return
	RunState.story_flags[revealed_flag] = true
	transforming = true
	remaining = float(record.transformation_seconds)

func _process(delta: float) -> void:
	if RunState.defeated:
		return
	if transforming:
		label.text = "%d CAPTORS REMAIN — BACK AWAY!" % int(record.get("remaining_count",4)) if record.get("returning_guards",false) else "HOSTILE REVEAL ! — BACK AWAY!\nYou think you can tell me no?"
		if not player.input_locked:
			remaining -= delta
		if remaining <= 0:
			transformed_at.emit(global_position)
			set_process(false)
			queue_free()
	else:
		if record.has("preview_name"):
			label.text = str(record.preview_name) + " ?\nWatching Nia"
		else:
			label.text = "VIP CUSTOMER ?\nE: talk" if is_player_near() else "VIP CUSTOMER ?"
	queue_redraw()

func _draw() -> void:
	if transforming:
		draw_arc(Vector2.ZERO,85,0,TAU,48,Color("ff777c"),4)
		if record.get("returning_guards",false):
			return # Re-entry warns without visually reviving the dead leader.
	draw_circle(Vector2.ZERO,20,Color("302034"))
	if cast_art.draw_body(self,transforming):
		return
	draw_rect(Rect2(-19,-85,38,65),Color("6c284a") if transforming else Color(record.get("coat_color","36344d")))
	draw_circle(Vector2(0,-101),14,Color("925e56"))
	for side in [-1,1]:
		var x = float(side)*12
		draw_line(Vector2(x,-22),Vector2(x,0),Color("292334"),10)
		draw_line(Vector2(x*1.7,-76),Vector2(x*2,-40),Color("925e56"),8)
		if transforming:
			draw_line(Vector2(x*0.3,-103),Vector2(x*0.9,-103),Color("ff606f"),4)
			draw_line(Vector2(x,-113),Vector2(x*2,-140),Color("cfb4c7"),7)
