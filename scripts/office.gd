extends "res://scripts/room.gd"
## The final room inherits the working player, shooting, doors and retry screens.
const ManagerScript = preload("res://scripts/manager.gd")
const NiaVictoryScript = preload("res://scripts/nia_victory.gd")
const PayClosetScript = preload("res://scripts/pay_closet.gd")
const VictoryCelebrationScript = preload("res://scripts/victory_celebration.gd")
var final_enemies: Array[CharacterBody2D] = []
var manager: CharacterBody2D
var manager_arrival_active: bool = false
var manager_arrival_remaining: float = 0
var final_ui: CanvasLayer
var encounter_status: Label
var action_prompt: Label
var exit_marker: Node2D
var reveal_remaining: float = 0
var reveal_kind: String = ""
var results: CanvasLayer
var escaped: bool = false
var manager_dialogue_pending: bool = false
var manager_dialogue_auto_shown: bool = false
var nia_victory: Node2D
var pay_closet: StaticBody2D

func area_record() -> Dictionary:
	return settings.office

func _ready() -> void:
	super._ready()
	RunState.set_progress_checkpoint("res://scenes/office.tscn",Vector2(200,450),"MANAGER’S OFFICE")
	build_final_ui()
	build_pay_closet()
	player.z_index = 20
	for dancer in dancers:
		dancer.z_index = 5
	for record in settings.office.customers:
		if not RunState.defeated_enemies.has(str(record.id)):
			final_enemies.append(make_enemy(record,false))
	for enemy in final_enemies:
		enemy.pack_members = final_enemies
	prepare_manager()
	if customers_cleared():
		build_manager()
	if manager_cleared():
		# A collected bag implies an open closet, but celebration has its own flag.
		if RunState.rewarded_ids.has(str(settings.office.withheld_earnings.id)):
			RunState.story_flags[str(settings.office.pay_closet.opened_flag)] = true
			pay_closet.opened = true
			pay_closet.queue_redraw()
		restore_final_reward()
	refresh_final_ui()

func build_opening_thought() -> void:
	opening_thought = CanvasLayer.new()
	opening_thought.set_script(ThoughtBubbleScript)
	opening_thought.continue_text = "Continue  [Enter]"
	opening_thought.continued.connect(finish_opening_thought)
	add_child(opening_thought)
	if not RunState.story_flags.has("office_intro_seen"):
		player.input_locked = true
		opening_thought.open_thought(str(settings.office.opening_thought))

func finish_opening_thought() -> void:
	RunState.story_flags["office_intro_seen"] = true
	player.input_locked = false
	player.shot_pending = false
	# The player chooses when to approach the carpet; no immediate ambush.

func finish_customer_dialogue(accepted: bool) -> void:
	if manager_dialogue_pending:
		manager_dialogue_pending = false
		active_friendly = null
		player.input_locked = false
		player.shot_pending = false
		begin_reveal("manager")
		return
	super.finish_customer_dialogue(accepted)

func leave_dialogue_without_choice() -> void:
	manager_dialogue_pending = false
	super.leave_dialogue_without_choice()

