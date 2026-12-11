extends Node2D
## A scene is a saved collection of objects. This script builds our first room.

const DefeatFeedbackScript = preload("res://scripts/defeat_feedback.gd")
const PlayerScript = preload("res://scripts/player.gd")
const BulletScript = preload("res://scripts/bullet.gd")
const CustomerScript = preload("res://scripts/customer.gd")
const MoneyPickupScript = preload("res://scripts/money_pickup.gd")
const BarScript = preload("res://scripts/bar.gd")
const HouseMomScript = preload("res://scripts/house_mom.gd")
const EvilCustomerScript = preload("res://scripts/evil_customer.gd")
const ShadowHostScript = preload("res://scripts/shadow_host.gd")
const EnemyProjectileScript = preload("res://scripts/enemy_projectile.gd")
const BouncerScript = preload("res://scripts/bouncer.gd")
const KeyPickupScript = preload("res://scripts/key_pickup.gd")
const DialogueBoxScript = preload("res://scripts/dialogue_box.gd")
const FriendlyDancerScript = preload("res://scripts/friendly_dancer.gd")
const PoleScript = preload("res://scripts/pole.gd")
const VipDoorScript = preload("res://scripts/vip_door.gd")
const ThoughtBubbleScript = preload("res://scripts/thought_bubble.gd")
const ClubTableScript = preload("res://scripts/club_table.gd")
const SafeAreaScript = preload("res://scripts/safe_area.gd")
@export var area_id: String = "main"
var settings: Dictionary
var poles: Array[Node2D] = []
var tables: Array[Node2D] = []
var safe_areas: Array[Node2D] = []
var player: CharacterBody2D
var customer: Node2D
var customers: Array[Node2D] = []
var friendly_dancer: Node2D
var dancers: Array[Node2D] = []
var active_friendly: Node2D
var money_pickup: Node2D
var bar: Node2D
var distress_bubble: CanvasLayer
var distress_stage: int = 0
var distress_audio: AudioStreamPlayer
var rescue_enemies: Array[CharacterBody2D] = []
var guard_previews: Array[Node2D] = []
var house_mom: Node2D
var house_mom_enemy: CharacterBody2D
var house_mom_reward: Node2D
var antagonist: Node2D
var shadow_host: CharacterBody2D
var bouncer: CharacterBody2D
var extra_doors: Array[StaticBody2D] = []
var vip_door: StaticBody2D
# Compatibility readout for the existing customer test; RunState owns money.
var earnings: int:
	get:
		return RunState.total_recovered
var earnings_label: Label
var health_label: Label
var key_label: Label
var vip_key_pickup: Node2D
var defeat_overlay: CanvasLayer
var restart_button: Button
var test_ui: CanvasLayer
var test_menu: Window
var test_jump_confirmation: ConfirmationDialog
var test_status: Label
var test_previous_lock: bool = false
var test_previous_pause: bool = false
var pending_test_preset: Dictionary = {}
var room_transition_active: bool = false
var transition_layer: CanvasLayer
var transition_shade: ColorRect
var transition_title: Label
var restart_confirmation: ConfirmationDialog
var restart_previous_lock: bool = false
var restarting: bool = false
var changing_room: bool = false
var dialogue_box: CanvasLayer
var opening_thought: CanvasLayer
var main_floor_ui: CanvasLayer
var objective_label: Label
var celebration_layer: CanvasLayer
var celebration_remaining: float = 0.0
var mounted_pole: Node2D
var honey_performer: Node2D
var honey_home: Vector2
var honey_stage: String = ""
var honey_dance_remaining: float = 0
var celebration_words: Label
var light_clock: float = 0
var pole_return_position: Vector2

func _ready() -> void:
	# Read one source of truth for all adjustable game values.
	var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/game_settings.json"))
	if not parsed is Dictionary:
		push_error("game_settings.json must contain a JSON object. Restore valid settings and restart.")
		return
	settings = parsed
	RunState.begin_run_timer()
	get_tree().node_added.connect(watch_enemy_feedback)
	if area_id in ["vip","suite_one","suite_two"]:
		RunState.capture_vip_checkpoint()
		var paths = {"vip":"res://scenes/vip_room.tscn","suite_one":"res://scenes/vip_suite_one.tscn","suite_two":"res://scenes/vip_suite_two.tscn"}
		var area = area_record()
		RunState.set_progress_checkpoint(paths[area_id],Vector2(float(area.spawn[0]),float(area.spawn[1])),str(area.title))
	configure_controls()
	build_walls()
	build_poles()
	build_tables()
	build_safe_areas()
	player = CharacterBody2D.new()
	player.set_script(PlayerScript)
	player.speed = float(settings.player.speed)
	player.keyboard_shots_per_second = float(settings.weapon.keyboard_shots_per_second)
	player.radius = float(settings.player.radius)
	player.visual_height = float(settings.presentation.character_height)
	player.weapon_height = float(settings.presentation.weapon_height)
	player.weapon_hand_x = float(settings.presentation.weapon_hand_x)
	player.combat_body_height = float(settings.presentation.combat_body_height)
	player.standing_art_path = str(settings.presentation.standing_art_path)
	player.aiming_art = settings.presentation.aiming_art
	player.skin_color = Color(settings.presentation.skin_color)
	player.outfit_color = Color(settings.presentation.outfit_color)
	player.hair_base_color = Color(settings.presentation.hair_base_color)
	player.hair_accent_color = Color(settings.presentation.hair_accent_color)
	player.aim_distance = float(settings.aiming.marker_distance)
	player.aim_marker_radius = float(settings.aiming.marker_radius)
	player.aim_line_width = float(settings.aiming.line_width)
	player.position = get_arrival_position()
	player.shot_requested.connect(spawn_bullet)
	add_child(player)
	for pole in poles:
		pole.player = player
	build_labels()
	RunState.money_changed.connect(update_earnings_label)
	RunState.stamina_changed.connect(update_health_label)
	RunState.health_changed.connect(update_health_label)
	RunState.weapon_changed.connect(update_health_label)
	build_customer()
	build_friendly_dancer()
	build_money_pickup()
	build_bar()
	build_bouncer()
	build_shadow_host()
	build_evil_customer()
	build_house_mom()
	build_vip_door()
	build_area_signs()
	restore_key_drop()
	RunState.keys_changed.connect(update_key_label)
	RunState.checkpoint_changed.connect(update_key_label)
	build_celebration_bubble()
	build_dialogue_box()
	build_opening_thought()
	build_distress_cue()
	build_defeat_screen()
	build_restart_confirmation()
	build_test_menu()
	build_room_transition()
	main_floor_ui = CanvasLayer.new()
	main_floor_ui.set_script(load("res://scripts/main_floor_ui.gd"))
	main_floor_ui.room = self
	add_child(main_floor_ui)
	RunState.run_defeated.connect(show_defeat)
	if RunState.defeated:
		show_defeat()
	queue_redraw()

func configure_controls() -> void:
	# Actions give keys meaningful names so we can change controls later.
	var bindings = {
		"move_left": [KEY_LEFT], "move_right": [KEY_RIGHT],
		"move_up": [KEY_UP], "move_down": [KEY_DOWN],
		"aim_left": [KEY_A], "aim_right": [KEY_D],
		"aim_up": [KEY_W], "aim_down": [KEY_S],
		"restart_room": [KEY_P], "shoot": [KEY_SPACE], "interact": [KEY_E], "test_damage": [KEY_H],
		"confirm_purchase": [KEY_ENTER], "cancel_purchase": [KEY_ESCAPE],
		"dialogue_accept": [KEY_1], "dialogue_decline": [KEY_2], "toggle_lights": [KEY_L], "open_test_menu": [KEY_F2], "bar_upgrade": [KEY_3]
	}
	for action in bindings:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		InputMap.action_erase_events(action) # Rebuild bindings cleanly after R restart.
		for key in bindings[action]:
			var event = InputEventKey.new()
			event.physical_keycode = key
			if not InputMap.action_has_event(action, event):
				InputMap.action_add_event(action, event)
	var mouse_button = InputEventMouseButton.new()
	mouse_button.button_index = MOUSE_BUTTON_LEFT
	if not InputMap.action_has_event("shoot", mouse_button):
		InputMap.action_add_event("shoot", mouse_button)

func build_walls() -> void:
	var room = settings.room
	var left = float(room.left)
	var top = float(room.top)
	var width = float(room.width)
	var height = float(room.height)
	var thickness = float(room.wall_thickness)
	# Each rectangle sits just outside the playable floor.
	add_wall(Vector2(left - thickness / 2, top + height / 2), Vector2(thickness, height + thickness * 2))
	add_wall(Vector2(left + width + thickness / 2, top + height / 2), Vector2(thickness, height + thickness * 2))
	add_wall(Vector2(left + width / 2, top - thickness / 2), Vector2(width, thickness))
	add_wall(Vector2(left + width / 2, top + height + thickness / 2), Vector2(width, thickness))

