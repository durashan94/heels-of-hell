extends SceneTree
func _initialize() -> void:
	call_deferred("check")
func key(room: Node, value: int) -> void:
	var event = InputEventKey.new()
	event.physical_keycode = value
	event.pressed = true
	room._unhandled_input(event)
func check() -> void:
	var state = root.get_node("RunState")
	var config = JSON.parse_string(FileAccess.get_file_as_string("res://data/game_settings.json"))
	var scenes = {"main":"room","vip":"vip_room","suite_one":"vip_suite_one","suite_two":"vip_suite_two","office":"office"}
	for stage in scenes:
		state.prepare_test_run(stage,config)
		var room = load("res://scenes/%s.tscn" % scenes[stage]).instantiate()
		root.add_child(room)
		current_scene = room
		await process_frame
		if room.opening_thought.is_open: key(room,KEY_ENTER)
		var ui = room.main_floor_ui
		ui.refresh()
		assert(room.health_label.get_parent()==ui and room.earnings_label.get_parent()==ui)
		assert(room.player.z_index==20 and ui.objective_panel.position==Vector2(32,58))
		for furniture in room.tables+room.poles:
			assert(room.player.z_index>furniture.z_index)
		for dancer in room.dancers:
			assert(not dancer.label.visible and not dancer.has_method("take_damage"))
		for door in [room.vip_door]+room.extra_doors:
			assert(not door.label.visible)
		for enemy in ui.enemies:
			assert(not enemy.label.visible and enemy.z_index<room.player.z_index)
		if stage in ["main","vip"]:
			room.player.position = room.bar.position
			ui.refresh()
			assert(ui.target==room.bar and ui.detail.text.contains("E:"))
			key(room,KEY_E)
			ui.refresh()
			assert(room.bar.menu_open and not ui.context_panel.visible)
			key(room,KEY_ESCAPE)
			assert(not room.player.input_locked)
		elif stage=="suite_one":
			room.shadow_host.set_physics_process(false)
			room.shadow_host.phase = "warning"
			ui.refresh()
			assert(ui.status.text.contains("BEAM CHARGING"))
		elif stage=="suite_two":
			room.player.position = room.antagonist.position
			ui.refresh()
			assert(ui.target==room.antagonist)
			key(room,KEY_E)
			assert(room.dialogue_box.is_open)
			room.dialogue_box.choose(false)
			ui.refresh()
			assert(ui.status.text.contains("HOSTILE REVEAL") and not room.antagonist.label.visible)
		elif stage=="office":
			room.player.position = room.pay_closet.position+Vector2(0,60)
			ui.refresh()
			assert(ui.target==room.pay_closet and ui.detail.text.contains("Locked"))
			assert(not room.encounter_status.visible and not room.action_prompt.visible)
		room.queue_free()
		await process_frame
	print("PASS: all five rooms share fixed HUD/objective/card, player above props, no floating label paragraphs, bar menus restore input, beam/reveal warnings and office closet target match actions")
	quit()