func make_enemy(record: Dictionary, boss: bool) -> CharacterBody2D:
	var enemy = CharacterBody2D.new()
	enemy.set_script(ManagerScript if boss else BouncerScript)
	enemy.player = player
	enemy.enemy_id = str(record.id)
	enemy.display_name = str(record.name)
	enemy.activation_story_flag = "office_manager_awake" if boss else "office_customers_awake"
	enemy.max_health = int(record.health)
	enemy.speed = float(record.speed)
	enemy.attack_damage = int(record.damage)
	enemy.attack_range = float(record.range)
	enemy.windup_seconds = float(record.warning)
	enemy.recovery_seconds = float(record.recovery)
	enemy.strike_seconds = .22
	enemy.protection_seconds = float(settings.player.hit_protection_seconds)
	enemy.coat_color = Color(record.coat)
	enemy.practice_area = Rect2(60,200,1160,500)
	enemy.position = Vector2(record.spawn[0],record.spawn[1])
	enemy.obstacles.append_array(tables)
	if boss:
		enemy.charge_warning = float(record.charge_warning)
		enemy.charge_seconds = float(record.charge_seconds)
		enemy.charge_speed = float(record.charge_speed)
		enemy.charge_damage = int(record.charge_damage)
	enemy.defeated_at.connect(final_enemy_defeated.bind(boss))
	add_child(enemy)
	# Fixed status text replaces large moving paragraphs. Symbols remain overhead.
	enemy.label.hide()
	var marker = Label.new()
	marker.text = "BOSS !" if boss else "!"
	marker.position = Vector2(-20,-190 if boss else -165)
	marker.add_theme_font_size_override("font_size",23)
	enemy.add_child(marker)
	return enemy

func customers_cleared() -> bool:
	for record in settings.office.customers:
		if not RunState.defeated_enemies.has(str(record.id)):
			return false
	return true

func manager_cleared() -> bool:
	return RunState.defeated_enemies.has(str(settings.office.manager.id))

func prepare_manager() -> void:
	if manager_cleared() or is_instance_valid(manager):
		return
	manager = make_enemy(settings.office.manager,true)
	manager.hide()
	manager.process_mode = Node.PROCESS_MODE_DISABLED
	manager.collision_layer = 0

func build_manager() -> void:
	prepare_manager()
	if not is_instance_valid(manager) or manager.visible or manager_arrival_active:
		return
	if RunState.story_flags.has("office_manager_arrived"):
		finish_manager_arrival()
		return
	manager_arrival_active = true
	manager_arrival_remaining = float(settings.office.manager_arrival.seconds)
	var destination = manager.position
	manager.position = destination+Vector2(0,-28)
	manager.modulate.a = 0
	manager.show()
	var tween = create_tween().set_parallel(true)
	tween.tween_property(manager,"position",destination,manager_arrival_remaining)
	tween.tween_property(manager,"modulate:a",1.0,manager_arrival_remaining)
	tween.finished.connect(finish_manager_arrival)

func finish_manager_arrival() -> void:
	manager_arrival_active = false
	manager_arrival_remaining = 0
	if not is_instance_valid(manager) or RunState.defeated:
		return
	manager.show()
	manager.modulate.a = 1
	manager.collision_layer = 2
	manager.process_mode = Node.PROCESS_MODE_INHERIT
	RunState.story_flags["office_manager_arrived"] = true
	# Let construction/arrival finish before opening a safe conversation.
	call_deferred("try_automatic_manager_dialogue")

func try_automatic_manager_dialogue() -> void:
	if manager_dialogue_auto_shown or manager_cleared() or not customers_cleared(): return
	if RunState.story_flags.has("office_manager_awake") or not reveal_kind.is_empty(): return
	if not is_instance_valid(manager) or not manager.visible or manager_arrival_active: return
	if RunState.defeated or escaped or player.input_locked or room_transition_active: return
	if opening_thought.is_open or dialogue_box.is_open or restart_confirmation.visible: return
	if is_instance_valid(test_menu) and test_menu.visible: return
	if is_instance_valid(bar) and bar.menu_open: return
	open_manager_dialogue()

func open_manager_dialogue() -> void:
	manager_dialogue_auto_shown = true
	player.input_locked = true
	player.shot_pending = false
	manager_dialogue_pending = true
	dialogue_box.show_conversation(settings.office.manager_dialogue,manager.cast_art.art_id())

func final_enemy_defeated(_spot: Vector2, boss: bool) -> void:
	if boss:
		# Defeat unlocks the closet; collecting its bag starts the celebration.
		pass
	elif customers_cleared():
		# Existing take_damage marks the enemy defeated before emitting this signal.
		call_deferred("build_manager")