func add_wall(center: Vector2, size: Vector2) -> void:
	# Static bodies are solid objects that do not move.
	var wall = StaticBody2D.new()
	wall.position = center
	var collision = CollisionShape2D.new()
	var rectangle = RectangleShape2D.new()
	rectangle.size = size
	collision.shape = rectangle
	wall.add_child(collision)
	add_child(wall)

func build_labels() -> void:
	var heading = Label.new()
	heading.position = Vector2(40, 18)
	heading.text = "HEELS OF HELL" if area_id == "main" else "HEELS OF HELL / " + str(area_record().title)
	heading.add_theme_font_size_override("font_size", 25)
	add_child(heading)
	earnings_label = Label.new()
	earnings_label.position = Vector2(get_viewport_rect().size.x - 360, 18)
	earnings_label.add_theme_font_size_override("font_size", 19)
	add_child(earnings_label)
	update_earnings_label()
	health_label = Label.new()
	health_label.position = Vector2(40, 100)
	health_label.add_theme_font_size_override("font_size", 22)
	add_child(health_label)
	update_health_label()
	key_label = Label.new()
	key_label.position = Vector2(40, 132)
	key_label.add_theme_font_size_override("font_size", 18)
	add_child(key_label)
	update_key_label()
	objective_label = Label.new()
	objective_label.position = Vector2(40,65)
	objective_label.text = str(settings.objectives.talk_angel)
	add_child(objective_label)
	var instructions = Label.new()
	instructions.position = Vector2(40, get_viewport_rect().size.y - 44)
	instructions.text = "Arrows: move  •  WASD: shoot  •  E: interact  •  P: retry menu  •  L: lights"
	add_child(instructions)
	var zone_label = Label.new()
	zone_label.position = get_dance_floor().position + Vector2(4, -24)
	zone_label.text = "MAIN DANCE FLOOR"
	zone_label.visible = false # Main-floor name no longer floats over play space.
	zone_label.add_theme_font_size_override("font_size", 16)
	add_child(zone_label)
	for child in get_children():
		if child is Label: child.set_meta("hud",true)

func _unhandled_input(event: InputEvent) -> void:
	if room_transition_active:
		return
	if event.is_action_pressed("open_test_menu") and not event.is_echo():
		open_test_menu()
		return
	if is_instance_valid(test_menu) and test_menu.visible:
		return
	if event.is_action_pressed("toggle_lights") and not event.is_echo():
		RunState.club_lights_enabled = not RunState.club_lights_enabled
		queue_redraw()
		return
	if event.is_action_pressed("restart_room") and not event.is_echo():
		request_restart()
	elif is_instance_valid(restart_confirmation) and restart_confirmation.visible:
		return
	elif RunState.defeated:
		return
	elif is_instance_valid(opening_thought) and opening_thought.is_open:
		if event.is_action_pressed("confirm_purchase") and not event.is_echo():
			opening_thought.continue_night()
		return
	elif is_instance_valid(distress_bubble) and distress_bubble.is_open:
		if event.is_action_pressed("confirm_purchase") and not event.is_echo():
			distress_bubble.continue_night()
		return
	elif player.on_pole:
		if event.is_action_pressed("interact") and not event.is_echo():
			leave_pole()
		return
	elif is_instance_valid(dialogue_box) and dialogue_box.is_open:
		if not event.is_echo():
			if event.is_action_pressed("cancel_purchase") and dialogue_box.leave_button.visible:
				dialogue_box.leave_conversation()
			elif event.is_action_pressed("dialogue_accept") or event.is_action_pressed("confirm_purchase"):
				dialogue_box.choose(true)
			elif event.is_action_pressed("dialogue_decline") or event.is_action_pressed("cancel_purchase"):
				dialogue_box.choose(false)
		return
	elif is_instance_valid(bar) and bar.menu_open:
		if event.is_action_pressed("dialogue_accept"):
			bar.select_drink(false)
		elif event.is_action_pressed("dialogue_decline"):
			bar.select_drink(true)
		elif event.is_action_pressed("bar_upgrade"):
			bar.select_upgrade()
		if event.is_action_pressed("cancel_purchase") and not event.is_echo():
			bar.close_menu()
		elif event.is_action_pressed("confirm_purchase") and not event.is_echo():
			bar.confirm_purchase()
		return
	elif event.is_action_pressed("test_damage") and not event.is_echo():
		if development_tools_enabled() and settings.testing.damage_key_enabled:
			RunState.take_damage(int(settings.testing.damage_per_press))
	elif event.is_action_pressed("interact") and not event.is_echo():
		if try_pole_practice():
			return
		if is_instance_valid(vip_door) and vip_door.interact():
			return
		for door in extra_doors:
			if door.interact():
				return
		if is_instance_valid(bar) and bar.open_menu():
			return
		if is_instance_valid(house_mom_reward) and house_mom_reward.try_collect(true):
			return
		if is_instance_valid(money_pickup) and money_pickup.try_collect(true):
			return # One interaction per press; do not also accept a dance.
		var nearest = nearest_friendly()
		if is_instance_valid(nearest):
			open_customer_dialogue(nearest)

func _draw() -> void:
	if settings.is_empty():
		return
	draw_rect(get_viewport_rect(), Color("100d1b"))
	var room = settings.room
	var floor_rect = Rect2(float(room.left), float(room.top), float(room.width), float(room.height))
	if str(settings.room.get("floor_style","checkerboard")) == "lounge":
		draw_lounge_floor(floor_rect)
	else:
		draw_checkerboard(floor_rect)
	draw_rect(floor_rect, Color("8e629e"), false, 3.0)
	if area_id == "main":
		var dance_floor = get_dance_floor()
		draw_lounge_stage(dance_floor)
		for pole in settings.obstacles.poles:
			var center = Vector2(float(pole.position[0]),float(pole.position[1]))
			draw_circle(center,105,Color("42274c"))
			draw_arc(center,105,0,TAU,64,Color("a876b8"),2)
	if area_id != "main":
		# Flat rugs and wall seating are decoration, not hidden collision cover.
		for decor in area_record().get("decorations",[]):
			var r = decor.rect
			draw_rect(Rect2(float(r[0]),float(r[1]),float(r[2]),float(r[3])),Color(decor.color))

	draw_club_lights()



func spawn_bullet(origin: Vector2, direction: Vector2) -> void:
	if RunState.defeated or player.input_locked or not settings.weapon.active:
		return
	# Scripted/test shots also face the supplied direction; real inputs already do.
	if not direction.is_equal_approx(player.aim_direction):
		player.face_aim(direction)
	var bullet = CharacterBody2D.new()
	bullet.set_script(BulletScript)
	bullet.position = origin
	bullet.velocity = direction * float(settings.weapon.projectile_speed)
	bullet.damage = RunState.current_weapon_damage()
	bullet.radius = float(settings.weapon.projectile_radius)
	bullet.visual_height = player.projectile_height()
	bullet.remaining_life = float(settings.weapon.projectile_lifetime)
	# Start inside the player safely, rather than spawning beyond a nearby wall.
	bullet.add_collision_exception_with(player)
	add_child(bullet)
	# Sweep from the shooter to the muzzle so nearby walls still stop shots.
	bullet.sweep_motion(player.muzzle_floor_offset(direction))

func build_customer() -> void:
	if area_id == "vip":
		for record in area_record().get("customers",[]):
			add_customer_record(record)
		return
	if area_id != "main":
		return
	if settings.customer.active:
		customer = add_customer_record(settings.customer)
	for record in settings.additional_customers:
		if record.active:
			add_customer_record(record)

func add_customer_record(record: Dictionary) -> Node2D:
	var person = Node2D.new()
	person.set_script(CustomerScript)
	person.player = player
	person.payment = int(record.payment)
	person.stamina_cost = int(record.get("stamina_cost", 0))
	person.seated = bool(record.get("seated",false))
	person.reward_id = str(record.reward_id)
	person.display_name = str(record.display_name)
	person.outfit_color = Color(record.outfit_color)
	person.dialogue_record = record.dialogue
	person.blocked_dialogue = record.blocked_dialogue
	person.blocking_enemy_id = str(record.blocking_enemy_id)
	person.interaction_distance = float(record.interaction_distance)
	person.position = Vector2(float(record.position[0]),float(record.position[1]))
	person.paid = RunState.rewarded_ids.has(person.reward_id)
	# Customer acceptance now applies payment and stamina together in RunState.
	customers.append(person)
	add_child(person)
	return person

func receive_customer_payment(amount: int, reward_id: String) -> void:
	RunState.award_earnings(reward_id, amount, "customer")

func build_friendly_dancer() -> void:
	if area_id != "main":
		for record in area_record().get("dancers",[]):
			if record.active:
				add_dancer_record(record)
		return
	if settings.friendly_dancer.active:
		friendly_dancer = add_dancer_record(settings.friendly_dancer)
	for record in settings.additional_dancers:
		if record.active:
			add_dancer_record(record)

