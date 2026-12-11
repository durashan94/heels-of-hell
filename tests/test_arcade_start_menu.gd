extends SceneTree

func _initialize() -> void:
	call_deferred("check")

func key(code: int, physical: int = 0, echo: bool = false) -> void:
	var event = InputEventKey.new()
	event.keycode = code
	event.physical_keycode = physical
	event.pressed = true
	event.echo = echo
	Input.parse_input_event(event)
	await process_frame
	var release = event.duplicate()
	release.pressed = false
	release.echo = false
	Input.parse_input_event(release)
	await process_frame

func cover() -> Node:
	var state = root.get_node("RunState")
	state.reset_run()
	var menu = load("res://scenes/title_screen.tscn").instantiate()
	root.add_child(menu)
	current_scene = menu
	return menu

func check() -> void:
	var state = root.get_node("RunState")
	var menu = cover()
	await process_frame
	assert(root.gui_get_focus_owner()==menu.start_button)
	assert(menu.stage.performer.input_locked and not menu.stage.performer.on_pole)
	assert(menu.stage.performer.aim_marker_radius==0)
	assert(menu.stage.performer.collision_layer==0 and not menu.stage.performer.is_physics_processing())
	var at = menu.stage.performer.position
	await create_timer(.2).timeout
	assert(menu.stage.clock>0 and menu.stage.performer.position!=at)
	assert(state.elapsed_seconds==0)
	await key(KEY_ENTER,0,true)
	assert(not menu.starting)
	await key(KEY_DOWN)
	assert(menu.selected==1 and root.gui_get_focus_owner()==menu.controls_button,"Down selection=%s focus=%s" % [menu.selected,root.gui_get_focus_owner()])
	await key(KEY_ENTER)
	assert(menu.controls_open and not menu.starting)
	await key(KEY_ESCAPE)
	assert(not menu.controls_open and menu.selected==0 and not menu.starting)
	await key(KEY_DOWN)
	await key(KEY_SPACE)
	assert(menu.controls_open)
	await key(KEY_SPACE)
	assert(not menu.controls_open and not menu.starting)
	menu.queue_free()
	await process_frame
	# Dispatch real input through Godot, not by directly calling a menu handler.
	for variant in [[KEY_ENTER,0],[0,KEY_ENTER],[KEY_KP_ENTER,0],[KEY_SPACE,0]]:
		menu = cover()
		await process_frame
		await key(variant[0],variant[1])
		await create_timer(.15).timeout
		var room = current_scene
		assert(room.area_id=="main" and room.opening_thought.is_open)
		assert(not is_instance_valid(menu))
		assert(state.run_started and not state.test_run and state.total_recovered==0)
		room.queue_free()
		await process_frame
	menu = cover()
	await process_frame
	menu.start_button.pressed.emit()
	menu.start_night() # Multiple activation before replacement stays one start.
	await create_timer(.15).timeout
	assert(current_scene.area_id=="main")
	print("PASS: logical Enter with no physical code, physical Enter, keypad Enter, Space, focused Start signal; real input dispatch; controls navigation/back; echo/double-start guard; live gun-ready idle actor without collision; title time excluded")
	quit()
