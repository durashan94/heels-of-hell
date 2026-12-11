extends CharacterBody2D
## CharacterBody2D is a movable object with built-in collision handling.

var speed: float = 240.0 # Pixels per second: how far we move each second.
var radius: float = 16.0
var visual_height: float = 128.0
var combat_body_height: float = 112.0 # Preserve the existing beam contact area.
var use_standing_art: bool = true
var standing_art_path: String = "res://assets/characters/protagonist/standing-design-v3.png"
var standing_texture: Texture2D
var ready_front: Texture2D
var ready_back: Texture2D
var aiming_art: Dictionary = {}
var facing_left: bool = false
var facing_back: bool = false
var weapon_hand_x: float = 25.0
var weapon_height: float = 87.0
var skin_color: Color = Color("603b2b")
var hair_base_color: Color = Color("17121f")
var hair_accent_color: Color = Color("bb58ef")
var outfit_color: Color = Color("943cdb")
var aim_direction: Vector2 = Vector2.RIGHT
var aim_distance: float = 38.0
var aim_marker_radius: float = 4.0
var aim_line_width: float = 2.0
signal shot_requested(origin: Vector2, direction: Vector2)
var shot_pending: bool = false
var keyboard_shots_per_second: float = 4.0
var keyboard_shot_timer: float = 0.0
var mouse_aim_active: bool = true
var input_locked: bool = false
var on_pole: bool = false
var pose_time: float = 0.0

func _ready() -> void:
	if use_standing_art:
		standing_texture = load(standing_art_path) as Texture2D
		if aiming_art.is_empty():
			var config = JSON.parse_string(FileAccess.get_file_as_string("res://data/game_settings.json"))
			aiming_art = config.presentation.aiming_art
		ready_front = load(str(aiming_art.front_path)) as Texture2D
		ready_back = load(str(aiming_art.back_path)) as Texture2D
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	collision_mask = 5 # Walls (1) and raised pole bases (4).
	var collision = CollisionShape2D.new()
	var circle = CircleShape2D.new()
	circle.radius = radius
	collision.shape = circle
	add_child(collision)
	queue_redraw()

func _physics_process(delta: float) -> void:
	if RunState.defeated or input_locked:
		velocity = Vector2.ZERO
		shot_pending = false
		return
	# A vector is a pair of numbers describing horizontal and vertical direction.
	# get_vector also prevents diagonal movement from being faster.
	var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * speed * RunState.stamina_speed_multiplier()
	# velocity is distance per second; Godot handles elapsed time here.
	move_and_slide()
	var keyboard_aim = Input.get_vector("aim_left", "aim_right", "aim_up", "aim_down")
	keyboard_shot_timer = maxf(0.0, keyboard_shot_timer - delta)
	if keyboard_aim.length_squared() > 0.0:
		mouse_aim_active = false
		aim_direction = keyboard_aim.normalized()
		face_aim(aim_direction)
		if keyboard_shot_timer <= 0.0:
			shot_requested.emit(global_position, aim_direction)
			keyboard_shot_timer = 1.0 / maxf(keyboard_shots_per_second, 0.1)
		shot_pending = false # Avoid a duplicate shot when both controls are pressed.
	elif shot_pending:
		shot_pending = false
		update_mouse_aim()
		shot_requested.emit(global_position, aim_direction)

func update_mouse_aim() -> void:
	# Choose body orientation from the cursor around the torso, then aim from hand.
	face_aim(get_global_mouse_position()-(global_position+Vector2(0,-weapon_height)))
	var offset = get_global_mouse_position() - (global_position + weapon_hand_position())
	if offset.length_squared() > 0.0:
		aim_direction = offset.normalized()

func _unhandled_input(event: InputEvent) -> void:
	if RunState.defeated or input_locked:
		return
	# Space and click remain single-shot mouse-aimed alternatives.
	if event.is_action_pressed("shoot") and not event.is_echo():
		shot_pending = true
		mouse_aim_active = true
	elif event is InputEventMouseMotion:
		mouse_aim_active = true

func _process(_delta: float) -> void:
	if on_pole and not RunState.defeated:
		pose_time += _delta
		rotation = -0.12 + sin(pose_time*2.0)*0.06
		queue_redraw()
		return
	if RunState.defeated or input_locked:
		return
	var keyboard_aim = Input.get_vector("aim_left", "aim_right", "aim_up", "aim_down")
	if keyboard_aim.length_squared() > 0.0:
		aim_direction = keyboard_aim.normalized()
		face_aim(aim_direction)
		mouse_aim_active = false
	elif mouse_aim_active:
		update_mouse_aim()
	# Retain the last keyboard aim until the mouse is moved or used to shoot.
	queue_redraw()

