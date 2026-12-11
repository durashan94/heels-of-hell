extends CharacterBody2D
## Chase, warn, strike once, then recover. All timings come from settings.
signal defeated_at(floor_position: Vector2)
var obstacles: Array[Node2D] = []
var safe_areas: Array[Node2D] = []
var route_timer: float = 0.0
var route_waypoint: Vector2 = Vector2.ZERO
var player: Node2D
var pack_members: Array[CharacterBody2D] = []
var coat_color: Color = Color("281829")
var display_name: String = "Bouncer"
var guide_name: String = "Angel"
var enemy_id: String = "main_floor_bouncer"
var activation_story_flag: String = "bouncer_awake"
var max_health: int = 60
var health: int = 60
var hit_flash_seconds: float = 0.12
var flash_remaining: float = 0.0
var hit_flash_color: Color = Color(3.0,2.5,3.0,1.0)
var label: Label
var speed: float = 90.0
var radius: float = 18.0
var stop_distance: float = 48.0
var practice_area: Rect2
var attack_range: float = 72.0
var windup_seconds: float = 0.9
var recovery_seconds: float = 1.2
var attack_damage: int = 15
var protection_seconds: float = 0.75
var phase: String = "chase"
var phase_remaining: float = 0.0
var strike_seconds: float = 0.4
var strike_damage_applied: bool = false
var strike_resolved: bool = false
var impact_remaining: float = 0.0
var cast_art = preload("res://scripts/cast_art.gd").new()

func _ready() -> void:
	cast_art.setup("enemies",enemy_id)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	health = max_health
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	collision_layer = 2 # Separate enemy boundary from walls/player.
	collision_mask = 13 # Walls, furniture and enemy-only safe boundaries.
	var collision = CollisionShape2D.new()
	var circle = CircleShape2D.new()
	circle.radius = radius
	collision.shape = circle
	add_child(collision)
	label = Label.new()
	label.position = Vector2(-100,-166)
	label.size = Vector2(200,40)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	update_health_label()
	add_child(label)

func _physics_process(delta: float) -> void:
	route_timer = maxf(0.0,route_timer-delta)
	impact_remaining = maxf(0.0, impact_remaining - delta)
	flash_remaining = maxf(0.0, flash_remaining - delta)
	self_modulate = hit_flash_color if flash_remaining > 0.0 else Color.WHITE
	velocity = Vector2.ZERO
	if not is_instance_valid(player):
		return
	if not RunState.story_flags.has(activation_story_flag) or player.input_locked:
		phase = "chase"
		phase_remaining = 0.0
		impact_remaining = 0.0
		route_timer = 0.0
		update_health_label()
		queue_redraw()
		return
	var player_in_zone = practice_area.has_point(player.global_position) and not player_is_safe()
	if RunState.health <= 0:
		phase = "chase"
		queue_redraw()
		update_health_label()
		return
	# A phase is a named step in the attack sequence.
	if phase == "windup":
		phase_remaining -= delta
		if phase_remaining <= 0.0:
			phase = "strike"
			phase_remaining = strike_seconds
			strike_resolved = false
			strike_damage_applied = false
	elif phase == "strike":
		phase_remaining -= delta
		# Land damage when the visible arms reach the floor, not at warning end.
		if not strike_resolved and phase_remaining <= strike_seconds * 0.5:
			strike_resolved = true
			impact_remaining = 0.25
		if strike_resolved and not strike_damage_applied:
			if player_in_zone and global_position.distance_to(player.global_position) <= attack_range and not obstacle_blocks(global_position, player.global_position, 0.0):
				strike_damage_applied = RunState.take_enemy_damage(attack_damage, protection_seconds) > 0
		if phase_remaining <= 0.0:
			phase = "recovery"
			phase_remaining = recovery_seconds
	elif phase == "recovery":
		phase_remaining -= delta
		if phase_remaining <= 0.0:
			phase = "chase"
	elif player_in_zone:
		var offset = player.global_position - global_position
		if offset.length() <= attack_range and not obstacle_blocks(global_position, player.global_position, 0.0):
			phase = "windup"
			phase_remaining = windup_seconds
		elif offset.length() > stop_distance:
			velocity = (route_direction(player.global_position) + pack_spacing()).normalized() * speed
			move_and_slide()
		global_position.x = clampf(global_position.x, practice_area.position.x + radius, practice_area.end.x - radius)
		global_position.y = clampf(global_position.y, practice_area.position.y + radius, practice_area.end.y - radius)
	update_health_label()
	queue_redraw()

