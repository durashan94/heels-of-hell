extends Node2D
## Ordinary cash collects at the feet; the staff bag requires an E interaction.
var guard_hint: String = "Defeat the shadow host first"
var guard_enemy_id: String = ""
var player: Node2D
var reward_id: String = ""
var amount: int = 100
var collect_distance: float = 48.0
var interact_distance: float = 80.0
var label: Label
var auto_collect: bool = true
var visual_style: String = "cash"

func _ready() -> void:
	if RunState.rewarded_ids.has(reward_id):
		queue_free()
		return
	label = Label.new()
	label.position = Vector2(-130, 52)
	label.size = Vector2(260, 55)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.text = "UNPAID EARNINGS $%d\nWalk your HEELS into the ring" % amount
	add_child(label)

func is_player_near() -> bool:
	return is_instance_valid(player) and global_position.distance_to(player.global_position) <= interact_distance

func is_guarded() -> bool:
	return not guard_enemy_id.is_empty() and not RunState.defeated_enemies.has(guard_enemy_id)

func try_collect(by_interaction: bool = false) -> bool:
	if not by_interaction and not auto_collect:
		return false
	if is_guarded():
		return false
	if not is_instance_valid(player) or is_queued_for_deletion():
		return false
	var allowed_distance = interact_distance if by_interaction else collect_distance
	if global_position.distance_to(player.global_position) > allowed_distance:
		return false
	if not RunState.award_earnings(reward_id, amount, "collectible"):
		return false
	queue_free() # Removes this running object, not a project file.
	return true

func _physics_process(_delta: float) -> void:
	try_collect()
	if is_instance_valid(label):
		var hint = "E: collect $%d" % amount if is_player_near() else "Walk your HEELS into the ring"
		label.text = "UNPAID EARNINGS $%d\n%s" % [amount, guard_hint if is_guarded() else hint]

func _draw() -> void:
	if visual_style=="staff_bag":
		draw_arc(Vector2.ZERO,collect_distance,0,TAU,64,Color("f0cf84"),2)
		draw_colored_polygon(PackedVector2Array([Vector2(-34,0),Vector2(-42,-40),Vector2(-22,-56),Vector2(22,-56),Vector2(42,-40),Vector2(34,0)]),Color("cda45e"))
		draw_arc(Vector2(0,-48),15,PI,TAU,24,Color("f5d99d"),5)
		draw_rect(Rect2(-37,-36,74,12),Color("543061"))
		draw_string(ThemeDB.fallback_font,Vector2(-30,-13),"STAFF PAY",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("2a1a30"))
		return
	draw_arc(Vector2.ZERO, collect_distance, 0, TAU, 64, Color("8de4a3"), 2.0)
	draw_rect(Rect2(-17,-10,34,20), Color("8de4a3"))
	draw_rect(Rect2(-13,-6,26,12), Color("23553c"), false, 2)
	draw_circle(Vector2.ZERO, 4, Color("23553c"))
