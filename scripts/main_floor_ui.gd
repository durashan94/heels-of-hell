extends CanvasLayer
## Shared presentation only: one objective and the exact existing E target.
var room: Node2D
var objective_panel: Panel
var context_panel: Panel
var title: Label
var detail: Label
var status: Label
var guide: Label
var enemy_marker: Label
var selection: Line2D
var combat_marks: Node2D
var target: Node2D
var enemies: Array = []

func words(parent: Node, at: Vector2, extent: Vector2, font_size: int) -> Label:
	var label = Label.new()
	label.position = at
	label.size = extent
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size",font_size)
	label.add_theme_color_override("font_outline_color",Color("110d1b"))
	label.add_theme_constant_override("outline_size",4)
	parent.add_child(label)
	return label

func panel(at: Vector2, extent: Vector2) -> Panel:
	var box = Panel.new()
	box.position = at
	box.size = extent
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style = StyleBoxFlat.new()
	style.bg_color = Color("21162f")
	style.border_color = Color("9970b4")
	style.set_border_width_all(1)
	box.add_theme_stylebox_override("panel",style)
	add_child(box)
	return box

func _ready() -> void:
	layer = 5
	# Fixed HUD draws above world props; all references used by gameplay stay valid.
	for child in room.get_children():
		if child is Label:
			if child.has_meta("hud"):
				child.reparent(self)
				child.mouse_filter = Control.MOUSE_FILTER_IGNORE
			else:
				child.hide() # Old floating room-sign paragraphs.
	room.objective_label.hide()
	objective_panel = panel(Vector2(32,58),Vector2(596,34))
	room.objective_label = words(objective_panel,Vector2(8,3),Vector2(580,28),19)
	context_panel = panel(Vector2(650,88),Vector2(590,84))
	title = words(context_panel,Vector2(10,4),Vector2(570,26),19)
	detail = words(context_panel,Vector2(10,30),Vector2(570,50),17)
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status = words(self,Vector2(40,724),Vector2(1200,27),17)
	guide = words(self,Vector2.ZERO,Vector2(105,25),16)
	guide.text = "Angel"
	enemy_marker = words(self,Vector2.ZERO,Vector2(30,30),23)
	enemy_marker.hide() # Compact geometric markers replace moving text.
	selection = Line2D.new()
	selection.width = 2
	selection.default_color = Color("e6c2ff")
	selection.closed = true
	for i in range(40):
		selection.add_point(Vector2(cos(TAU*i/40.0)*30,sin(TAU*i/40.0)*10))
	add_child(selection)
	combat_marks = Node2D.new()
	combat_marks.draw.connect(draw_enemy_markers)
	add_child(combat_marks)
	if is_instance_valid(room.bar):
		var sign = words(room.bar,Vector2(-90,-95),Vector2(180,32),20)
		sign.text = "SAFE BAR"
		sign.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	refresh()

func hide_label(object, property: String) -> void:
	if is_instance_valid(object):
		var label = object.get(property)
		if is_instance_valid(label):
			label.hide()

func _process(_delta: float) -> void:
	refresh()

func live(object) -> bool:
	return is_instance_valid(object) and not object.is_queued_for_deletion()

func get_enemies() -> Array:
	var found: Array = []
	var candidates = [room.bouncer,room.shadow_host,room.house_mom_enemy]
	candidates.append_array(room.rescue_enemies)
	if room.area_id=="office":
		candidates.append_array(room.final_enemies)
		candidates.append(room.manager)
	for enemy in candidates:
		if live(enemy) and enemy.health>0 and not found.has(enemy):
			found.append(enemy)
	return found

func office_scene_active() -> bool:
	return room.area_id=="office" and room.nia_victory_active()

