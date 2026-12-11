extends CharacterBody2D
## Ranged enemy: choose a direction, warn, fire once, then recover.
signal shot_requested(origin: Vector2, direction: Vector2)
signal defeated_at(floor_position: Vector2)
var player: Node2D
var record: Dictionary
var enemy_id: String
var health: int
var phase: String = "watching"
var phase_remaining: float = 0.0
var aim_direction: Vector2 = Vector2.LEFT
var label: Label
var flash_remaining: float = 0.0
var hit_flash_color: Color = Color(3.0,2.5,3.0,1.0)
var beam_damage_applied: bool = false
var slide_timer: float = 0
var slide_direction: Vector2 = Vector2.ZERO
var entry_remaining: float
var cast_art = preload("res://scripts/cast_art.gd").new()

func _ready() -> void:
	enemy_id = str(record.id)
	cast_art.setup("enemies",enemy_id)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	health = int(record.health)
	entry_remaining = float(record.entry_seconds)
	collision_layer = 2
	collision_mask = 5
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var collision = CollisionShape2D.new()
	var shape = CircleShape2D.new()
	shape.radius = float(record.radius)
	collision.shape = shape
	add_child(collision)
	label = Label.new()
	label.position = Vector2(-160,-170)
	label.size = Vector2(320,64)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size",18)
	add_child(label)
	refresh_label()

func _physics_process(delta: float) -> void:
	if RunState.defeated or health <= 0 or not is_instance_valid(player):
		return
	flash_remaining = maxf(0,flash_remaining-delta)
	self_modulate = hit_flash_color if flash_remaining > 0 else Color.WHITE
	if player.input_locked:
		phase = "watching" # Closing reading starts a fresh full warning.
		phase_remaining = 0
	elif entry_remaining > 0:
		entry_remaining = maxf(0,entry_remaining-delta)
	elif phase == "watching":
		if global_position.distance_to(player.global_position) <= float(record.activation_distance):
			begin_warning()
	elif phase == "warning":
		phase_remaining -= delta
		if phase_remaining <= 0:
			shot_requested.emit(global_position,aim_direction)
			phase = "beam"
			beam_damage_applied = false
			phase_remaining = float(record.beam_seconds)
	elif phase == "beam":
		apply_beam_damage()
		phase_remaining -= delta
		if phase_remaining <= 0:
			phase = "recovery"
			phase_remaining = float(record.recovery_seconds)
	elif phase == "recovery":
		reposition(delta)
		phase_remaining -= delta
		if phase_remaining <= 0:
			phase = "watching"
	refresh_label()
	queue_redraw()

func begin_warning() -> void:
	# Lock aim now, rather than secretly tracking the player during the warning.
	aim_direction = (player.global_position-global_position).normalized()
	if aim_direction == Vector2.ZERO:
		aim_direction = Vector2.LEFT
	phase = "warning"
	phase_remaining = float(record.warning_seconds)

func take_damage(amount: int) -> void:
	if amount <= 0 or health <= 0 or RunState.defeated:
		return
	health = maxi(0,health-amount)
	flash_remaining = 0.12
	self_modulate = hit_flash_color
	if health == 0:
		RunState.mark_enemy_defeated(enemy_id)
		defeated_at.emit(global_position)
		queue_free()
	refresh_label()

func refresh_label() -> void:
	var hint = "Watching the earnings"
	if phase == "warning":
		hint = "BEAM CHARGING — MOVE OUT OF THE DASHES!"
	elif phase == "beam":
		hint = "BEAM LIVE — GET OUT OF THE LANE!"
	elif phase == "recovery":
		hint = "Recovering — shoot now"
	label.text = "HOSTILE ! Shadow host %d/%d\n%s" % [health,int(record.health),hint]

