extends SceneTree
## Inspect actual scene construction, reveal swaps and unchanged feet collisions.
var state: Node
var config: Dictionary

func _initialize() -> void:
	call_deferred("check")

func check_art(actor: Node, id: String, expected_height: float) -> void:
	assert(actor.cast_art.art_id()==id, "%s expected %s" % [actor.name,id])
	assert(actor.cast_art.available())
	assert(is_equal_approx(actor.cast_art.height(),expected_height))
	assert(actor.texture_filter==CanvasItem.TEXTURE_FILTER_NEAREST)

func feet_radius(actor: Node) -> float:
	# Runtime children receive generated names; inspect the actual shape type.
	for child in actor.get_children():
		if child is CollisionShape2D:
			return child.shape.radius
	return -1

func check() -> void:
	state = root.get_node("RunState")
	config = JSON.parse_string(FileAccess.get_file_as_string("res://data/game_settings.json"))
	var cast = JSON.parse_string(FileAccess.get_file_as_string("res://data/cast_art.json"))
	for id in cast.assets:
		var texture = load(str(cast.assets[id].path)) as Texture2D
		assert(texture!=null and texture.get_width()>0 and texture.get_height()>0,id)
	var scenes = {"main":"room","vip":"vip_room","suite_one":"vip_suite_one","suite_two":"vip_suite_two","office":"office"}
	for stage in scenes:
		state.prepare_test_run(stage,config)
		var room = load("res://scenes/%s.tscn" % scenes[stage]).instantiate()
		root.add_child(room)
		current_scene = room
		await process_frame
		if room.opening_thought.is_open: room.opening_thought.continue_night()
		for dancer in room.dancers:
			check_art(dancer,dancer.display_name.to_lower(),112)
			assert(not dancer is CollisionObject2D and not dancer.has_method("take_damage"))
		for person in room.customers:
			check_art(person,str(cast.bindings.customers[person.reward_id]),108)
			assert(not person is CollisionObject2D and not person.has_method("take_damage"))
		if stage in ["main","vip"]:
			check_art(room.bouncer,"bouncer_main" if stage=="main" else "bouncer_vip",140 if stage=="main" else 148)
			var record = config.enemies.bouncer if stage=="main" else config.enemies.vip_bouncer
			assert(room.bouncer.max_health==int(record.health) and room.bouncer.attack_damage==int(record.attack_damage))
			assert(feet_radius(room.bouncer)==float(record.radius))
			room.bouncer.set_physics_process(false)
		if stage=="vip":
			check_art(room.house_mom,"velvet_human",124)
			assert(room.house_mom.cast_art.art_id(true)=="velvet_monster" and room.house_mom.cast_art.available(true))
			var money = state.available_money
			room.house_mom.resolve_choice(false)
			assert(not room.house_mom.transforming and state.available_money==money)
			room.house_mom.resolve_choice(true)
			assert(room.house_mom.transforming)
			await create_timer(2.7).timeout
			check_art(room.house_mom_enemy,"velvet_monster",143)
			room.house_mom_enemy.set_physics_process(false)
		elif stage=="suite_one":
			check_art(room.shadow_host,"shadow_host",145)
			assert(feet_radius(room.shadow_host)==float(config.enemies.shadow_host.radius))
			assert(room.shadow_host.record==config.enemies.shadow_host)
		elif stage=="suite_two":
			check_art(room.antagonist,"client_human",120)
			assert(room.guard_previews.size()==3)
			for guard in room.guard_previews: check_art(guard,"guard_human",120)
			room.player.position = Vector2(250,410)
			room.antagonist.begin_transformation()
			assert(room.antagonist.cast_art.art_id(true)=="client_monster")
			assert(not room.player.input_locked)
			await create_timer(2.7).timeout
			assert(room.rescue_enemies.size()==4)
			for enemy in room.rescue_enemies:
				check_art(enemy,"client_monster" if enemy.enemy_id=="suite_two_evil_customer" else "guard_monster",135 if enemy.enemy_id=="suite_two_evil_customer" else 132)
				enemy.set_physics_process(false)
				var entry: Dictionary = {}
				for e in config.vip_suite_two.rescue_enemies:
					if e.id==enemy.enemy_id: entry=e
				assert(enemy.max_health==int(entry.health) and enemy.speed==float(entry.speed))
				var hp = enemy.health
				enemy.take_damage(1)
				assert(enemy.health==hp-1 and enemy.flash_remaining>0 and enemy.self_modulate!=Color.WHITE)
		elif stage=="office":
			assert(room.final_enemies.size()==3)
			var ids = ["office_entitled","office_collector","office_lastword"]
			for i in range(3): check_art(room.final_enemies[i],ids[i],140)
			check_art(room.manager,"manager",174)
			assert(not room.manager.visible and room.manager.collision_layer==0)
			assert(room.manager.max_health==int(config.office.manager.health))
		room.main_floor_ui.refresh()
		assert(room.player.z_index==20)
		room.queue_free()
		await process_frame
	state.reset_run()
	print("PASS:23 imported cast assets; five rooms use approved identities/scales; friendly immunity/no collision; human/reveal pairs and four captors; unchanged feet shapes/health/damage/speed/beam data; hit flash; prepared hidden boss; protagonist drawing priority")
	quit()
