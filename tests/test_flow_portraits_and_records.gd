extends SceneTree
var state: Node
var config: Dictionary

func _initialize() -> void:
	call_deferred("check")

func check_face(room: Node, person: Node, id: String) -> void:
	room.player.position = person.position
	room.open_customer_dialogue(person)
	assert(room.dialogue_box.is_open and room.player.input_locked)
	assert(room.dialogue_box.portrait_id==id)
	var face = room.dialogue_box.portrait.texture as AtlasTexture
	assert(face!=null and face.region.size.x>0)
	assert(Rect2(Vector2.ZERO,face.atlas.get_size()).encloses(face.region))
	if room.dialogue_box.leave_button.visible:
		room.dialogue_box.leave_conversation()
	else:
		room.dialogue_box.choose(false)
	assert(not room.player.input_locked and room.dialogue_box.portrait.texture==null)

func check() -> void:
	state = root.get_node("RunState")
	config = JSON.parse_string(FileAccess.get_file_as_string("res://data/game_settings.json"))
	state.reset_run()
	var start_path = str(ProjectSettings.get_setting("application/run/main_scene"))
	assert(start_path=="res://scenes/title_screen.tscn")
	var cover = load(start_path).instantiate()
	root.add_child(cover)
	current_scene = cover
	state._process(30)
	assert(state.elapsed_seconds==0 and not state.run_started)
	var enter = InputEventKey.new()
	enter.keycode = KEY_ENTER
	enter.physical_keycode = 0
	enter.pressed = true
	enter.echo = true
	Input.parse_input_event(enter.duplicate())
	assert(not cover.starting)
	enter.echo = false
	Input.parse_input_event(enter.duplicate())
	cover.start_night() # Double activation must still create one first room.
	await create_timer(.3).timeout
	var room = current_scene
	assert(room.area_id=="main" and state.run_started and not state.test_run)
	assert(room.opening_thought.is_open and room.player.input_locked)
	room.opening_thought.continue_night()
	room.bouncer.set_physics_process(false)
	for dancer in room.dancers: check_face(room,dancer,dancer.display_name.to_lower())
	room.dialogue_box.show_conversation(config.office.manager_dialogue,"manager")
	assert(room.dialogue_box.portrait_id=="manager")
	room.dialogue_box.dismiss()
	for customer in room.customers: check_face(room,customer,str(customer.cast_art.art_id()))
	room.player.position = room.customer.position
	room.open_customer_dialogue(room.customer)
	assert(room.dialogue_box.emblem.modulate==Color("8affdf"))
	room.dialogue_box.choose(true)
	assert(room.customer.paid and state.total_recovered==room.customer.payment)
	room.queue_free()
	await process_frame
	for stage in ["vip","suite_two"]:
		state.prepare_test_run(stage,config)
		room = load("res://scenes/vip_room.tscn" if stage=="vip" else "res://scenes/vip_suite_two.tscn").instantiate()
		root.add_child(room)
		current_scene = room
		await process_frame
		if room.opening_thought.is_open: room.opening_thought.continue_night()
		if is_instance_valid(room.bouncer): room.bouncer.set_physics_process(false)
		for dancer in room.dancers: check_face(room,dancer,dancer.display_name.to_lower())
		for customer in room.customers: check_face(room,customer,str(customer.cast_art.art_id()))
		if stage=="vip": check_face(room,room.house_mom,"velvet_human")
		room.queue_free()
		await process_frame
	# Isolated record files: never read/write the player's real personal best.
	state.best_time_path = ProjectSettings.globalize_path("res://../../work/polish/flow-batch/best-time-test-%d.cfg" % Time.get_ticks_usec())
	state.record_persistence_enabled = true
	state.best_normal_seconds = 0
	state.reset_run()
	state.begin_run_timer()
	state.elapsed_seconds = 315.4
	state.finish_run()
	assert(state.new_best_this_run and state.best_time_save_ok and state.best_normal_seconds==315.4)
	assert(state.format_run_time(315.4)=="5:15.4")
	var saved_path = state.best_time_path
	state.reset_run()
	assert(state.best_normal_seconds==315.4 and state.elapsed_seconds==0)
	state.begin_run_timer()
	state.elapsed_seconds = 400
	state.finish_run()
	assert(not state.new_best_this_run and state.best_normal_seconds==315.4)
	state.reset_run()
	state.begin_run_timer()
	state.elapsed_seconds = 300.2
	state.finish_run()
	assert(state.new_best_this_run and state.best_normal_seconds==300.2)
	var reader = load("res://scripts/run_state.gd").new()
	reader.load_best_time(saved_path)
	assert(is_equal_approx(reader.best_normal_seconds,300.2))
	reader.free()
	state.reset_run()
	state.test_run = true
	state.begin_run_timer()
	state.elapsed_seconds = 1
	state.finish_run()
	assert(not state.new_best_this_run and state.best_normal_seconds==300.2)
	var stopped = state.elapsed_seconds
	state._process(10)
	assert(state.elapsed_seconds==stopped)
	state.reset_run()
	assert(state.elapsed_seconds==0 and state.best_normal_seconds==300.2)
	print("PASS: real title entry/echo guard/no title time; normal room and portraits match all friendly speakers; dialogue closes/input restored/payment once; persistent faster-only personal best, reset keeps best, test runs excluded, escape freezes time")
	quit()