func add_dancer_record(record: Dictionary) -> Node2D:
	var person = Node2D.new()
	person.set_script(FriendlyDancerScript)
	person.player = player
	person.display_name = str(record.display_name)
	person.dialogue_record = record.dialogue
	person.victory_dialogue = record.victory_dialogue
	person.after_briefing_dialogue = record.get("after_briefing_dialogue",{})
	person.watched_enemy_id = str(record.watched_enemy_id)
	person.held_hostage = bool(record.get("held_hostage",false))
	person.celebration_flag = str(record.get("celebration_flag",""))
	person.celebration_dialogue = record.get("celebration_dialogue",{})
	person.guides_player = bool(record.get("guides_player",false))
	person.conversation_flag = str(record.get("conversation_flag",""))
	person.wakes_bouncer = bool(record.get("wakes_bouncer",false))
	person.outfit_color = Color(record.get("outfit_color","55b8df"))
	person.hair_style = str(record.get("hair_style","bob"))
	person.hair_color = Color(record.get("hair_color","21171b"))
	person.hair_accent_color = Color(record.get("hair_accent_color","6b435b"))
	person.interaction_distance = float(record.interaction_distance)
	person.position = Vector2(float(record.position[0]),float(record.position[1]))
	dancers.append(person)
	add_child(person)
	return person

func nearest_friendly() -> Node2D:
	var nearest: Node2D = null
	var closest = INF
	var people = customers.duplicate()
	if is_instance_valid(antagonist):
		people.append(antagonist)
	if is_instance_valid(house_mom):
		people.append(house_mom)
	people.append_array(dancers)
	for person in people:
		if person.role == "customer" and person.paid:
			continue
		if person.is_player_near():
			var distance = person.position.distance_to(player.position)
			if distance < closest:
				closest = distance
				nearest = person
	return nearest

func update_earnings_label() -> void:
	earnings_label.text = "Recovered total: $%d\nAvailable to spend: $%d" % [RunState.total_recovered,RunState.available_money]

func build_money_pickup() -> void:
	if area_id in ["suite_one","suite_two"]:
		build_guarded_envelope()
		return
	if area_id != "main":
		return
	if not settings.earnings.active:
		return
	var record = settings.earnings.pickup
	var pickup = Node2D.new()
	money_pickup = pickup
	pickup.set_script(MoneyPickupScript)
	pickup.player = player
	pickup.reward_id = str(record.id)
	pickup.amount = int(record.amount)
	pickup.collect_distance = float(record.collect_distance)
	pickup.interact_distance = float(record.interact_distance)
	pickup.position = Vector2(float(record.position[0]), float(record.position[1]))
	add_child(pickup)

func update_health_label() -> void:
	var hint = " — defeated; choose Retry" if RunState.health == 0 else ""
	health_label.text = "Health: %d / %d    Stamina: %d / %d    Gun: %d%s" % [RunState.health, RunState.max_health, RunState.stamina, RunState.max_stamina, RunState.current_weapon_damage(), hint]

func build_bar() -> void:
	if area_id not in ["main","vip"]:
		return
	if not settings.bar.active:
		return
	bar = Node2D.new()
	bar.set_script(BarScript)
	bar.player = player
	bar.price = int(settings.bar.healing.price)
	bar.heal_amount = int(settings.bar.healing.heal_amount)
	bar.stamina_record = settings.bar.stamina
	bar.upgrade_enabled = area_id == "vip"
	bar.upgrade_record = settings.weapon.upgrade
	bar.interaction_distance = float(settings.bar.interaction_distance)
	bar.position = Vector2(float(settings.bar.position[0]), float(settings.bar.position[1]))
	bar.menu_opened.connect(lock_for_bar)
	bar.menu_closed.connect(unlock_after_bar)
	add_child(bar)

func get_practice_area() -> Rect2:
	var area = current_bouncer_record().practice_area
	return Rect2(float(area[0]), float(area[1]), float(area[2]), float(area[3]))

func current_bouncer_record() -> Dictionary:
	return settings.enemies.vip_bouncer if area_id == "vip" else settings.enemies.bouncer

func build_bouncer() -> void:
	if area_id not in ["main","vip"]:
		return
	var record = current_bouncer_record()
	if not record.active or RunState.defeated_enemies.has(str(record.id)):
		return
	bouncer = CharacterBody2D.new()
	bouncer.set_script(BouncerScript)
	bouncer.player = player
	bouncer.obstacles.append_array(poles)
	bouncer.obstacles.append_array(tables)
	bouncer.obstacles.append_array(safe_areas)
	bouncer.safe_areas = safe_areas
	bouncer.guide_name = str(record.get("guide_name","Angel"))
	bouncer.enemy_id = str(record.id)
	bouncer.activation_story_flag = str(record.activation_story_flag)
	bouncer.max_health = int(record.health)
	bouncer.hit_flash_seconds = float(record.hit_flash_seconds)
	bouncer.speed = float(record.speed)
	bouncer.radius = float(record.radius)
	bouncer.stop_distance = float(record.stop_distance)
	bouncer.attack_range = float(record.attack_range)
	bouncer.windup_seconds = float(record.windup_seconds)
	bouncer.strike_seconds = float(record.strike_seconds)
	bouncer.recovery_seconds = float(record.recovery_seconds)
	bouncer.attack_damage = int(record.attack_damage)
	bouncer.protection_seconds = float(settings.player.hit_protection_seconds)
	bouncer.practice_area = get_practice_area()
	bouncer.position = Vector2(float(record.spawn[0]), float(record.spawn[1]))
	if area_id == "main":
		bouncer.defeated_at.connect(drop_vip_key)
	add_child(bouncer)

func build_defeat_screen() -> void:
	defeat_overlay = CanvasLayer.new()
	defeat_overlay.layer = 100
	defeat_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(defeat_overlay)
	var shade = ColorRect.new()
	shade.size = get_viewport_rect().size
	shade.color = Color(0.04, 0.02, 0.09, 0.9)
	defeat_overlay.add_child(shade)
	var panel = Panel.new()
	panel.size = Vector2(560, 350)
	panel.position = (get_viewport_rect().size - panel.size) / 2.0
	shade.add_child(panel)
	var message = Label.new()
	message.position = Vector2(24, 28)
	message.size = Vector2(512, 210)
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message.add_theme_font_size_override("font_size", 25)
	message.text = "DEFEATED\n\nRetry at this room’s entrance.\nFull health and stamina.\nDefeated enemies, money, purchases\nand keys stay recorded." if area_id != "main" else "DEFEATED\n\nRetry starts Level 1 again.\nFull health and stamina; earnings reset."
	panel.add_child(message)
	restart_button = Button.new()
	restart_button.position = Vector2(120, 265)
	restart_button.size = Vector2(320, 54)
	restart_button.text = "Retry room — keep progress" if area_id != "main" else "Retry Level 1"
	restart_button.add_theme_font_size_override("font_size", 23)
	restart_button.pressed.connect(restart_attempt)
	panel.add_child(restart_button)
	defeat_overlay.hide()

func show_defeat() -> void:
	if is_instance_valid(transition_layer):
		transition_layer.hide()
	celebration_layer.hide()
	if is_instance_valid(dialogue_box):
		dialogue_box.dismiss()
	if is_instance_valid(bar):
		bar.close_menu()
	if is_instance_valid(main_floor_ui):
		main_floor_ui.refresh()
	# Freeze current game objects, including bullets, but keep restart UI active.
	for child in get_children():
		if child != defeat_overlay and child != restart_confirmation and child != test_ui and child != test_menu:
			child.process_mode = Node.PROCESS_MODE_DISABLED
	defeat_overlay.show()
	restart_button.grab_focus()

func restart_attempt() -> void:
	if restarting:
		return
	restarting = true
	# Defer scene replacement until input/physics callbacks have finished.
	call_deferred("finish_restart")

func finish_restart() -> void:
	if area_id != "main":
		var destination = RunState.retry_progress_checkpoint()
		if not destination.is_empty():
			get_tree().change_scene_to_file(destination)
			return
	RunState.reset_run()
	get_tree().change_scene_to_file("res://scenes/room.tscn")

func drop_vip_key(floor_position: Vector2) -> void:
	if not RunState.story_flags.has("bouncer_celebrated"):
		RunState.story_flags["bouncer_celebrated"] = true
		celebration_remaining = float(settings.friendly_dancer.celebration_seconds)
		celebration_layer.show()
	var key_id = str(settings.progression.vip_key.id)
	if RunState.collected_keys.has(key_id) or RunState.pending_key_drops.has(key_id):
		return
	RunState.pending_key_drops[key_id] = [floor_position.x, floor_position.y]
	restore_key_drop()
	update_key_label()