func restore_final_reward() -> void:
	if not RunState.story_flags.has(str(settings.office.pay_closet.opened_flag)):
		return
	var record = settings.office.withheld_earnings
	if RunState.rewarded_ids.has(str(record.id)) or is_instance_valid(money_pickup):
		return
	money_pickup = Node2D.new()
	money_pickup.set_script(MoneyPickupScript)
	money_pickup.player = player
	money_pickup.reward_id = str(record.id)
	money_pickup.amount = int(record.amount)
	money_pickup.auto_collect = bool(record.get("auto_collect",false))
	money_pickup.visual_style = str(record.get("visual_style","staff_bag"))
	money_pickup.z_index = 1
	money_pickup.position = Vector2(record.position[0],record.position[1])
	add_child(money_pickup)
	money_pickup.label.hide()

func begin_reveal(kind: String) -> void:
	reveal_kind = kind
	reveal_remaining = float(settings.office.reveal_seconds)
	# Move freely during the warning, while enemies cannot yet attack.

func _process(delta: float) -> void:
	super._process(delta)
	if not is_instance_valid(final_ui):
		return
	if escaped or RunState.defeated:
		return
	if manager_arrival_active:
		manager_arrival_remaining = maxf(0,manager_arrival_remaining-delta)
	try_automatic_manager_dialogue()
	update_nia_victory()
	if not room_transition_active and not player.input_locked:
		if reveal_remaining>0:
			reveal_remaining = maxf(0,reveal_remaining-delta)
			if reveal_remaining==0:
				RunState.story_flags["office_manager_awake" if reveal_kind=="manager" else "office_customers_awake"] = true
				reveal_kind = ""
		elif RunState.story_flags.has("office_intro_seen") and not customers_cleared() and not RunState.story_flags.has("office_customers_awake"):
			if player.position.x >= float(settings.office.ambush_trigger_x) or RunState.story_flags.has("office_ambush_started"):
				RunState.story_flags["office_ambush_started"] = true
				begin_reveal("customers")
	refresh_final_ui()

func _unhandled_input(event: InputEvent) -> void:
	if escaped:
		return
	if nia_victory_active():
		if event.is_action_pressed("confirm_purchase") and not event.is_echo():
			nia_victory.finish()
		elif event.is_action_pressed("open_test_menu"):
			super._unhandled_input(event)
		return
	super._unhandled_input(event)
	if RunState.defeated or player.input_locked or room_transition_active or changing_room or (is_instance_valid(test_menu) and test_menu.visible):
		return
	if event.is_action_pressed("interact") and not event.is_echo():
		if is_instance_valid(pay_closet) and pay_closet.is_player_near():
			open_pay_closet()
			return
		if is_instance_valid(manager) and manager.visible and customers_cleared() and not manager_arrival_active and not RunState.story_flags.has("office_manager_awake") and reveal_kind.is_empty() and player.position.distance_to(manager.position)<150:
			open_manager_dialogue()
		elif player.position.distance_to(exit_position())<90 and escape_ready():
			show_results()

func current_objective() -> String:
	if RunState.defeated or not is_instance_valid(opening_thought) or opening_thought.is_open or dialogue_box.is_open:
		return ""
	if nia_victory_active():
		return "Heading to the dance floor with Nia" if nia_victory.phase=="walking" else "We did it — celebrate with Nia"
	if not customers_cleared():
		if not RunState.story_flags.has("office_ambush_started") and not RunState.story_flags.has("office_customers_awake"):
			return "Approach the guarded carpet when ready"
		var remaining = 0
		for record in settings.office.customers:
			if not RunState.defeated_enemies.has(str(record.id)):
				remaining += 1
		return "Defeat the supernatural customers — %d remaining" % remaining
	if manager_arrival_active:
		return "The manager is stepping out — stay ready"
	if not manager_cleared():
		if RunState.story_flags.has("office_manager_awake"): return "Defeat the manager"
		if reveal_kind=="manager": return "Back away — the manager is about to attack"
		return "E: confront the manager when ready" if manager_dialogue_auto_shown else "The manager wants a word"
	if not RunState.story_flags.has(str(settings.office.pay_closet.opened_flag)):
		return "Open the staff-pay closet by the right wall"
	if not RunState.rewarded_ids.has(str(settings.office.withheld_earnings.id)):
		return "Collect the staff earnings bag · your share: $%d" % int(settings.office.withheld_earnings.amount)
	if not RunState.story_flags.has(str(settings.office.nia_victory.completed_flag)):
		return "Celebrate recovering everyone’s earnings with Nia"
	return "Reach the exit · E: escape"

