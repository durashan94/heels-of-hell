extends Node2D
## A safe person: no collision object, no attacks and no damage method.
var is_pole_dancing: bool = false
var pose_clock: float = 0
var celebration_flag: String = ""
var celebration_dialogue: Dictionary = {}
var held_hostage: bool = false
var hair_style: String = "bob"
var hair_color: Color = Color("21171b")
var hair_accent_color: Color = Color("6b435b")
var player: Node2D
var role: String = "dancer"
var conversation_flag: String = ""
var wakes_bouncer: bool = false
var guides_player: bool = false
var outfit_color: Color = Color("55b8df")
var interaction_distance: float = 75.0
var display_name: String = "Dancer"
var dialogue_record: Dictionary = {}
var victory_dialogue: Dictionary = {}
var after_briefing_dialogue: Dictionary = {}
var watched_enemy_id: String = "main_floor_bouncer"
var label: Label
var cast_art = preload("res://scripts/cast_art.gd").new()

func _ready() -> void:
	cast_art.setup("dancers",display_name)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	label = Label.new()
	label.position = Vector2(-125,-168)
	label.size = Vector2(250,60)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size",17)
	add_child(label)

func is_player_near() -> bool:
	return is_instance_valid(player) and global_position.distance_to(player.global_position) <= interaction_distance

func _process(_delta: float) -> void:
	if is_pole_dancing:
		pose_clock += _delta
		queue_redraw()
	var prompt = "Dancer • E: talk" if is_player_near() else "Dancer"
	if guides_player and not RunState.story_flags.has("dancer_spoken") and not RunState.defeated_enemies.has(watched_enemy_id):
		prompt = "Your girl • E: talk nearby"
	if held_hostage:
		prompt = "SAFE • E: talk" if RunState.defeated_enemies.has(watched_enemy_id) else "HELD HERE • Help me!"
	if is_pole_dancing:
		prompt = "Victory dance!"
	label.text = "FRIENDLY %s\n%s" % [display_name,prompt]

func _draw() -> void:
	if cast_art.available():
		draw_circle(Vector2.ZERO,18,Color("183b3b"))
		if is_pole_dancing:
			draw_set_transform(Vector2.ZERO,-0.12+sin(pose_clock*2.5)*0.1)
		cast_art.draw_body(self)
		draw_set_transform(Vector2.ZERO)
		cast_art.draw_friend_marker(self)
		return
	if is_pole_dancing:
		draw_set_transform(Vector2.ZERO,-0.12+sin(pose_clock*2.5)*0.1)
	draw_circle(Vector2.ZERO,18,Color("183b3b"))
	# Hair behind the body, then fringe above the face. All art is placeholder.
	if hair_style == "long":
		draw_rect(Rect2(-17,-105,34,34),hair_color)
		draw_line(Vector2(13,-105),Vector2(15,-73),hair_accent_color,5)
	elif hair_style == "bob":
		draw_rect(Rect2(-16,-107,32,23),hair_color)
	else:
		draw_circle(Vector2(0,-117),10,hair_color)
	draw_line(Vector2(-7,-42),Vector2(-21,-18) if is_pole_dancing else Vector2(-10,-7),Color("7d5140"),8)
	draw_line(Vector2(7,-42),Vector2(16,-14) if is_pole_dancing else Vector2(10,-7),Color("7d5140"),8)
	# Adult dancers wear opaque two-piece stage outfits with a visible midriff.
	draw_colored_polygon(PackedVector2Array([Vector2(-13,-84),Vector2(13,-84),Vector2(9,-61),Vector2(14,-42),Vector2(-14,-42),Vector2(-9,-61)]),Color("7d5140"))
	draw_rect(Rect2(-14,-84,28,15),outfit_color)
	draw_line(Vector2(-11,-89),Vector2(-11,-80),outfit_color,3)
	draw_line(Vector2(11,-89),Vector2(11,-80),outfit_color,3)
	draw_colored_polygon(PackedVector2Array([Vector2(-14,-50),Vector2(14,-50),Vector2(7,-40),Vector2(-7,-40)]),outfit_color)
	draw_line(Vector2(-12,-70),Vector2(12,-70),outfit_color.lightened(0.4),2)
	draw_line(Vector2(-16,-78),Vector2(-18,-112) if is_pole_dancing else Vector2(-24,-52),Color("7d5140"),7)
	draw_line(Vector2(16,-78),Vector2(-18,-82) if is_pole_dancing else Vector2(24,-52),Color("7d5140"),7)
	draw_circle(Vector2(0,-99),12,Color("7d5140"))
	draw_arc(Vector2(0,-100),13,PI,TAU,16,hair_color,7)
	draw_line(Vector2(4,-111),Vector2(13,-103),hair_accent_color,4)
	draw_rect(Rect2(-26,-19,12,6) if is_pole_dancing else Rect2(-15,-8,12,6),Color("b4e6ef"))
	draw_rect(Rect2(10,-15,12,6) if is_pole_dancing else Rect2(4,-8,12,6),Color("b4e6ef"))
	draw_colored_polygon(PackedVector2Array([Vector2(0,-135),Vector2(9,-126),Vector2(0,-117),Vector2(-9,-126)]),Color("8affdf"))

	draw_set_transform(Vector2.ZERO)

func current_dialogue() -> Dictionary:
	if is_pole_dancing and not celebration_dialogue.is_empty():
		return celebration_dialogue
	if not celebration_flag.is_empty() and RunState.story_flags.has(celebration_flag) and not celebration_dialogue.is_empty():
		return celebration_dialogue
	# Check the existing run history instead of creating a second victory flag.
	if RunState.defeated_enemies.has(watched_enemy_id):
		return victory_dialogue
	if RunState.story_flags.has("dancer_spoken") and not after_briefing_dialogue.is_empty():
		return after_briefing_dialogue
	return dialogue_record