func restore_key_drop() -> void:
	if area_id != "main":
		return
	var record = settings.progression.vip_key
	var key_id = str(record.id)
	if not RunState.pending_key_drops.has(key_id) or RunState.collected_keys.has(key_id):
		return
	if is_instance_valid(vip_key_pickup) and not vip_key_pickup.is_queued_for_deletion():
		return
	var spot = RunState.pending_key_drops[key_id]
	vip_key_pickup = Node2D.new()
	vip_key_pickup.set_script(KeyPickupScript)
	vip_key_pickup.player = player
	vip_key_pickup.key_id = key_id
	vip_key_pickup.display_name = str(record.display_name)
	vip_key_pickup.collect_distance = float(record.collect_distance)
	vip_key_pickup.position = Vector2(float(spot[0]), float(spot[1]))
	add_child(vip_key_pickup)

func update_key_label() -> void:
	var key_id = str(settings.progression.vip_key.id)
	var status = "Collected" if RunState.collected_keys.has(key_id) else "Defeat bouncer to find it"
	if RunState.pending_key_drops.has(key_id):
		status = "On the floor — collect it"
	key_label.text = "VIP key: %s" % status
	if RunState.collected_keys.has("manager_seal"):
		key_label.text += " | Manager seal: collected"
	if area_id != "main":
		key_label.text += "\nCheckpoint: %s — progress kept" % RunState.progress_checkpoint_title

func build_dialogue_box() -> void:
	dialogue_box = CanvasLayer.new()
	dialogue_box.set_script(DialogueBoxScript)
	dialogue_box.choice_made.connect(finish_customer_dialogue)
	dialogue_box.left_conversation.connect(leave_dialogue_without_choice)
	add_child(dialogue_box)

func open_customer_dialogue(person: Node2D = null) -> void:
	if person == null:
		person = customer # Retain compatibility with the original customer test.
	if not is_instance_valid(person) or not person.is_player_near() or RunState.defeated or opening_thought.is_open or room_transition_active:
		return
	if person.role == "customer":
		# Trying to work starts the encounter even if Angel was skipped.
		RunState.story_flags[str(current_bouncer_record().activation_story_flag)] = true
		if person.paid:
			return
	active_friendly = person
	player.input_locked = true
	player.shot_pending = false
	if person.role == "customer":
		if person.is_blocked():
			dialogue_box.show_conversation(person.blocked_dialogue,person.cast_art.art_id())
		else:
			var offer = person.dialogue_record.duplicate()
			if RunState.stamina < person.stamina_cost:
				offer["payment_note"] = "Too exhausted for this offer. No payment or stamina change. Declining is free."
			dialogue_box.show_offer(person.payment,offer,person.cast_art.art_id())
	elif person.role == "house_mom":
		var conversation = person.record.dialogue.duplicate(true)
		person.confrontation_allowed = honey_stage.is_empty()
		if not person.confrontation_allowed:
			conversation = person.record.celebration_dialogue.duplicate(true)
		dialogue_box.show_conversation(conversation,person.cast_art.art_id())
	elif person.role == "evil_customer":
		dialogue_box.show_conversation(person.record.dialogue,person.cast_art.art_id())
	else:
		if not person.conversation_flag.is_empty():
			RunState.story_flags[person.conversation_flag] = true
		if person.guides_player:
			RunState.story_flags["dancer_spoken"] = true
		dialogue_box.show_conversation(person.current_dialogue(),person.cast_art.art_id())

func finish_customer_dialogue(accepted: bool) -> void:
	if is_instance_valid(active_friendly) and active_friendly.role == "house_mom":
		active_friendly.resolve_choice(true)
	if is_instance_valid(active_friendly) and active_friendly.role == "evil_customer":
		active_friendly.begin_transformation()
	if is_instance_valid(active_friendly) and active_friendly.role == "dancer" and (active_friendly.guides_player or active_friendly.wakes_bouncer):
		RunState.story_flags[str(current_bouncer_record().activation_story_flag)] = true
	if accepted and is_instance_valid(active_friendly) and active_friendly.role == "customer":
		active_friendly.accept_offer()
	active_friendly = null
	player.input_locked = false
	player.shot_pending = false

func build_poles() -> void:
	var records = settings.obstacles.poles if area_id == "main" else area_record().get("poles",[])
	for record in records:
		var pole = StaticBody2D.new()
		pole.set_script(PoleScript)
		pole.position = Vector2(float(record.position[0]),float(record.position[1]))
		pole.base_radius = float(record.base_radius)
		pole.pole_height = float(record.height)
		pole.shaft_radius = float(record.shaft_radius)
		pole.interaction_distance = float(record.interaction_distance)
		pole.clear_enemy_id = str(record.clear_enemy_id)
		pole.victory_record = settings.pole_victory if area_id == "main" else area_record().pole_victory
		poles.append(pole)
		add_child(pole)

func area_record() -> Dictionary:
	# A record groups this area's title, furniture, people and door destinations.
	if area_id == "suite_two":
		return settings.vip_suite_two
	return settings.vip_suite_one if area_id == "suite_one" else settings.vip_room

func build_vip_door() -> void:
	var record = settings.progression.vip_door if area_id == "main" else area_record().return_door
	vip_door = add_travel_door(record)
	if area_id != "main":
		for extra in area_record().get("doors",[]):
			extra_doors.append(add_travel_door(extra))

func add_travel_door(record: Dictionary) -> StaticBody2D:
	var door = StaticBody2D.new()
	door.set_script(VipDoorScript)
	door.player = player
	door.record = record
	door.required_recovered = int(settings.earnings.escape_goal) if record.get("require_night_goal",false) else 0
	door.interaction_distance = float(record.interaction_distance)
	door.position = Vector2(float(record.position[0]),float(record.position[1]))
	door.travel_requested.connect(change_room)
	add_child(door)
	return door

func build_area_signs() -> void:
	if area_id == "main":
		return
	for record in area_record().get("signs",[]):
		var sign = Label.new()
		sign.position = Vector2(float(record.position[0]),float(record.position[1]))
		sign.text = str(record.text)
		sign.add_theme_font_size_override("font_size",19)
		sign.modulate = Color("e6b5e5")
		add_child(sign)

func build_celebration_bubble() -> void:
	celebration_layer = CanvasLayer.new()
	celebration_layer.layer = 20
	add_child(celebration_layer)
	var panel = Panel.new()
	panel.position = Vector2(390,96)
	panel.size = Vector2(820,74)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style = StyleBoxFlat.new()
	style.bg_color = Color("152c31")
	style.border_color = Color("8affdf")
	style.set_border_width_all(2)
	panel.add_theme_stylebox_override("panel",style)
	celebration_layer.add_child(panel)
	var words = Label.new()
	celebration_words = words
	words.position = Vector2(12,8)
	words.size = Vector2(796,58)
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.add_theme_font_size_override("font_size",21)
	words.text = "Angel: " + str(settings.friendly_dancer.celebration_line)
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(words)
	celebration_layer.hide()

func _process(delta: float) -> void:
	if RunState.defeated or room_transition_active:
		return
	if RunState.club_lights_enabled and area_id in settings.room.club_lights.active_areas:
		light_clock += delta
		queue_redraw()
	update_honey_celebration(delta)
	update_customer_proximity_trigger()
	if celebration_remaining > 0.0:
		celebration_remaining = maxf(0.0,celebration_remaining-delta)
		if celebration_remaining == 0.0:
			celebration_layer.hide()
	objective_label.text = current_objective()