func exit_position() -> Vector2:
	var spot = settings.office.exit_position
	return Vector2(spot[0],spot[1])

func escape_ready() -> bool:
	return manager_cleared() and RunState.rewarded_ids.has(str(settings.office.withheld_earnings.id)) and RunState.story_flags.has(str(settings.office.nia_victory.completed_flag)) and not nia_victory_active() and RunState.total_recovered>=int(settings.office.escape_goal)

func build_final_ui() -> void:
	final_ui = CanvasLayer.new()
	final_ui.layer = 10
	add_child(final_ui)
	encounter_status = Label.new()
	encounter_status.position = Vector2(340,195)
	encounter_status.size = Vector2(880,92)
	encounter_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	encounter_status.add_theme_font_size_override("font_size",18)
	encounter_status.add_theme_color_override("font_outline_color",Color("110d1b"))
	encounter_status.add_theme_constant_override("outline_size",6)
	encounter_status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	final_ui.add_child(encounter_status)
	action_prompt = Label.new()
	action_prompt.position = Vector2(320,725)
	action_prompt.size = Vector2(900,28)
	action_prompt.add_theme_font_size_override("font_size",18)
	final_ui.add_child(action_prompt)
	exit_marker = Node2D.new()
	exit_marker.position = exit_position()
	add_child(exit_marker)
	exit_marker.draw.connect(func():
		exit_marker.draw_rect(Rect2(-35,-115,70,115),Color("38243f"))
		exit_marker.draw_rect(Rect2(-35,-115,70,115),Color("b990cf"),false,4)
		exit_marker.draw_line(Vector2(-20,-60),Vector2(20,-60),Color("b9f5db"),4)
		exit_marker.draw_line(Vector2(20,-60),Vector2(5,-75),Color("b9f5db"),4)
	)