func face_aim(direction: Vector2) -> void:
	if direction.is_zero_approx() or not use_standing_art:
		return
	var unit = direction.normalized()
	if absf(unit.x)>float(aiming_art.get("horizontal_threshold",0.2)):
		facing_left = unit.x<0
	facing_back = unit.y<float(aiming_art.get("back_threshold",-0.35))

func active_body_texture() -> Texture2D:
	return standing_texture if on_pole else (ready_back if facing_back else ready_front)

func weapon_hand_position() -> Vector2:
	if not use_standing_art:
		return Vector2(0,-weapon_height)
	var hand = aiming_art.get("back_hand" if facing_back else "front_hand",[weapon_hand_x,-weapon_height])
	return Vector2(float(hand[0])*(-1 if facing_left else 1),float(hand[1]))*(visual_height/128.0)

func weapon_origin(direction: Vector2) -> Vector2:
	# Local gun grip(4,5) stays on the painted hand while the gun rotates.
	return weapon_hand_position()-Vector2(4,5).rotated(direction.angle()) if use_standing_art else Vector2(0,-weapon_height)

func projectile_height() -> float:
	return -weapon_hand_position().y

func muzzle_floor_offset(direction: Vector2) -> Vector2:
	# Bullets move on the floor plane and draw above it by projectile_height.
	return weapon_origin(direction)+direction*29.0+Vector2(0,projectile_height())

func _draw() -> void:
	if use_standing_art and standing_texture!=null:
		draw_ellipse_shadow()
		draw_set_transform(Vector2.ZERO)
		var texture = active_body_texture()
		var width = visual_height*texture.get_width()/float(texture.get_height())
		# Mirror body only; keep the separate gun aiming in world directions.
		draw_set_transform(Vector2.ZERO,0,Vector2(-1 if facing_left and not on_pole else 1,1))
		draw_texture_rect(texture,Rect2(-width/2,-visual_height,width,visual_height),false)
	else:
		draw_placeholder_body()
	if not on_pole:
		draw_gun()

func draw_placeholder_body() -> void:
	# All body positions are relative to the feet. Shapes are temporary art.
	var scale_factor = visual_height / 112.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * scale_factor)
	draw_ellipse_shadow()
	# Hair behind the shoulders; face and star top stay readable.
	draw_rect(Rect2(-17,-105,34,30), hair_base_color)
	# One continuous purple skunk stripe against otherwise black hair.
	draw_rect(Rect2(5,-111,5,36), hair_accent_color)
	# Long legs, arms, neck and head establish a tall full-body silhouette.
	draw_line(Vector2(-8, -42), Vector2(-10, -12), skin_color, 10.0)
	draw_line(Vector2(8, -42), Vector2(10, -12), skin_color, 10.0)
	draw_colored_polygon(PackedVector2Array([Vector2(-15,-85), Vector2(15,-85), Vector2(10,-63), Vector2(14,-47), Vector2(-14,-47), Vector2(-10,-63)]), skin_color)
	if on_pole:
		draw_line(Vector2(-17,-80),Vector2(-18,-100),skin_color,8)
		draw_line(Vector2(17,-80),Vector2(-18,-76),skin_color,8)
	else:
		draw_line(Vector2(-17,-80),Vector2(-24,-54),skin_color,8)
	draw_rect(Rect2(-5,-97,10,14), skin_color)
	draw_circle(Vector2(0,-101), 11.0, skin_color)
	draw_arc(Vector2(0,-102), 12, PI, TAU, 16, hair_base_color, 8)
	draw_line(Vector2(5,-113), Vector2(8,-102), hair_accent_color, 5)
	# Pale eye accents keep black upper lashes visible against dark skin.
	for side in [-1,1]:
		var eye = Vector2(float(side)*5,-101)
		draw_line(eye-Vector2(2,0),eye+Vector2(2,0),Color("e8c4e8"),2)
		draw_line(eye-Vector2(3,2),eye+Vector2(3,-2),Color("100b18"),2)
		draw_line(eye+Vector2(float(side)*2,-1),eye+Vector2(float(side)*5,-4),Color("100b18"),2)
	# An opaque purple backing keeps the star top fully covering the chest.
	draw_rect(Rect2(-15,-85,30,15), outfit_color)
	draw_star(Vector2(-8,-77), 9.0, outfit_color.lightened(0.35))
	draw_star(Vector2(8,-77), 9.0, outfit_color.lightened(0.35))
	# Purple waistband and triangular bottom are an outfit placeholder.
	draw_rect(Rect2(-14,-49,28,5), outfit_color)
	draw_colored_polygon(PackedVector2Array([Vector2(-13,-45),Vector2(13,-45),Vector2(0,-35)]), outfit_color)
	# Outward-facing platform sandals: front platform and slender rear heel
	# have an open arch between them, so these read as heels rather than boots.
	for side in [-1, 1]:
		var x = float(side) * 10.0
		draw_set_transform(Vector2(x,0)*scale_factor,0,Vector2(float(side),1)*scale_factor)
		# Elevated foot slopes down toward the toe.
		draw_line(Vector2(-3,-14),Vector2(9,-7),skin_color,5)
		# Tall narrow heel, separated from the front platform by empty space.
		draw_line(Vector2(-5,-12),Vector2(-5,-1),outfit_color.lightened(0.25),3)
		draw_line(Vector2(-7,-1),Vector2(-3,-1),Color("f1ceff"),2)
		# Thick front platform with a bright clear-style edge.
		draw_colored_polygon(PackedVector2Array([Vector2(5,-7),Vector2(15,-7),Vector2(17,-4),Vector2(16,-1),Vector2(5,-1)]),outfit_color)
		draw_line(Vector2(6,-2),Vector2(16,-2),Color("e9c2ff"),2)
		# Toe band, ankle strap and tiny contrasting buckle.
		draw_line(Vector2(7,-10),Vector2(12,-8),outfit_color,4)
		draw_line(Vector2(-5,-18),Vector2(3,-18),outfit_color,3)
		draw_line(Vector2(-5,-17),Vector2(-5,-11),outfit_color,2)
		draw_rect(Rect2(1,-20,3,4),Color("f4d486"))

