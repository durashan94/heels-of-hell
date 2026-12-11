extends Node2D
## Optional story encounter: refusing ends safely; confrontation reveals a monster.
signal transformed_at(floor_position: Vector2)
var player: Node2D
var record: Dictionary
var role: String = "house_mom"
var confrontation_allowed: bool = true
var transforming: bool = false
var remaining: float = 0
var label: Label
var cast_art = preload("res://scripts/cast_art.gd").new()

func _ready() -> void:
	cast_art.setup("reveals","velvet")
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	label = Label.new()
	label.position = Vector2(-180,-160)
	label.size = Vector2(300,70)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size",18)
	add_child(label)
	if RunState.story_flags.has(str(record.revealed_flag)):
		begin_transformation()

func is_player_near() -> bool:
	return not transforming and is_instance_valid(player) and global_position.distance_to(player.global_position) <= float(record.interaction_distance)

func resolve_choice(confront: bool) -> void:
	if confront and confrontation_allowed:
		begin_transformation()
	# Leave is always free: no reward, cost, damage or required progress flag.

func begin_transformation() -> void:
	if transforming or RunState.defeated:
		return
	RunState.story_flags[str(record.revealed_flag)] = true
	transforming = true
	remaining = float(record.transformation_seconds)

func _process(delta: float) -> void:
	if RunState.defeated:
		return
	if transforming:
		label.text = "HOSTILE REVEAL ! — BACK AWAY!\n%s: %s" % [str(record.display_name),str(record.transformation_line)]
		if not player.input_locked:
			remaining -= delta
		if remaining <= 0:
			transformed_at.emit(global_position)
			set_process(false)
			queue_free()
	else:
		label.text = "HOUSE MOM ? • %s\nE: talk (optional)" % str(record.display_name) if is_player_near() else ""
	queue_redraw()

func _draw() -> void:
	if transforming:
		draw_arc(Vector2.ZERO,90,0,TAU,48,Color("ff7a91"),4)
	draw_circle(Vector2.ZERO,18,Color("2a1c35"))
	if cast_art.draw_body(self,transforming):
		return
	# Upright coat/wrap silhouette, silver bun and purple heels: placeholder art.
	draw_circle(Vector2(0,-123),11,Color("c0b1c7"))
	draw_colored_polygon(PackedVector2Array([Vector2(-18,-92),Vector2(18,-92),Vector2(25,-24),Vector2(-25,-24)]),Color("55274f"))
	draw_line(Vector2(-17,-84),Vector2(-29,-49),Color("91624b"),8)
	draw_line(Vector2(17,-84),Vector2(29,-49),Color("91624b"),8)
	draw_circle(Vector2(0,-107),14,Color("91624b"))
	draw_arc(Vector2(0,-108),14,PI,TAU,16,Color("c0b1c7"),6)
	draw_line(Vector2(-14,-85),Vector2(12,-58),Color("c68aa8"),3)
	draw_line(Vector2(-20,-57),Vector2(20,-57),Color("d0a75b"),3)
	for side in [-1,1]:
		var x = float(side)*10
		draw_line(Vector2(x,-24),Vector2(x,-6),Color("91624b"),7)
		draw_rect(Rect2(x-5,-6,13,4),Color("ad76d0"))
		if transforming:
			draw_line(Vector2(x*0.3,-109),Vector2(x*0.9,-109),Color("ff5f91"),4)
			draw_line(Vector2(x,-120),Vector2(x*2,-143),Color("ddbdd5"),6)