func refresh_final_ui() -> void:
	for dancer in dancers:
		dancer.label.hide()
	vip_door.label.visible = vip_door.is_player_near()
	action_prompt.text = ""
	encounter_status.text = ""
	if opening_thought.is_open or dialogue_box.is_open or RunState.defeated:
		return
	if nia_victory_active():
		action_prompt.text = "Nia’s victory celebration · Enter: finish celebration"
		return
	if manager_arrival_active:
		encounter_status.text = str(settings.office.manager_arrival.line)
		action_prompt.text = "Keep moving — approach him after his entrance to confront him"
		return
	if reveal_remaining>0:
		encounter_status.text = (str(settings.office.customer_reveal) if reveal_kind=="customers" else "The manager transforms! Back away before he attacks.")+"\nAttacks begin in %.1fs" % reveal_remaining
	else:
		var lines: Array[String] = []
		var enemies = final_enemies.duplicate()
		if is_instance_valid(manager):
			enemies.append(manager)
		for enemy in enemies:
			if not is_instance_valid(enemy) or not enemy.visible or enemy.health<=0:
				continue
			var warning = {"windup":"SLAM PREPARING — leave circle", "strike":"SLAM!", "recovery":"Recovering", "chase":"Pursuing"}.get(enemy.phase,"")
			if not RunState.story_flags.has(enemy.activation_story_flag):
				warning = "E: confront nearby" if enemy==manager else "Waiting"
			if enemy==manager and not manager.charge_phase.is_empty():
				warning = "RUSH WARNING — move off the line" if manager.charge_phase=="warning" else "RUSH!"
			lines.append("! %s %d/%d · %s" % [enemy.display_name,enemy.health,enemy.max_health,warning])
		encounter_status.text = "\n".join(lines)
	if manager_cleared() and RunState.rewarded_ids.has(str(settings.office.withheld_earnings.id)):
		encounter_status.text = str(settings.office.pay_closet.collected_line) % int(settings.office.withheld_earnings.amount)
	if is_instance_valid(money_pickup) and not money_pickup.is_queued_for_deletion() and money_pickup.is_player_near():
		action_prompt.text = "E: take staff-pay bag · your share: $%d + their sealed envelopes" % money_pickup.amount
	elif is_instance_valid(pay_closet) and pay_closet.is_player_near():
		action_prompt.text = "Staff-pay closet: collected" if RunState.rewarded_ids.has(str(settings.office.withheld_earnings.id)) else ("E: open staff-pay closet" if closet_ready() else "STAFF PAY LOCKED · defeat the manager first")
	elif player.position.distance_to(exit_position())<100:
		action_prompt.text = "E: escape" if escape_ready() else "EXIT LOCKED · defeat the manager and collect the released earnings"
	elif is_instance_valid(manager) and manager.visible and customers_cleared() and not manager_arrival_active and not RunState.story_flags.has("office_manager_awake") and reveal_kind.is_empty() and player.position.distance_to(manager.position)<150:
		action_prompt.text = "E: confront the manager"
	elif is_instance_valid(nearest_friendly()):
		action_prompt.text = "E: talk to Nia (optional)"

func show_results() -> void:
	if escaped or not escape_ready():
		return
	escaped = true
	RunState.finish_run()
	player.input_locked = true
	player.shot_pending = false
	results = CanvasLayer.new()
	results.layer = 250
	add_child(results)
	var shade = ColorRect.new()
	shade.color = Color("130d20")
	shade.size = Vector2(1280,800)
	results.add_child(shade)
	var celebration = Node2D.new()
	celebration.name = "VictoryCelebration"
	celebration.set_script(VictoryCelebrationScript)
	celebration.source_player = player
	shade.add_child(celebration)
	var headline = Label.new()
	headline.position = Vector2(100,55)
	headline.size = Vector2(1080,65)
	headline.text = str(settings.office.victory.headline)
	headline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	headline.add_theme_font_size_override("font_size",48)
	headline.add_theme_color_override("font_color",Color("f2ca81"))
	shade.add_child(headline)
	var cheer = Label.new()
	cheer.position = Vector2(100,135)
	cheer.size = Vector2(1080,70)
	cheer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cheer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cheer.add_theme_font_size_override("font_size",23)
	cheer.text = str(settings.office.victory.cheer)
	shade.add_child(cheer)
	var score_panel = Panel.new()
	score_panel.position = Vector2(625,265)
	score_panel.size = Vector2(550,360)
	var style = StyleBoxFlat.new()
	style.bg_color = Color("25172f")
	style.border_color = Color("c88cde")
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	score_panel.add_theme_stylebox_override("panel",style)
	shade.add_child(score_panel)
	var message = Label.new()
	message.name = "EarningsSummary"
	message.position = Vector2(24,25)
	message.size = Vector2(502,310)
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message.add_theme_font_size_override("font_size",23)
	message.text = "%s\n\nTotal earnings recovered: $%d\nSpent on supplies: $%d\nMoney taken home: $%d\nCompletion time: %s" % [str(settings.office.victory.tagline),RunState.total_recovered,RunState.total_spent,RunState.available_money,RunState.format_run_time(RunState.elapsed_seconds)]
	message.text += "\nStaff envelopes: with Nia"
	if RunState.test_run:
		message.text += "\nTEST RUN — not eligible for best time"
	else:
		message.text += "\nPersonal best: %s%s" % [RunState.format_run_time(RunState.best_normal_seconds)," — NEW BEST!" if RunState.new_best_this_run else ""]
		if not RunState.best_time_save_ok:
			message.text += "\nBest time kept for this session only"
	score_panel.add_child(message)
	var again = Button.new()
	again.text = "Play again — new run"
	again.position = Vector2(650,650)
	again.size = Vector2(380,60)
	again.pressed.connect(func():
		RunState.reset_run()
		get_tree().change_scene_to_file("res://scenes/room.tscn")
	)
	shade.add_child(again)