func refresh() -> void:
	room.player.z_index = 20 # Keep the full-body silhouette above furniture/enemy sprites.
	for person in room.customers:
		hide_label(person,"offer_label")
	for person in room.dancers:
		hide_label(person,"label")
		person.z_index = 5
	for person in [room.antagonist,room.house_mom]+room.guard_previews:
		hide_label(person,"label")
		if live(person): person.z_index = 5
	for pole in room.poles: hide_label(pole,"prompt")
	for door in [room.vip_door]+room.extra_doors: hide_label(door,"label")
	for pickup in [room.money_pickup,room.house_mom_reward]: hide_label(pickup,"label")
	hide_label(room.bar,"prompt")
	for child in room.get_children():
		if child.get_script()==room.KeyPickupScript:
			for label in child.get_children():
				if label is Label: label.hide()
	enemies = get_enemies()
	for enemy in enemies:
		enemy.z_index = 10
		hide_label(enemy,"label")
		# Existing office marker is replaced by the same geometry as other rooms.
		for child in enemy.get_children():
			if child is Label: child.hide()
	room.celebration_layer.hide()
	if room.area_id=="office" and is_instance_valid(room.final_ui):
		room.encounter_status.hide()
		room.action_prompt.hide()
	var blocked = RunState.defeated or room.room_transition_active or room.opening_thought.is_open or room.dialogue_box.is_open or (is_instance_valid(room.bar) and room.bar.menu_open) or room.restart_confirmation.visible or (is_instance_valid(room.test_menu) and room.test_menu.visible) or (is_instance_valid(room.distress_bubble) and room.distress_bubble.is_open)
	if room.area_id=="office" and room.escaped: blocked = true
	var thought_open = room.opening_thought.is_open or (is_instance_valid(room.distress_bubble) and room.distress_bubble.is_open)
	room.health_label.visible = not thought_open
	room.key_label.visible = not thought_open
	room.objective_label.text = room.current_objective()
	objective_panel.visible = not blocked and not room.objective_label.text.is_empty()
	target = room.main_interaction_target() if not blocked and not office_scene_active() else null
	context_panel.visible = live(target)
	selection.visible = context_panel.visible
	if context_panel.visible:
		selection.position = target.get_global_transform_with_canvas().origin
		describe_target()
	elif not blocked and not office_scene_active():
		show_nearby_hint()
	guide.visible = room.area_id=="main" and not blocked and not RunState.story_flags.has("dancer_spoken") and live(room.friendly_dancer)
	if guide.visible:
		guide.position = room.friendly_dancer.get_global_transform_with_canvas().origin+Vector2(-112,-115)
	status.text = "" if blocked or office_scene_active() else combat_status()
	status.visible = not status.text.is_empty()
	combat_marks.visible = not blocked and not office_scene_active()
	combat_marks.queue_redraw()

func describe_target() -> void:
	if target in room.poles:
		title.text = "Pole"
		detail.text = target.prompt.text
	elif target==room.vip_door or (target is StaticBody2D and target in room.extra_doors):
		target.refresh_label()
		var lines = target.label.text.split("\n",true,1)
		title.text = lines[0]
		detail.text = lines[1] if lines.size()>1 else "E: enter"
	elif target==room.bar:
		title.text = "Safe bar"
		detail.text = "E: view drinks, prices and effects"
	elif target==room.money_pickup or target==room.house_mom_reward:
		title.text = "Staff-pay bag" if target.visual_style=="staff_bag" else "Recovered earnings · $%d" % target.amount
		detail.text = "E: take bag · your share $%d + staff envelopes" % target.amount if not target.auto_collect else "E: collect · or walk into the money ring"
	elif room.area_id=="office" and target==room.pay_closet:
		title.text = "Staff-pay closet"
		var paid = RunState.rewarded_ids.has(str(room.settings.office.withheld_earnings.id))
		detail.text = "All envelopes recovered" if paid else ("E: open closet" if room.closet_ready() else "Locked — defeat the manager first")
	elif room.area_id=="office" and target==room.manager:
		title.text = "The Manager"
		detail.text = "E: confront him · Leave / Esc stays safe"
	elif room.area_id=="office" and target==room.exit_marker:
		title.text = "Exit"
		detail.text = "E: escape" if room.escape_ready() else "Recover the staff bag and celebrate first"
	elif target.role in ["house_mom","evil_customer"]:
		title.text = str(target.record.get("display_name","VIP customer ?"))
		detail.text = "E: talk · read and choose"
	else:
		title.text = "FRIENDLY · " + target.display_name
		detail.text = "E: talk"