func current_objective() -> String:
	if RunState.defeated or opening_thought.is_open or dialogue_box.is_open or (is_instance_valid(distress_bubble) and distress_bubble.is_open):
		return ""
	if area_id == "suite_two":
		if not RunState.story_flags.has(str(area_record().antagonist.revealed_flag)):
			return "Rescue Nia — confront her captor"
		if not rescue_complete():
			return "Rescue Nia — defeat %d remaining captors" % rescue_remaining()
		if not RunState.collected_keys.has(str(area_record().seal.id)):
			return "Collect the manager's seal"
		if not RunState.rewarded_ids.has(str(area_record().guarded_earnings.id)):
			return "Recover the Suite 2 earnings"
		if RunState.gun_upgrade_unlocked() and not RunState.gun_upgraded:
			return "Return to VIP for your free gun upgrade"
		return "Return to VIP · enter the manager’s office"
	if area_id == "suite_one":
		var reward = area_record().guarded_earnings
		if not RunState.defeated_enemies.has(str(reward.guard_enemy_id)):
			return str(area_record().objective)
		return str(area_record().complete_objective) if RunState.rewarded_ids.has(str(reward.id)) else str(area_record().reward_objective)
	if area_id == "vip":
		if not RunState.story_flags.has("vip_luna_spoken"):
			return "Talk to Luna"
		var remaining = maxi(0,int(settings.vip_room.earnings_goal)-vip_earnings())
		if remaining > 0:
			return "Earn $%d more from VIP customers" % remaining
		if not RunState.defeated_enemies.has(str(settings.enemies.vip_bouncer.id)):
			return "Defeat the VIP bouncer"
		if not RunState.story_flags.has("vip_honey_spoken"):
			return "Talk to Honey before entering the suites"
		if not RunState.rewarded_ids.has(str(settings.vip_suite_one.guarded_earnings.id)):
			return "Enter Private Suite 1"
		if not rescue_complete():
			return "Help! Rescue Nia in Suite 2"
		if not RunState.collected_keys.has(str(settings.vip_suite_two.seal.id)):
			return str(settings.objectives.collect_manager_seal)
		if not RunState.rewarded_ids.has(str(settings.vip_suite_two.guarded_earnings.id)):
			return str(settings.objectives.recover_suite_two)
		if RunState.gun_upgrade_unlocked() and not RunState.gun_upgraded:
			return str(settings.objectives.claim_gun_upgrade)
		return "Enter the manager’s office"
	if area_id != "main":
		return str(area_record().objective)
	var tasks = settings.objectives
	var bouncer_down = RunState.defeated_enemies.has(str(settings.enemies.bouncer.id))
	if not RunState.story_flags.has("dancer_spoken") and not bouncer_down:
		return str(tasks.talk_angel)
	# Check the actual withheld-wages pickup separately from customer income.
	if not RunState.rewarded_ids.has(str(settings.earnings.pickup.id)):
		return str(tasks.recover_earnings)
	var remaining = maxi(0,int(settings.earnings.escape_goal) - RunState.total_recovered)
	if remaining > 0:
		return str(tasks.customer_earnings) % remaining
	if not bouncer_down:
		return str(tasks.defeat_bouncer)
	if not RunState.collected_keys.has(str(settings.progression.vip_key.id)):
		return str(tasks.collect_key)
	if not RunState.unlocked_doors.has(str(settings.progression.vip_door.id)):
		return str(tasks.unlock_vip)
	return str(tasks.enter_vip)


func try_pole_practice() -> bool:
	for pole in poles:
		if pole.is_player_near():
			if not pole.can_practice():
				return true
			mounted_pole = pole
			pole_return_position = player.global_position
			player.input_locked = true
			player.shot_pending = false
			player.on_pole = true
			player.global_position = pole.global_position + Vector2(18,-24)
			pole.celebrate_victory()
			return true
	return false

func leave_pole() -> void:
	player.global_position = pole_return_position
	player.rotation = 0.0
	player.on_pole = false
	player.input_locked = false
	player.shot_pending = false
	mounted_pole = null

func build_opening_thought() -> void:
	opening_thought = CanvasLayer.new()
	opening_thought.set_script(ThoughtBubbleScript)
	if area_id != "main":
		opening_thought.continue_text = "Continue  [Enter]"
	opening_thought.continued.connect(finish_opening_thought)
	add_child(opening_thought)
	if area_id == "main" and not RunState.defeated and not RunState.story_flags.has("intro_seen"):
		player.input_locked = true
		player.shot_pending = false
		opening_thought.open_thought(str(settings.story.opening_thought))
	elif area_id == "vip" and not RunState.defeated and not RunState.story_flags.has("vip_intro_seen"):
		player.input_locked = true
		player.shot_pending = false
		opening_thought.open_thought(str(settings.vip_room.opening_thought))

func finish_opening_thought() -> void:
	RunState.story_flags["vip_intro_seen" if area_id == "vip" else "intro_seen"] = true
	player.input_locked = false
	player.shot_pending = false

func build_tables() -> void:
	var records = settings.obstacles.tables if area_id == "main" else area_record().get("tables",[])
	for record in records:
		var table = StaticBody2D.new()
		table.set_script(ClubTableScript)
		table.base_radius = float(record.base_radius)
		table.furniture_style = str(record.get("furniture_style","table"))
		table.position = Vector2(float(record.position[0]),float(record.position[1]))
		tables.append(table)
		add_child(table)

func get_arrival_position() -> Vector2:
	if RunState.has_arrival_position:
		RunState.has_arrival_position = false
		return RunState.arrival_position
	var spawn = settings.player.spawn if area_id == "main" else area_record().spawn
	return Vector2(float(spawn[0]),float(spawn[1]))

func change_room(scene_path: String, arrival: Vector2) -> void:
	if changing_room or restarting or RunState.defeated or player.input_locked:
		return
	changing_room = true
	player.input_locked = true
	player.shot_pending = false
	call_deferred("finish_room_change",scene_path,arrival)

func finish_room_change(scene_path: String, arrival: Vector2) -> void:
	room_transition_active = true
	transition_title.text = "Entering…"
	transition_title.modulate.a = 1
	var config = settings.room.transitions
	var tween = create_tween().set_parallel(true)
	tween.tween_property(transition_shade,"color:a",float(config.get("maximum_darkness",0.55)),float(config.fade_out_seconds))
	transition_shade.mouse_filter = Control.MOUSE_FILTER_STOP
	# A short step toward the nearby door makes departure visible before fading.
	var doors = [vip_door]
	doors.append_array(extra_doors)
	for door in doors:
		if is_instance_valid(door) and str(door.record.target_scene) == scene_path and door.is_player_near():
			tween.tween_property(player,"position",door.position+Vector2(0,-8),float(config.door_step_seconds))
			break
	await tween.finished
	RunState.arrival_position = arrival
	RunState.has_arrival_position = true
	RunState.room_transition_pending = true
	var result = get_tree().change_scene_to_file(scene_path)
	if result != OK:
		RunState.has_arrival_position = false
		RunState.room_transition_pending = false
		player.input_locked = false
		changing_room = false
		room_transition_active = false
		transition_shade.color.a = 0
		transition_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		push_error("Could not open room: " + scene_path)

func get_dance_floor() -> Rect2:
	var area = settings.room.dance_floor
	return Rect2(float(area[0]),float(area[1]),float(area[2]),float(area[3]))

func build_safe_areas() -> void:
	if area_id != "main" or not settings.room.safe_areas_enabled:
		return
	for record in settings.room.safe_areas:
		var area = StaticBody2D.new()
		area.set_script(SafeAreaScript)
		area.base_radius = float(record.radius)
		area.position = Vector2(float(record.position[0]),float(record.position[1]))
		safe_areas.append(area)
		add_child(area)

func lock_for_bar() -> void:
	player.input_locked = true
	player.shot_pending = false

func unlock_after_bar() -> void:
	player.input_locked = false
	player.shot_pending = false

func update_customer_proximity_trigger() -> void:
	if area_id not in ["main","vip"] or RunState.defeated or opening_thought.is_open or player.input_locked:
		return
	var record = current_bouncer_record()
	if RunState.defeated_enemies.has(str(record.id)) or RunState.story_flags.has(str(record.activation_story_flag)):
		return
	for person in customers:
		if is_instance_valid(person) and player.global_position.distance_to(person.global_position) <= float(record.customer_alert_distance):
			RunState.story_flags[str(record.activation_story_flag)] = true
			return

func build_guarded_envelope() -> void:
	var record = area_record().guarded_earnings
	if RunState.rewarded_ids.has(str(record.id)):
		return
	money_pickup = Node2D.new()
	money_pickup.set_script(MoneyPickupScript)
	money_pickup.player = player
	money_pickup.reward_id = str(record.id)
	money_pickup.guard_enemy_id = str(record.guard_enemy_id)
	money_pickup.guard_hint = str(record.get("guard_hint","Defeat the shadow host first"))
	money_pickup.amount = int(record.amount)
	money_pickup.collect_distance = float(record.collect_distance)
	money_pickup.interact_distance = float(record.interact_distance)
	money_pickup.position = Vector2(float(record.position[0]),float(record.position[1]))
	add_child(money_pickup)

func build_shadow_host() -> void:
	if area_id != "suite_one":
		return
	var record = settings.enemies.shadow_host
	if RunState.defeated_enemies.has(str(record.id)):
		return
	shadow_host = CharacterBody2D.new()
	shadow_host.set_script(ShadowHostScript)
	shadow_host.player = player
	shadow_host.record = record
	shadow_host.position = Vector2(float(record.position[0]),float(record.position[1]))
	shadow_host.shot_requested.connect(spawn_enemy_projectile)
	shadow_host.defeated_at.connect(clear_host_projectiles)
	add_child(shadow_host)

func spawn_enemy_projectile(origin: Vector2, direction: Vector2) -> void:
	if RunState.defeated or player.input_locked:
		return
	var record = settings.enemies.shadow_host
	var shot = CharacterBody2D.new()
	shot.set_script(EnemyProjectileScript)
	shot.player = player
	shot.position = origin
	shot.velocity = direction * float(record.projectile_speed)
	shot.damage = int(record.projectile_damage)
	shot.radius = float(record.projectile_radius)
	shot.remaining_life = float(record.projectile_lifetime)
	shot.visual_height = float(record.visual_height)
	shot.protection_seconds = float(settings.player.hit_protection_seconds)
	add_child(shot)

