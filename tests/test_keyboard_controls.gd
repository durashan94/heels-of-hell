extends SceneTree
var shots: Array[Vector2] = []

func _initialize() -> void:
	call_deferred("check_controls")

func check_controls() -> void:
	var room = load("res://scenes/room.tscn").instantiate()
	root.add_child(room)
	current_scene = room
	await physics_frame
	var player = room.player
	player.shot_requested.connect(func(_origin, direction): shots.append(direction))
	var start = player.position
	Input.action_press("aim_right")
	await create_timer(0.6).timeout
	assert(player.position.is_equal_approx(start), "Aim should not move character")
	assert(shots.size() >= 2 and shots.size() <= 3, "Held aim should fire at controlled rate")
	assert(shots[-1].is_equal_approx(Vector2.RIGHT))
	Input.action_press("aim_up")
	Input.action_press("move_up")
	await create_timer(0.3).timeout
	assert(player.position.y < start.y, "Arrow movement while firing")
	assert(shots[-1].x > 0 and shots[-1].y < 0)
	assert(is_equal_approx(shots[-1].length(), 1.0), "Diagonal direction normalized")
	Input.action_release("aim_up")
	Input.action_release("aim_right")
	Input.action_release("move_up")
	var count = shots.size()
	await create_timer(0.35).timeout
	assert(shots.size() == count, "Release stops firing")
	room.configure_controls()
	room.configure_controls()
	assert(InputMap.action_get_events("move_left").size() == 1)
	assert(InputMap.action_get_events("shoot").size() == 2)
	print("PASS: stationary directional firing, rate, diagonal aim, movement while firing, release, repeat binding setup")
	quit()