func show_nearby_hint() -> void:
	for child in room.get_children():
		if child.get_script()==room.KeyPickupScript and child.position.distance_to(room.player.position)<110:
			context_panel.show()
			title.text = child.display_name
			detail.text = "Walk into its ring to collect"
			return
	if live(room.money_pickup) and room.money_pickup.is_guarded() and room.money_pickup.is_player_near():
		context_panel.show()
		title.text = "Guarded earnings"
		detail.text = room.money_pickup.guard_hint

func enemy_info(enemy) -> Dictionary:
	var host = enemy==room.shadow_host
	var name = "Shadow host" if host else enemy.display_name
	var maximum = int(enemy.record.health) if host else enemy.max_health
	var phase = str(enemy.phase)
	if room.area_id=="office" and enemy==room.manager and not enemy.charge_phase.is_empty(): phase = "rush_warning" if enemy.charge_phase=="warning" else "rush"
	var messages = {"chase":"Pursuing", "watching":"Watching", "windup":"SLAM WARNING — leave the circle", "strike":"SLAM — circle is live", "warning":"BEAM CHARGING — leave the dashed lane", "beam":"BEAM LIVE — leave the lane", "recovery":"Recovering — shoot now", "rush_warning":"RUSH WARNING — move off the line", "rush":"RUSH — move aside"}
	var priority = 3 if phase in ["strike","beam","rush"] else (2 if phase in ["windup","warning","rush_warning"] else 1)
	if not host and not RunState.story_flags.has(enemy.activation_story_flag):
		return {"name":name,"maximum":maximum,"message":"Watching — not attacking","priority":0}
	return {"name":name,"maximum":maximum,"message":messages.get(phase,"Watching"),"priority":priority}

func combat_status() -> String:
	for person in [room.antagonist,room.house_mom]:
		if live(person) and person.transforming:
			return "HOSTILE REVEAL — back away! Attacks begin in %.1fs" % maxf(0,person.remaining)
	if room.area_id=="office" and room.manager_arrival_active:
		return str(room.settings.office.manager_arrival.line)
	var best = null
	var score = -INF
	for enemy in enemies:
		if not enemy.visible: continue
		var info = enemy_info(enemy)
		var candidate_score = float(info.priority)*10000-enemy.position.distance_to(room.player.position)
		if candidate_score>score:
			score = candidate_score
			best = enemy
	if live(best):
		var info = enemy_info(best)
		return "HOSTILE · %s %d/%d · %s" % [info.name,best.health,info.maximum,info.message]
	if room.celebration_remaining>0: return room.celebration_words.text.replace("\n"," ")
	if room.area_id=="office" and RunState.rewarded_ids.has(str(room.settings.office.withheld_earnings.id)):
		return str(room.settings.office.pay_closet.collected_line) % int(room.settings.office.withheld_earnings.amount)
	return ""

func draw_enemy_markers() -> void:
	var occupied: Array[Rect2] = []
	var half_width = room.player.visual_height/3.0 if room.player.use_standing_art else 23.0
	var player_rect = Rect2(room.player.position+Vector2(-half_width,-room.player.visual_height),Vector2(half_width*2,room.player.visual_height))
	for enemy in enemies:
		if not live(enemy) or not enemy.visible: continue
		var boss = room.area_id=="office" and enemy==room.manager
		var marker_height = 202.0 if boss else 160.0
		if enemy.cast_art.available():
			marker_height = maxf(marker_height,enemy.cast_art.height()+22.0)
		var anchor = enemy.get_global_transform_with_canvas().origin+Vector2(-23,-marker_height)
		var rect = Rect2(anchor,Vector2(46,7))
		if rect.intersects(player_rect): rect.position.x = room.player.position.x+half_width+7
		for previous in occupied:
			if previous.grow(2).intersects(rect): rect.position.y = previous.position.y-12
		occupied.append(rect)
		combat_marks.draw_rect(rect.grow(2),Color("100c19"))
		var ratio = clampf(float(enemy.health)/float(enemy_info(enemy).maximum),0,1)
		combat_marks.draw_rect(Rect2(rect.position,Vector2(rect.size.x*ratio,rect.size.y)),Color("f4bb80") if enemy.flash_remaining>0 else Color("d779aa"))
		var point = rect.position+Vector2(23,-9)
		combat_marks.draw_colored_polygon(PackedVector2Array([point+Vector2(0,-7),point+Vector2(6,4),point+Vector2(-6,4)]),Color("ffd399"))