func clear_host_projectiles(_floor_position: Vector2) -> void:
	# Victory removes lingering attacks, so collecting the reward is safe.
	for shot in get_tree().get_nodes_in_group("enemy_projectiles"):
		if shot.get_parent() == self:
			shot.set_physics_process(false)
			shot.queue_free()

func vip_earnings() -> int:
	# Count only this floor's unique customer rewards, independent of spending.
	var total = 0
	for record in settings.vip_room.customers:
		var reward = RunState.rewarded_ids.get(str(record.reward_id),{})
		total += int(reward.get("amount",0))
	return total

func rescue_remaining() -> int:
	var count = 0
	for record in settings.vip_suite_two.rescue_enemies:
		if not RunState.defeated_enemies.has(str(record.id)):
			count += 1
	return count

func rescue_complete() -> bool:
	return rescue_remaining() == 0

func build_evil_customer() -> void:
	if area_id != "suite_two":
		return
	if rescue_complete():
		RunState.defeated_enemies[str(area_record().rescue_clear_id)] = true
		restore_manager_seal()
		return
	if not RunState.story_flags.has(str(area_record().antagonist.revealed_flag)):
		for entry in area_record().rescue_enemies:
			if str(entry.id) == str(settings.enemies.evil_customer.id) or RunState.defeated_enemies.has(str(entry.id)):
				continue
			var preview = Node2D.new()
			preview.set_script(EvilCustomerScript)
			preview.player = player
			preview.record = area_record().antagonist.duplicate(true)
			preview.record["preview_name"] = str(entry.name)
			preview.record["coat_color"] = str(entry.get("coat_color","36344d"))
			preview.position = Vector2(float(entry.position[0]),float(entry.position[1]))
			guard_previews.append(preview)
			add_child(preview)
	antagonist = Node2D.new()
	antagonist.set_script(EvilCustomerScript)
	antagonist.player = player
	antagonist.record = area_record().antagonist.duplicate(true)
	antagonist.record["returning_guards"] = RunState.story_flags.has(str(area_record().antagonist.revealed_flag))
	antagonist.record["remaining_count"] = rescue_remaining()
	var spot = area_record().antagonist.position
	antagonist.position = Vector2(float(spot[0]),float(spot[1]))
	antagonist.transformed_at.connect(spawn_evil_customer_enemy)
	add_child(antagonist)

func spawn_evil_customer_enemy(_spot: Vector2) -> void:
	if RunState.defeated or not rescue_enemies.is_empty():
		return
	for preview in guard_previews:
		if is_instance_valid(preview):
			preview.queue_free()
	guard_previews.clear()
	var record = settings.enemies.evil_customer
	RunState.story_flags[str(record.activation_story_flag)] = true
	for entry in area_record().rescue_enemies:
		if RunState.defeated_enemies.has(str(entry.id)):
			continue
		var guard = CharacterBody2D.new()
		guard.set_script(BouncerScript)
		guard.player = player
		guard.enemy_id = str(entry.id)
		guard.display_name = str(entry.name)
		guard.coat_color = Color(entry.get("coat_color","36344d"))
		guard.pack_members = rescue_enemies
		guard.activation_story_flag = str(record.activation_story_flag)
		guard.max_health = int(entry.health)
		guard.speed = float(entry.speed)
		guard.radius = float(record.radius)
		guard.attack_range = float(record.attack_range)
		guard.attack_damage = int(record.attack_damage)
		guard.windup_seconds = float(record.windup_seconds)
		guard.strike_seconds = float(record.strike_seconds)
		guard.recovery_seconds = float(record.recovery_seconds)
		guard.protection_seconds = float(settings.player.hit_protection_seconds)
		var a = record.practice_area
		guard.practice_area = Rect2(float(a[0]),float(a[1]),float(a[2]),float(a[3]))
		guard.obstacles.append_array(tables)
		guard.position = Vector2(float(entry.position[0]),float(entry.position[1]))
		guard.defeated_at.connect(on_rescue_guard_defeated)
		rescue_enemies.append(guard)
		if not is_instance_valid(bouncer):
			bouncer = guard # Retain the leader handle for existing inspection.
		add_child(guard)
		guard.collision_mask = 15 # Include other enemies, so captors cannot stack.

func on_rescue_guard_defeated(spot: Vector2) -> void:
	if not rescue_complete():
		return
	RunState.defeated_enemies[str(area_record().rescue_clear_id)] = true
	RunState.story_flags["nia_rescued"] = true
	drop_manager_seal(spot)

func drop_manager_seal(spot: Vector2) -> void:
	var key_id = str(area_record().seal.id)
	if not RunState.collected_keys.has(key_id):
		RunState.pending_key_drops[key_id] = [spot.x,spot.y]
		restore_manager_seal()

func restore_manager_seal() -> void:
	var record = area_record().seal
	var key_id = str(record.id)
	if RunState.collected_keys.has(key_id) or not RunState.pending_key_drops.has(key_id):
		return
	var key = Node2D.new()
	key.set_script(KeyPickupScript)
	key.player = player
	key.key_id = key_id
	key.display_name = str(record.display_name)
	key.collect_distance = float(record.collect_distance)
	var spot = RunState.pending_key_drops[key_id]
	key.position = Vector2(float(spot[0]),float(spot[1]))
	add_child(key)

func build_distress_cue() -> void:
	if area_id != "vip":
		return
	distress_bubble = CanvasLayer.new()
	distress_bubble.set_script(ThoughtBubbleScript)
	distress_bubble.continue_text = "Continue  [Enter]"
	distress_bubble.continued.connect(advance_distress_cue)
	add_child(distress_bubble)
	distress_audio = AudioStreamPlayer.new()
	distress_audio.stream = load(str(settings.vip_room.distress.audio_path)) as AudioStream
	distress_audio.volume_db = -5
	add_child(distress_audio)
	call_deferred("maybe_start_distress_cue")

func maybe_start_distress_cue() -> void:
	var record = settings.vip_room.distress
	if RunState.defeated or room_transition_active or opening_thought.is_open or RunState.story_flags.has(str(record.heard_flag)):
		return
	if not RunState.rewarded_ids.has(str(settings.vip_suite_one.guarded_earnings.id)) or rescue_complete():
		return
	player.input_locked = true
	player.shot_pending = false
	distress_stage = 1
	distress_bubble.open_thought(str(record.relief_thought))

func advance_distress_cue() -> void:
	if distress_stage == 1:
		distress_stage = 2
		distress_audio.play()
		distress_bubble.open_thought(str(settings.vip_room.distress.help_thought))
	else:
		RunState.story_flags[str(settings.vip_room.distress.heard_flag)] = true
		distress_stage = 0
		player.input_locked = false
		player.shot_pending = false

func build_restart_confirmation() -> void:
	restart_confirmation = ConfirmationDialog.new()
	restart_confirmation.title = "Retry this level?"
	restart_confirmation.dialog_text = "Retry at this room’s entrance with full health/stamina?\nDefeated enemies, earnings, purchases and keys stay recorded." if area_id != "main" else "Restart Level 1? This attempt's earnings and progress will reset."
	restart_confirmation.ok_button_text = "Retry room" if area_id != "main" else "Retry Level 1"
	restart_confirmation.cancel_button_text = "Keep playing"
	restart_confirmation.process_mode = Node.PROCESS_MODE_ALWAYS
	restart_confirmation.confirmed.connect(restart_attempt)
	restart_confirmation.canceled.connect(cancel_restart_request)
	add_child(restart_confirmation)

func request_restart() -> void:
	if restart_confirmation.visible or restarting:
		return
	restart_previous_lock = player.input_locked
	player.input_locked = true
	player.shot_pending = false
	restart_confirmation.popup_centered(Vector2i(600,180))
	restart_confirmation.get_cancel_button().grab_focus()

func cancel_restart_request() -> void:
	restart_confirmation.hide()
	player.input_locked = restart_previous_lock
	player.shot_pending = false

func checker_color(column: int, row: int) -> Color:
	var palette = settings.room.checkerboard
	return Color(palette.color_a if (column+row)%2 == 0 else palette.color_b)

func draw_checkerboard(floor_rect: Rect2) -> void:
	var tile = float(settings.room.checkerboard.tile_size)
	for row in range(int(ceil(floor_rect.size.y/tile))):
		for column in range(int(ceil(floor_rect.size.x/tile))):
			var corner = floor_rect.position+Vector2(column,row)*tile
			var cell = Rect2(corner,Vector2.ONE*tile).intersection(floor_rect)
			draw_rect(cell,checker_color(column,row))

func draw_lounge_floor(floor_rect: Rect2) -> void:
	# Low-contrast boards give the room texture without competing with attacks.
	var palette = settings.room.lounge_floor
	draw_rect(floor_rect,Color(palette.base_color))
	var height = float(palette.board_height)
	var length = float(palette.board_length)
	var seam = Color(palette.seam_color)
	for row in range(int(ceil(floor_rect.size.y/height))):
		var y = floor_rect.position.y+float(row)*height
		draw_line(Vector2(floor_rect.position.x,y),Vector2(floor_rect.end.x,y),seam,1)
		var offset = length*0.5 if row%2 else 0.0
		for column in range(int(ceil(floor_rect.size.x/length))+1):
			var x = floor_rect.position.x+float(column)*length+offset
			if x < floor_rect.end.x:
				draw_line(Vector2(x,y),Vector2(x,minf(y+height,floor_rect.end.y)),seam,1)