func _draw() -> void:
	var height = float(record.visual_height)
	var hand = Vector2(0,-height)
	if phase == "beam":
		var beam = beam_end()-global_position
		draw_line(Vector2.ZERO,beam,Color(0.95,0.2,0.45,0.4),float(record.beam_width))
		draw_line(hand,hand+beam,Color("ff447b"),14)
		draw_line(hand,hand+beam,Color("fff0db"),5)
	if phase == "warning":
		var end = aim_direction*float(record.warning_length)
		for index in range(12):
			var start = end*float(index)/12.0
			draw_line(start,start+end/24.0,Color("ed8cbb"),3)
		draw_arc(end,24,0,TAU,32,Color("ffd898"),3)
		draw_arc(hand,22,-PI/2,-PI/2+TAU*(1-phase_remaining/float(record.warning_seconds)),32,Color("fff0ae"),4)
	draw_circle(Vector2.ZERO,24,Color("211629"))
	if cast_art.draw_body(self):
		# The original beam origin/height still controls both warning and damage.
		draw_circle(hand,8,Color("f998e0") if phase == "warning" else Color("8855a4"))
		return
	draw_colored_polygon(PackedVector2Array([Vector2(-20,-100),Vector2(20,-100),Vector2(34,-14),Vector2(16,-23),Vector2(0,-4),Vector2(-16,-23),Vector2(-34,-14)]),Color("171322"))
	draw_line(Vector2(-18,-89),Vector2(-30,-54),Color("60416f"),9)
	draw_line(Vector2(18,-89),Vector2(30,-54),Color("60416f"),9)
	draw_circle(Vector2(0,-114),18,Color("30233b"))
	for side in [-1,1]:
		var x = float(side)
		draw_line(Vector2(x*3,-115),Vector2(x*11,-115),Color("f998e0"),4)
		draw_colored_polygon(PackedVector2Array([Vector2(x*10,-126),Vector2(x*25,-146),Vector2(x*19,-118)]),Color("a784be"))
	draw_rect(Rect2(-8,-105,16,4),Color("10101a"))
	draw_line(Vector2(0,-95),Vector2(0,-35),Color("9b51ba"),4)
	draw_circle(hand,8,Color("f998e0") if phase == "warning" else Color("8855a4"))

func reposition(delta: float) -> void:
	# Move between attacks, then plant feet for a readable locked-aim warning.
	var offset = player.global_position-global_position
	var direction = offset.normalized()
	if offset.length() < float(record.preferred_distance):
		direction = direction.orthogonal()
	slide_timer = maxf(0,slide_timer-delta)
	if slide_timer > 0:
		direction = slide_direction
	velocity = direction*float(record.move_speed)
	move_and_slide()
	if get_slide_collision_count() > 0:
		slide_direction = direction.orthogonal()
		slide_timer = 0.35
	var a = record.arena
	var arena = Rect2(float(a[0]),float(a[1]),float(a[2]),float(a[3])).grow(-float(record.radius))
	global_position.x = clampf(global_position.x,arena.position.x,arena.end.x)
	global_position.y = clampf(global_position.y,arena.position.y,arena.end.y)

func beam_end() -> Vector2:
	var finish = global_position+aim_direction*float(record.warning_length)
	# Solid walls stop the beam; exclude the player from the wall query.
	var query = PhysicsRayQueryParameters2D.create(global_position,finish,1,[player.get_rid()])
	var hit = get_world_2d().direct_space_state.intersect_ray(query)
	return hit.position if not hit.is_empty() else finish

func beam_touches_player() -> bool:
	var finish = beam_end()
	var closest = Geometry2D.get_closest_point_to_segment(player.global_position,global_position,finish)
	if closest.distance_to(player.global_position) <= float(record.beam_width)*0.5+player.radius:
		return true
	# Visible upright body can touch the elevated beam even when feet miss it.
	var half_width = float(record.visual_body_half_width)*(player.combat_body_height/112.0)
	var body = Rect2(player.global_position+Vector2(-half_width,-player.combat_body_height),Vector2(half_width*2,player.combat_body_height)).grow(7)
	var start = global_position+Vector2(0,-float(record.visual_height))
	var end = finish+Vector2(0,-float(record.visual_height))
	if body.has_point(start) or body.has_point(end):
		return true
	var corners = [body.position,Vector2(body.end.x,body.position.y),body.end,Vector2(body.position.x,body.end.y)]
	for index in range(4):
		if Geometry2D.segment_intersects_segment(start,end,corners[index],corners[(index+1)%4]) != null:
			return true
	return false

func apply_beam_damage() -> void:
	if beam_damage_applied or player.input_locked or RunState.defeated:
		return
	if beam_touches_player():
		# One hit per beam contact, even if a different attack just hit the player.
		beam_damage_applied = RunState.take_damage(int(record.beam_damage)) > 0