func draw_gun() -> void:
	draw_set_transform(Vector2.ZERO)
	var scale_factor = visual_height / 112.0
	# Gun and marker use the same visible height as the bullets.
	var gun_origin = weapon_origin(aim_direction)
	var grip = gun_origin + aim_direction * 4 + aim_direction.orthogonal() * 5
	if not use_standing_art:
		# A visible arm connects her shoulder to the gun grip as aiming changes.
		var shoulder = Vector2(17,-80) * scale_factor
		var elbow = (shoulder + grip)*0.5 + Vector2(12,8)
		draw_line(shoulder,elbow,skin_color,7*scale_factor)
		draw_line(elbow,grip,skin_color,7*scale_factor)
	draw_set_transform(gun_origin,aim_direction.angle())
	# Fictional thorned purple pistol, with a dark frame and bright gem.
	draw_colored_polygon(PackedVector2Array([Vector2(-3,-7),Vector2(22,-7),Vector2(29,-3),Vector2(26,5),Vector2(5,5),Vector2(0,13),Vector2(-6,11)]),Color("21102e"))
	draw_rect(Rect2(-1,-5,24,7),Color("943cdb"))
	draw_line(Vector2(1,-5),Vector2(20,-5),Color("e2a1ff"),2)
	for x in [5,14]:
		draw_colored_polygon(PackedVector2Array([Vector2(x,-6),Vector2(x+2,-13),Vector2(x+6,-6)]),Color("4a1a62"))
	draw_circle(Vector2(5,-1),3,Color("ffd57f") if RunState.gun_upgraded else Color("f29ade"))
	if RunState.gun_upgraded:
		draw_star(Vector2(14,-1),3,Color("ffd57f"))
	draw_rect(Rect2(23,-3,6,5),Color("160b20"))
	draw_set_transform(Vector2.ZERO)
	if not use_standing_art:
		draw_circle(grip,4*scale_factor,skin_color)
	var marker_position = gun_origin + aim_direction * aim_distance
	draw_line(gun_origin + aim_direction * 31.0, marker_position, Color("f8d66d"), aim_line_width)
	draw_circle(marker_position, aim_marker_radius, Color("f8d66d"))

func draw_star(center: Vector2, size: float, color: Color) -> void:
	var points = PackedVector2Array()
	for i in range(10):
		var angle = -PI / 2.0 + float(i) * PI / 5.0
		var length = size if i % 2 == 0 else size * 0.45
		points.append(center + Vector2(cos(angle), sin(angle)) * length)
	draw_colored_polygon(points, color)

func draw_ellipse_shadow() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.3) * (visual_height / 112.0))
	draw_circle(Vector2.ZERO, 20.0, Color(0,0,0,0.4))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * (visual_height / 112.0))