func draw_lounge_stage(rect: Rect2) -> void:
	# This is a visual stage treatment, not a new movement obstacle.
	var palette = settings.room.lounge_floor
	var stage = StyleBoxFlat.new()
	stage.bg_color = Color(palette.stage_color)
	stage.border_color = Color(palette.stage_trim)
	stage.set_border_width_all(2)
	stage.set_corner_radius_all(18)
	stage.shadow_color = Color(0.6,0.15,0.45,0.2)
	stage.shadow_size = 8
	draw_style_box(stage,rect)
	for index in range(1,int(rect.size.x/64)):
		var light = Vector2(rect.position.x+float(index)*64,rect.end.y-5)
		draw_circle(light,3,Color("de8bc2"))

func draw_club_lights() -> void:
	# Floor-only colour pools: no full-screen flashing or overlay above combat.
	var config = settings.room.club_lights
	if not RunState.club_lights_enabled or area_id not in config.active_areas:
		return
	for index in range(config.spots.size()):
		var spot = config.spots[index]
		var phase = light_clock*TAU/float(config.cycle_seconds)+float(index)*PI
		var base = Vector2(float(spot.position[0]),float(spot.position[1]))
		var center = base+Vector2(sin(phase)*float(config.sweep_distance),cos(phase*0.5)*24)
		var color = Color(spot.color)
		color.a = float(config.opacity)*(0.8+0.2*sin(phase))
		var radius = float(config.radius)
		# A faint cone from a ceiling fixture toward a flattened light pool.
		var source = Vector2(base.x,settings.room.top+12)
		var cone = color
		cone.a *= 0.25
		draw_colored_polygon(PackedVector2Array([source,center+Vector2(-radius,0),center+Vector2(radius,0)]),cone)
		draw_set_transform(center,0,Vector2(1,0.4))
		draw_circle(Vector2.ZERO,radius,color)
		color.a *= 0.5
		draw_circle(Vector2.ZERO,radius*0.65,color)
		draw_set_transform(Vector2.ZERO)
		draw_circle(source,5,Color(spot.color))

func all_vip_rooms_finished() -> bool:
	return (RunState.defeated_enemies.has(str(settings.enemies.vip_bouncer.id))
		and RunState.defeated_enemies.has(str(settings.enemies.shadow_host.id))
		and rescue_complete()
		and RunState.rewarded_ids.has(str(settings.vip_suite_one.guarded_earnings.id))
		and RunState.rewarded_ids.has(str(settings.vip_suite_two.guarded_earnings.id))
		and RunState.collected_keys.has(str(settings.vip_suite_two.seal.id)))

func update_honey_celebration(delta: float) -> void:
	if area_id != "vip" or poles.is_empty() or opening_thought.is_open or dialogue_box.is_open or restart_confirmation.visible or (is_instance_valid(distress_bubble) and distress_bubble.is_open):
		return
	var record = settings.vip_room.honey_celebration
	var pole = poles[0]
	if honey_stage.is_empty():
		if house_mom_encounter_active():
			return
		if player.on_pole or not honey_victory_ready() or RunState.story_flags.has(str(record.flag)):
			return
		for dancer in dancers:
			if dancer.display_name == str(record.dancer_name):
				honey_performer = dancer
		if not is_instance_valid(honey_performer):
			return
		honey_home = honey_performer.position
		pole.reserved_by_dancer = true
		honey_stage = "walking"
	var target = pole.position+Vector2(18,-24)
	if honey_stage == "walking":
		honey_performer.position = honey_performer.position.move_toward(target,float(record.walk_speed)*delta)
		if honey_performer.position.distance_to(target) < 1:
			honey_stage = "dancing"
			honey_performer.is_pole_dancing = true
			honey_performer.pose_clock = 0
			honey_dance_remaining = float(record.dance_seconds)
			pole.start_money_rain(honey_dance_remaining,true)
			celebration_words.text = "Honey: " + str(record.line)
			celebration_remaining = honey_dance_remaining
			celebration_layer.show()
	elif honey_stage == "dancing":
		honey_dance_remaining = maxf(0,honey_dance_remaining-delta)
		if honey_dance_remaining == 0:
			RunState.story_flags[str(record.flag)] = true
			honey_performer.is_pole_dancing = false
			honey_performer.queue_redraw()
			honey_stage = "returning"
	elif honey_stage == "returning":
		honey_performer.position = honey_performer.position.move_toward(honey_home,float(record.walk_speed)*delta)
		if honey_performer.position.distance_to(honey_home) < 1:
			honey_performer.position = honey_home
			pole.reserved_by_dancer = false
			honey_stage = ""

func house_mom_encounter_active() -> bool:
	return ((is_instance_valid(house_mom) and house_mom.transforming)
		or (is_instance_valid(house_mom_enemy) and house_mom_enemy.health > 0))

func build_house_mom() -> void:
	if area_id != "vip":
		return
	if RunState.defeated_enemies.has(str(settings.enemies.house_mom.id)):
		restore_house_mom_reward()
		return
	house_mom = Node2D.new()
	house_mom.set_script(HouseMomScript)
	house_mom.player = player
	house_mom.record = settings.vip_room.house_mom
	var spot = house_mom.record.position
	house_mom.position = Vector2(float(spot[0]),float(spot[1]))
	house_mom.transformed_at.connect(spawn_house_mom_enemy)
	add_child(house_mom)

func spawn_house_mom_enemy(spot: Vector2) -> void:
	if RunState.defeated or is_instance_valid(house_mom_enemy):
		return
	var record = settings.enemies.house_mom
	RunState.story_flags[str(record.activation_story_flag)] = true
	house_mom_enemy = CharacterBody2D.new()
	house_mom_enemy.set_script(BouncerScript)
	house_mom_enemy.player = player
	house_mom_enemy.enemy_id = str(record.id)
	house_mom_enemy.display_name = str(settings.vip_room.house_mom.display_name)
	house_mom_enemy.coat_color = Color(record.coat_color)
	house_mom_enemy.activation_story_flag = str(record.activation_story_flag)
	house_mom_enemy.max_health = int(record.health)
	house_mom_enemy.speed = float(record.speed)
	house_mom_enemy.radius = float(record.radius)
	house_mom_enemy.attack_range = float(record.attack_range)
	house_mom_enemy.attack_damage = int(record.attack_damage)
	house_mom_enemy.windup_seconds = float(record.windup_seconds)
	house_mom_enemy.strike_seconds = float(record.strike_seconds)
	house_mom_enemy.recovery_seconds = float(record.recovery_seconds)
	house_mom_enemy.protection_seconds = float(settings.player.hit_protection_seconds)
	var bounds = record.practice_area
	house_mom_enemy.practice_area = Rect2(float(bounds[0]),float(bounds[1]),float(bounds[2]),float(bounds[3]))
	house_mom_enemy.obstacles.append_array(poles)
	house_mom_enemy.obstacles.append_array(tables)
	house_mom_enemy.position = spot
	house_mom_enemy.defeated_at.connect(on_house_mom_defeated)
	add_child(house_mom_enemy)

func on_house_mom_defeated(_spot: Vector2) -> void:
	restore_house_mom_reward()

func restore_house_mom_reward() -> void:
	var record = settings.vip_room.house_mom.reward
	if RunState.rewarded_ids.has(str(record.id)) or is_instance_valid(house_mom_reward):
		return
	house_mom_reward = Node2D.new()
	house_mom_reward.set_script(MoneyPickupScript)
	house_mom_reward.player = player
	house_mom_reward.reward_id = str(record.id)
	house_mom_reward.amount = int(record.amount)
	house_mom_reward.collect_distance = float(record.collect_distance)
	house_mom_reward.interact_distance = float(record.interact_distance)
	house_mom_reward.position = Vector2(float(record.position[0]),float(record.position[1]))
	add_child(house_mom_reward)
	house_mom_reward.label.position.x = -180

