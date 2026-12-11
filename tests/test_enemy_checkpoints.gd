extends SceneTree
func _initialize() -> void:
	call_deferred("check")
func check() -> void:
	var state = root.get_node("RunState")
	var config = JSON.parse_string(FileAccess.get_file_as_string("res://data/game_settings.json"))
	state.prepare_test_run("suite_two",config)
	var room = load("res://scenes/vip_suite_two.tscn").instantiate()
	root.add_child(room)
	current_scene = room
	await process_frame
	room.antagonist.begin_transformation()
	room.player.position = Vector2(250,410)
	await create_timer(2.65).timeout
	assert(room.rescue_enemies.size() == 4)
	room.rescue_enemies[0].take_damage(room.rescue_enemies[0].max_health)
	await process_frame
	assert(room.rescue_remaining() == 3)
	state.take_damage(40)
	assert(state.buy_healing(20,30).success)
	var money = state.available_money
	var total = state.total_recovered
	var spent = state.total_spent
	state.take_damage(999)
	room.restart_button.pressed.emit()
	await create_timer(0.2).timeout
	room = current_scene
	assert(room.area_id == "suite_two" and room.player.position == Vector2(250,410))
	assert(state.health == 100 and state.stamina == 100 and state.test_run)
	assert(room.rescue_remaining() == 3 and state.defeated_enemies.has("suite_two_evil_customer"))
	assert(state.available_money == money and state.total_recovered == total and state.total_spent == spent)
	await create_timer(2.65).timeout
	assert(room.rescue_enemies.size() == 3)
	for guard in room.rescue_enemies:
		guard.take_damage(guard.max_health)
	await process_frame
	assert(room.rescue_complete())
	var seal = state.pending_key_drops["manager_seal"]
	room.player.position = Vector2(seal[0],seal[1])
	await physics_frame
	await physics_frame
	assert(state.collected_keys.has("manager_seal"))
	room.player.position = room.money_pickup.position
	assert(room.money_pickup.try_collect(true))
	money = state.available_money
	total = state.total_recovered
	state.take_damage(999)
	room.restart_button.pressed.emit()
	await create_timer(0.2).timeout
	assert(current_scene.area_id == "suite_two" and current_scene.rescue_complete())
	assert(not is_instance_valid(current_scene.antagonist) and not is_instance_valid(current_scene.money_pickup))
	assert(state.available_money == money and state.total_recovered == total and state.total_spent == spent and state.collected_keys.has("manager_seal"))
	state.reset_run()
	assert(state.progress_checkpoint_scene.is_empty() and state.defeated_enemies.is_empty() and state.total_recovered == 0)
	print("PASS: each captor kill retained on death, safe same-suite entrance, full health/stamina/test marker, purchases and money retained, remaining guards only, key/reward once, full new-run reset")
	quit()