func _draw() -> void:
	if phase == "windup":
		draw_circle(Vector2.ZERO, attack_range, Color(1.0,0.55,0.15,0.2))
		draw_arc(Vector2.ZERO, attack_range, 0, TAU, 64, Color("ffd080"), 4.0)
		# Progress arc fills as the strike approaches; text also gives the warning.
		var progress = 1.0 - phase_remaining / maxf(windup_seconds, 0.01)
		draw_arc(Vector2.ZERO, attack_range - 6, -PI/2, -PI/2 + TAU*progress, 48, Color("ff775e"), 4.0)
	if phase == "strike" or impact_remaining > 0.0:
		draw_circle(Vector2.ZERO, attack_range, Color(1.0,0.35,0.15,0.25))
		draw_arc(Vector2.ZERO, attack_range, 0, TAU, 64, Color("fff0be"), 6.0)
	if impact_remaining > 0.0:
		var ring_size = attack_range * (1.0 - impact_remaining / 0.25)
		draw_arc(Vector2.ZERO, maxf(2.0,ring_size), 0, TAU, 48, Color("fff4d8"), 5.0)
	draw_circle(Vector2.ZERO, radius, Color("482430"))
	if cast_art.available():
		# Keep the existing attack anticipation/impact readable with a static pose.
		# These drawing offsets never move the actual feet or collision circle.
		var pose_offset = Vector2.ZERO
		var pose_scale = Vector2.ONE
		if phase == "windup":
			pose_offset.y = -4.0
		elif phase == "strike":
			var progress = 1.0-phase_remaining/maxf(strike_seconds,0.01)
			pose_scale.y = 1.0-sin(progress*PI)*0.06
		draw_set_transform(pose_offset,0,pose_scale)
		cast_art.draw_body(self)
		draw_set_transform(Vector2.ZERO)
		return
	draw_rect(Rect2(-23,-82,46,60), coat_color)
	draw_circle(Vector2(0,-96), 15, Color("615066"))
	# Ragged suit, broad spiked shoulders and a toothy supernatural face.
	for side in [-1,1]:
		var x = float(side)
		draw_colored_polygon(PackedVector2Array([Vector2(x*17,-84),Vector2(x*37,-94),Vector2(x*32,-71)]),Color("34233d"))
		draw_colored_polygon(PackedVector2Array([Vector2(x*23,-82),Vector2(x*31,-102),Vector2(x*33,-82)]),Color("c0a0bb"))
	draw_colored_polygon(PackedVector2Array([Vector2(-8,-82),Vector2(0,-60),Vector2(8,-82)]),Color("a489a2"))
	draw_line(Vector2(0,-74),Vector2(0,-48),Color("9c284f"),5)
	draw_rect(Rect2(-10,-92,20,8),Color("160c22"))
	for x in [-7,-2,3,8]:
		draw_colored_polygon(PackedVector2Array([Vector2(x-2,-92),Vector2(x+2,-92),Vector2(x,-86)]),Color("e7d9c7"))
	for side in [-1,1]:
		var x = float(side) * 13.0
		draw_line(Vector2(x,-24), Vector2(x,0), Color("462a42"), 12)
		var hand = Vector2(x*2, -37)
		if phase == "windup":
			hand = Vector2(x*2.5, -118) # Lift both fists before the strike.
		elif phase == "strike":
			var progress = 1.0 - phase_remaining / maxf(strike_seconds, 0.01)
			hand = Vector2(x*2.5, lerpf(-118.0, -5.0, minf(progress*2.0,1.0)))
		elif phase == "recovery":
			hand = Vector2(x*2.5, -12)
		draw_line(Vector2(x*2,-76), hand, Color("615066"), 10)
		draw_circle(hand, 8, Color("908297"))
		for claw in [-4,0,4]:
			draw_line(hand+Vector2(claw,4),hand+Vector2(claw,13),Color("ded0d7"),2)
	draw_colored_polygon(PackedVector2Array([Vector2(-14,-113),Vector2(-24,-139),Vector2(-2,-111)]), Color("a99bab"))
	draw_colored_polygon(PackedVector2Array([Vector2(14,-113),Vector2(24,-139),Vector2(2,-111)]), Color("a99bab"))
	draw_line(Vector2(-9,-98),Vector2(-3,-98),Color("ff506c"),3)
	draw_line(Vector2(3,-98),Vector2(9,-98),Color("ff506c"),3)

