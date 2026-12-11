extends StaticBody2D
## Key-checked door: unlock first, then interact again to travel.
signal travel_requested(scene_path: String, arrival: Vector2)
var player: Node2D
var record: Dictionary
var door_id: String
var required_recovered: int = 0
var required_key: String
var interaction_distance: float = 90.0
var unlocked: bool = false
var lock_message: bool = false
var label: Label
var collision: CollisionShape2D

func _ready() -> void:
	door_id = str(record.id)
	required_key = str(record.required_key)
	collision_layer = 1
	collision_mask = 0
	collision = CollisionShape2D.new()
	var rectangle = RectangleShape2D.new()
	rectangle.size = Vector2(72,22)
	collision.shape = rectangle
	add_child(collision)
	label = Label.new()
	var offset = record.get("label_offset",[-170,-165])
	label.position = Vector2(float(offset[0]),float(offset[1]))
	label.size = Vector2(280,90)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size",18)
	add_child(label)
	unlocked = bool(record.get("always_open",false)) or RunState.unlocked_doors.has(door_id)
	collision.set_deferred("disabled",unlocked)
	refresh_label()

func is_player_near() -> bool:
	return is_instance_valid(player) and global_position.distance_to(player.global_position) <= interaction_distance

func interact() -> bool:
	if RunState.defeated or not is_player_near():
		return false
	if not extra_requirement_message().is_empty():
		lock_message = true
		refresh_label()
		return true
	if RunState.total_recovered < required_recovered:
		lock_message = true
		refresh_label()
		return true
	if unlocked:
		var arrival = record.arrival_position
		travel_requested.emit(str(record.target_scene),Vector2(float(arrival[0]),float(arrival[1])))
		return true
	if not unlocked:
		unlocked = RunState.unlock_door(door_id, required_key, required_recovered)
		lock_message = not unlocked
		collision.set_deferred("disabled",unlocked)
	refresh_label()
	queue_redraw()
	return true # Consume one E press whether unlocking succeeds or fails.

func _process(_delta: float) -> void:
	if not is_player_near():
		lock_message = false
	refresh_label()

func refresh_label() -> void:
	var extra = extra_requirement_message()
	collision.set_deferred("disabled", unlocked and extra.is_empty())
	if not extra.is_empty():
		label.text = str(record.name) + " — LOCKED\n" + extra
		queue_redraw()
		return
	if unlocked and RunState.total_recovered >= required_recovered:
		label.text = str(record.name) + "\n" + str(record.unlocked_message)
	else:
		var has_key = RunState.collected_keys.has(required_key)
		var enough = RunState.total_recovered >= required_recovered
		var reason = "Requires VIP key"
		if not has_key and not enough:
			reason = "Needs key + $%d recovered" % required_recovered
		elif not enough:
			reason = "Recover $%d more ($%d/$%d)" % [required_recovered-RunState.total_recovered,RunState.total_recovered,required_recovered]
		elif is_player_near():
			reason = "E: unlock with VIP key" if has_key else "Defeat bouncer; collect key"
		label.text = str(record.name) + " — LOCKED\n" + reason

func _draw() -> void:
	draw_rect(Rect2(-40,-118,80,118),Color("c992dd"),false,5)
	draw_rect(Rect2(-35,-113,70,113),Color("15101f"))
	if not unlocked or not extra_requirement_message().is_empty():
		draw_rect(Rect2(-31,-110,62,110),Color("54305f"))
		draw_circle(Vector2(20,-55),5,Color("ffd575"))
		draw_rect(Rect2(-9,-69,18,17),Color("ffd575"))
	else:
		draw_rect(Rect2(40,-110,14,110),Color("54305f"))
		draw_line(Vector2(-20,-40),Vector2(-5,-23),Color("8affdf"),5)
		draw_line(Vector2(-5,-23),Vector2(23,-65),Color("8affdf"),5)

func extra_requirement_message() -> String:
	# These optional data fields leave existing main-floor and return doors alone.
	for key_id in record.get("required_collected_keys",{}):
		if not RunState.collected_keys.has(str(key_id)):
			return str(record.required_collected_keys[key_id])
	var flags = record.get("required_story_flags",{})
	var briefing = str(record.get("briefing_flag",""))
	if not briefing.is_empty() and not RunState.story_flags.has(briefing):
		return str(record.get("briefing_message","Talk to your guide first"))
	var total = 0
	for reward_id in record.get("earnings_reward_ids",[]):
		total += int(RunState.rewarded_ids.get(str(reward_id),{}).get("amount",0))
	var required = int(record.get("required_local_earnings",0))
	if total < required:
		return "Earn $%d more from VIP customers" % (required-total)
	var enemy = str(record.get("required_enemy_id",""))
	if not enemy.is_empty() and not RunState.defeated_enemies.has(enemy):
		return str(record.get("required_enemy_message","Defeat the guard first"))
	for flag in flags:
		if not RunState.story_flags.has(str(flag)):
			return str(flags[flag])
	var rewards = record.get("required_reward_ids",{})
	for reward_id in rewards:
		if not RunState.rewarded_ids.has(str(reward_id)):
			return str(rewards[reward_id])
	return ""