func build_test_menu() -> void:
	if not development_tools_enabled():
		return
	test_ui = CanvasLayer.new()
	test_ui.layer = 120
	test_ui.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(test_ui)
	var button = Button.new()
	button.text = "TEST LEVELS (F2)"
	button.position = Vector2(650,18)
	button.size = Vector2(190,36)
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(open_test_menu)
	test_ui.add_child(button)
	var badge = Label.new()
	badge.text = "TEST RUN — prepared progress"
	badge.position = Vector2(650,60)
	badge.add_theme_font_size_override("font_size",16)
	badge.modulate = Color("ffce8b")
	badge.visible = RunState.test_run
	test_ui.add_child(badge)
	test_menu = Window.new()
	test_menu.title = "Heels of Hell — testing shortcuts"
	test_menu.transient = true
	test_menu.exclusive = true
	test_menu.unresizable = true
	test_menu.process_mode = Node.PROCESS_MODE_ALWAYS
	test_menu.visible = false
	test_menu.close_requested.connect(close_test_menu)
	test_menu.window_input.connect(handle_test_menu_key)
	add_child(test_menu)
	var background = Panel.new()
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	test_menu.add_child(background)
	var layout = VBoxContainer.new()
	layout.position = Vector2(24,20)
	layout.size = Vector2(672,570)
	layout.add_theme_constant_override("separation",8)
	test_menu.add_child(layout)
	test_status = Label.new()
	test_status.text = "Choose a starting point for testing.\nA confirmed jump replaces this run and prepares earlier progress."
	test_status.custom_minimum_size = Vector2(0,62)
	test_status.add_theme_font_size_override("font_size",19)
	layout.add_child(test_status)
	for preset in settings.testing.level_presets:
		var choice = Button.new()
		choice.text = str(preset.label)+"\n"+str(preset.description)
		choice.custom_minimum_size.y = 52
		choice.add_theme_font_size_override("font_size",17)
		choice.pressed.connect(request_test_jump.bind(preset))
		layout.add_child(choice)
	var close_button = Button.new()
	close_button.text = "Keep playing / Close"
	close_button.custom_minimum_size.y = 40
	close_button.pressed.connect(close_test_menu)
	layout.add_child(close_button)
	test_jump_confirmation = ConfirmationDialog.new()
	test_jump_confirmation.title = "Start a prepared test run?"
	test_jump_confirmation.ok_button_text = "Start test run"
	test_jump_confirmation.cancel_button_text = "Cancel"
	test_jump_confirmation.confirmed.connect(confirm_test_jump)
	test_jump_confirmation.canceled.connect(cancel_test_jump)
	test_menu.add_child(test_jump_confirmation)

func open_test_menu() -> void:
	if not is_instance_valid(test_menu) or test_menu.visible or restarting or changing_room or room_transition_active:
		return
	if restart_confirmation.visible:
		return
	test_previous_lock = player.input_locked
	test_previous_pause = get_tree().paused
	player.input_locked = true
	player.shot_pending = false
	get_tree().paused = true
	test_menu.popup_centered(Vector2i(720,620))

func close_test_menu() -> void:
	if not is_instance_valid(test_menu) or not test_menu.visible:
		return
	test_jump_confirmation.hide()
	pending_test_preset.clear()
	test_menu.hide()
	get_tree().paused = test_previous_pause
	player.input_locked = test_previous_lock
	player.shot_pending = false

func handle_test_menu_key(event: InputEvent) -> void:
	if test_jump_confirmation.visible:
		return
	if event.is_action_pressed("cancel_purchase") or event.is_action_pressed("open_test_menu"):
		close_test_menu()

func request_test_jump(preset: Dictionary) -> void:
	if not test_menu.visible:
		return
	pending_test_preset = preset.duplicate(true)
	test_jump_confirmation.dialog_text = str(preset.label)+"\nThis replaces your current run. Earlier progress will be prepared."
	test_jump_confirmation.popup_centered(Vector2i(620,180))
	test_jump_confirmation.get_cancel_button().grab_focus()

func confirm_test_jump() -> void:
	if pending_test_preset.is_empty() or changing_room:
		return
	var preset = pending_test_preset.duplicate(true)
	test_jump_confirmation.hide()
	var destination = load(str(preset.scene))
	if not destination is PackedScene:
		test_status.text = "That level could not be opened. Your run is unchanged."
		return
	if str(preset.id) not in ["main","vip","suite_one","suite_two","vip_house_mom","vip_celebration","office"]:
		test_status.text = "Unknown test setup. Your run is unchanged."
		return
	changing_room = true
	call_deferred("finish_test_jump",preset,destination)

func finish_test_jump(preset: Dictionary, destination: PackedScene) -> void:
	RunState.prepare_test_run(str(preset.id),settings)
	RunState.arrival_position = Vector2(float(preset.spawn[0]),float(preset.spawn[1]))
	RunState.has_arrival_position = true
	get_tree().paused = test_previous_pause
	get_tree().change_scene_to_packed(destination)

func cancel_test_jump() -> void:
	test_jump_confirmation.hide()
	pending_test_preset.clear()

func honey_victory_ready() -> bool:
	# Every configured Level2 enemy must be defeated, including both suites.
	for enemy_id in settings.vip_room.honey_celebration.required_enemy_ids:
		if not RunState.defeated_enemies.has(str(enemy_id)):
			return false
	return true

func leave_dialogue_without_choice() -> void:
	# Separate from either spoken fight reply: leaving has no gameplay penalty.
	active_friendly = null
	player.input_locked = false
	player.shot_pending = false

func build_room_transition() -> void:
	transition_layer = CanvasLayer.new()
	transition_layer.layer = 200
	add_child(transition_layer)
	transition_shade = ColorRect.new()
	transition_shade.size = get_viewport_rect().size
	transition_shade.color = Color(0,0,0,0)
	transition_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	transition_layer.add_child(transition_shade)
	transition_title = Label.new()
	transition_title.position = Vector2(260,350)
	transition_title.size = Vector2(760,70)
	transition_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	transition_title.add_theme_font_size_override("font_size",34)
	transition_title.add_theme_color_override("font_shadow_color",Color.BLACK)
	transition_title.add_theme_constant_override("shadow_offset_x",2)
	transition_title.add_theme_constant_override("shadow_offset_y",2)
	transition_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	transition_title.modulate.a = 0
	transition_layer.add_child(transition_title)
	if RunState.room_transition_pending:
		RunState.room_transition_pending = false
		start_arrival_transition()

func start_arrival_transition() -> void:
	room_transition_active = true
	var previous_lock = player.input_locked
	player.input_locked = true
	player.shot_pending = false
	transition_shade.color.a = float(settings.room.transitions.get("maximum_darkness",0.55))
	transition_shade.mouse_filter = Control.MOUSE_FILTER_STOP
	transition_title.text = "MAIN FLOOR" if area_id == "main" else str(area_record().title)
	transition_title.modulate.a = 1
	var config = settings.room.transitions
	var arrival = player.position
	var room_center = Vector2(settings.room.left+settings.room.width*0.5,settings.room.top+settings.room.height*0.5)
	player.position = arrival-(room_center-arrival).normalized()*float(config.arrival_step_pixels)
	var tween = create_tween().set_parallel(true)
	tween.tween_property(transition_shade,"color:a",0.0,float(config.fade_in_seconds))
	tween.tween_property(player,"position",arrival,float(config.fade_in_seconds))
	tween.tween_property(transition_title,"modulate:a",0.0,0.3).set_delay(float(config.title_hold_seconds))
	await get_tree().create_timer(float(config.fade_in_seconds),false).timeout
	room_transition_active = false
	transition_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	player.input_locked = previous_lock
	if area_id == "vip":
		maybe_start_distress_cue()


func main_interaction_target() -> Node2D:
	# Mirror the existing E dispatch order; this function never performs an action.
	if player.on_pole:
		return mounted_pole
	for pole in poles:
		if pole.is_player_near():
			return pole
	if is_instance_valid(vip_door) and vip_door.is_player_near():
		return vip_door
	for door in extra_doors:
		if door.is_player_near():
			return door
	if is_instance_valid(bar) and bar.is_player_near():
		return bar
	for pickup in [house_mom_reward,money_pickup]:
		if is_instance_valid(pickup) and not pickup.is_queued_for_deletion() and not pickup.is_guarded() and pickup.is_player_near() and not RunState.rewarded_ids.has(pickup.reward_id):
			return pickup
	return nearest_friendly()


func development_tools_enabled() -> bool:
	# Editor/debug builds retain testing; a normal release starts without shortcuts.
	return (OS.has_feature("editor") or OS.is_debug_build()) and bool(settings.testing.get("level_menu_enabled",false))


func watch_enemy_feedback(node: Node) -> void:
	if node.get_parent()!=self or not node is CharacterBody2D or not node.has_signal("defeated_at") or node.has_meta("feedback_connected"):
		return
	node.set_meta("feedback_connected",true)
	var record = settings.presentation.get("combat_feedback",{})
	var color = record.get("hit_color",[3.0,2.5,3.0,1.0])
	node.hit_flash_color = Color(float(color[0]),float(color[1]),float(color[2]),float(color[3]))
	node.defeated_at.connect(show_enemy_defeat)

func show_enemy_defeat(spot: Vector2) -> void:
	var effect = Node2D.new()
	effect.name = "EnemyDefeatFeedback"
	effect.set_script(DefeatFeedbackScript)
	effect.record = settings.presentation.get("combat_feedback",{})
	effect.position = to_local(spot)
	effect.z_index = 15 # Above enemies/props, below the player's silhouette.
	add_child(effect)