func take_damage(amount: int) -> void:
	if amount <= 0 or health <= 0 or not RunState.story_flags.has(activation_story_flag):
		return
	health = maxi(0, health - amount)
	flash_remaining = hit_flash_seconds
	# Bright flash is visible even before the next movement update.
	self_modulate = hit_flash_color
	update_health_label()
	if health == 0:
		RunState.mark_enemy_defeated(enemy_id)
		defeated_at.emit(global_position)
		hide()
		set_physics_process(false)
		queue_free() # Remove the defeated runtime object, not a file.

func update_health_label() -> void:
	if not RunState.story_flags.has(activation_story_flag):
		label.text = "Bouncer • watching\nTalk to %s first" % guide_name
		return
	var warning = ""
	if phase == "windup":
		warning = "\nMOVE OUT OF THE CIRCLE!"
	elif phase == "strike":
		warning = "\nSLAM!"
	elif phase == "recovery":
		warning = "\nRecovering — shoot now"
	label.text = "HOSTILE ! %s %d/%d%s" % [display_name, health, max_health, warning]

func obstacle_blocks(start: Vector2, finish: Vector2, extra_radius: float) -> bool:
	for obstacle in obstacles:
		if is_instance_valid(obstacle) and Geometry2D.segment_intersects_circle(start,finish,obstacle.global_position,obstacle.base_radius + extra_radius) >= 0.0:
			return true
	return false

func route_direction(target: Vector2) -> Vector2:
	# A small waypoint graph finds a clear route around this room's pole bases.
	# Waypoints are temporary positions the enemy can walk toward.
	var clearance = radius + 6.0
	for obstacle in obstacles:
		var offset = target - obstacle.global_position
		var safe_radius = obstacle.base_radius + clearance + 1.0
		if offset.length() < safe_radius:
			target = obstacle.global_position + offset.normalized() * safe_radius
	if not obstacle_blocks(global_position,target,clearance):
		return (target-global_position).normalized()
	if route_timer > 0.0 and global_position.distance_to(route_waypoint) > 12.0:
		return (route_waypoint-global_position).normalized()
	var points: Array[Vector2] = [global_position,target]
	for obstacle in obstacles:
		var ring_radius = (obstacle.base_radius + clearance) / cos(PI/8.0) + 5.0
		for i in range(8):
			var point = obstacle.global_position + Vector2.from_angle(float(i)*TAU/8.0)*ring_radius
			if practice_area.grow(-radius).has_point(point):
				points.append(point)
	var graph = AStar2D.new()
	for i in range(points.size()):
		graph.add_point(i,points[i])
	for i in range(points.size()):
		for j in range(i+1,points.size()):
			if not obstacle_blocks(points[i],points[j],clearance):
				graph.connect_points(i,j)
	var route = graph.get_point_path(0,1)
	if route.size() < 2:
		return Vector2.ZERO
	route_waypoint = route[1]
	route_timer = 0.25
	return (route_waypoint-global_position).normalized()

func player_is_safe() -> bool:
	if player.input_locked:
		return true
	for area in safe_areas:
		if area.contains_floor_point(player.global_position):
			return true
	return false

func pack_spacing() -> Vector2:
	# Nearby captors steer apart instead of occupying the same visible spot.
	var avoid = Vector2.ZERO
	for member in pack_members:
		if not is_instance_valid(member) or member == self or member.health <= 0:
			continue
		var offset = global_position-member.global_position
		var distance = offset.length()
		if distance > 0.01 and distance < 70:
			avoid += offset.normalized()*(1-distance/70.0)*2.5
	return avoid