func nia_victory_active() -> bool:
	return is_instance_valid(nia_victory) and nia_victory.active

func update_nia_victory() -> void:
	if not manager_cleared() or not RunState.rewarded_ids.has(str(settings.office.withheld_earnings.id)) or RunState.story_flags.has(str(settings.office.nia_victory.completed_flag)) or nia_victory_active():
		return
	if player.input_locked or room_transition_active or dialogue_box.is_open or opening_thought.is_open:
		return # Never interrupt a conversation or room entry.
	nia_victory = Node2D.new()
	nia_victory.set_script(NiaVictoryScript)
	nia_victory.player = player
	nia_victory.nia = dancers[0]
	nia_victory.record = settings.office.nia_victory
	nia_victory.obstacles.append_array(tables)
	nia_victory.finished.connect(complete_nia_victory)
	add_child(nia_victory)

func complete_nia_victory() -> void:
	RunState.story_flags[str(settings.office.nia_victory.completed_flag)] = true


func _draw() -> void:
	super._draw()
	if settings.is_empty():
		return
	# Flat decorative dance floor: no new obstruction or collision shape.
	var record = settings.office.nia_victory
	var center = Vector2(record.floor_center[0],record.floor_center[1])
	draw_set_transform(center,0,Vector2(1,.43))
	draw_circle(Vector2.ZERO,float(record.floor_radius),Color("42234c"))
	draw_arc(Vector2.ZERO,float(record.floor_radius),0,TAU,72,Color("bb84cd"),3)
	draw_arc(Vector2.ZERO,float(record.floor_radius)-9,0,TAU,72,Color("907052"),1)
	draw_set_transform(Vector2.ZERO)


func build_pay_closet() -> void:
	var record = settings.office.pay_closet
	pay_closet = StaticBody2D.new()
	pay_closet.set_script(PayClosetScript)
	pay_closet.player = player
	pay_closet.interaction_distance = float(record.interaction_distance)
	pay_closet.opened = RunState.story_flags.has(str(record.opened_flag))
	pay_closet.position = Vector2(record.position[0],record.position[1])
	add_child(pay_closet)
	tables.append(pay_closet) # Reuse existing obstacle routing for enemies/celebration.

func closet_ready() -> bool:
	return manager_cleared()

func open_pay_closet() -> void:
	if not closet_ready() or not pay_closet.is_player_near():
		return
	RunState.story_flags[str(settings.office.pay_closet.opened_flag)] = true
	pay_closet.opened = true
	pay_closet.queue_redraw()
	restore_final_reward()


func main_interaction_target() -> Node2D:
	var ordinary = super.main_interaction_target()
	if is_instance_valid(ordinary):
		return ordinary
	if is_instance_valid(pay_closet) and pay_closet.is_player_near():
		return pay_closet
	if is_instance_valid(manager) and manager.visible and customers_cleared() and not manager_arrival_active and not RunState.story_flags.has("office_manager_awake") and reveal_kind.is_empty() and player.position.distance_to(manager.position)<150:
		return manager
	if is_instance_valid(exit_marker) and player.position.distance_to(exit_position())<90:
		return exit_marker
	return null
