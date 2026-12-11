extends SceneTree
var state: Node
func _initialize() -> void:
	call_deferred("check")
func travel(room: Node, door: Node) -> Node:
	room.player.position = door.position+Vector2(-50,0)
	assert(door.extra_requirement_message().is_empty())
	assert(door.interact())
	await create_timer(.42).timeout
	return current_scene
func talk(room: Node, person: Node) -> void:
	room.player.position = person.position
	room.open_customer_dialogue(person)
	assert(room.dialogue_box.is_open)
	room.dialogue_box.choose(true)
func collect(room: Node) -> void:
	room.player.position = room.money_pickup.position+Vector2(60,0)
	assert(room.money_pickup.try_collect(true))
func check() -> void:
	state = root.get_node("RunState")
	state.reset_run()
	var room = load("res://scenes/room.tscn").instantiate()
	root.add_child(room)
	current_scene = room
	await process_frame
	assert(not state.test_run)
	room.opening_thought.continue_night()
	talk(room,room.friendly_dancer)
	for person in room.customers.slice(0,2):
		talk(room,person)
	collect(room)
	room.bouncer.take_damage(99999)
	await process_frame
	room.player.position = room.vip_key_pickup.position
	await physics_frame
	await physics_frame
	assert(state.total_recovered>=500 and state.collected_keys.has("vip_key"))
	room.player.position = room.vip_door.position
	assert(room.vip_door.interact() and room.vip_door.unlocked)
	room = await travel(room,room.vip_door)
	assert(room.area_id=="vip")
	room.opening_thought.continue_night()
	talk(room,room.dancers[0])
	for person in room.customers:
		talk(room,person)
	room.bouncer.take_damage(99999)
	talk(room,room.dancers[1])
	await process_frame
	room = await travel(room,room.extra_doors[0])
	assert(room.area_id=="suite_one")
	room.shadow_host.take_damage(99999)
	await process_frame
	collect(room)
	room = await travel(room,room.vip_door)
	assert(room.area_id=="vip")
	while room.distress_bubble.is_open:
		room.distress_bubble.continue_night()
	room = await travel(room,room.extra_doors[1])
	assert(room.area_id=="suite_two")
	talk(room,room.antagonist)
	await create_timer(2.7).timeout
	for enemy in room.rescue_enemies:
		enemy.take_damage(99999)
	await process_frame
	var seal = state.pending_key_drops["manager_seal"]
	room.player.position = Vector2(seal[0],seal[1])
	await physics_frame
	await physics_frame
	collect(room)
	room = await travel(room,room.vip_door)
	assert(room.area_id=="vip" and state.collected_keys.has("manager_seal"))
	room.player.position = room.bar.position
	assert(room.bar.open_menu())
	room.bar.select_upgrade()
	room.bar.confirm_purchase()
	assert(state.gun_upgraded)
	room.bar.close_menu()
	room = await travel(room,room.extra_doors[2])
	assert(room.area_id=="office" and not state.test_run)
	room.opening_thought.continue_night()
	room.player.position = Vector2(460,450)
	room._process(.01)
	await create_timer(2.2).timeout
	for enemy in room.final_enemies:
		enemy.take_damage(99999)
	await process_frame
	await process_frame
	await create_timer(.8).timeout
	room.player.position = room.manager.position+Vector2(-130,0)
	var event = InputEventKey.new()
	event.physical_keycode = KEY_E
	event.pressed = true
	room._unhandled_input(event)
	assert(room.dialogue_box.is_open)
	room.dialogue_box.choose(true)
	await create_timer(2.2).timeout
	room.manager.take_damage(99999)
	await process_frame
	room.update_nia_victory()
	assert(not room.nia_victory_active())
	assert(not is_instance_valid(room.money_pickup))
	room.player.position = room.pay_closet.position+Vector2(0,60)
	room.open_pay_closet()
	collect(room)
	room.update_nia_victory()
	assert(room.nia_victory_active())
	room.nia_victory.finish()
	room.player.position = room.exit_position()
	room._unhandled_input(event)
	assert(room.escaped and state.run_finished and not state.test_run)
	assert(state.total_recovered==state.available_money+state.total_spent)
	print("PASS: normal fresh-start route main→VIP→Suite1→VIP→Suite2 rescue/seal→VIP upgrade→office three/boss/reward→escape; no prepared-progress shortcuts. Automated positioning/lethal damage accelerates traversal, not a human balance playtest.")
	quit()
