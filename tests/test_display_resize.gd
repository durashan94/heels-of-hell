extends SceneTree
## Run with a real window: headless mode cannot verify OS fullscreen behavior.
var display: Node
var state: Node

func _initialize() -> void:
	call_deferred("check")

func settle() -> void:
	await create_timer(.25).timeout

func assert_canvas() -> void:
	assert(root.get_visible_rect().size.is_equal_approx(Vector2(1280,800)), "Logical room must stay 1280x800")
	var transform := root.get_final_transform()
	# Screen-fitting rectangles round to whole physical pixels (at most one pixel).
	assert(absf(transform.x.length()-transform.y.length()) <= 1.0/800.0, "Uniform scaling within one pixel")
	var fitted := transform * Rect2(Vector2.ZERO,Vector2(1280,800))
	assert(fitted.position.x >= -.1 and fitted.position.y >= -.1)
	assert(fitted.end.x <= root.size.x+.1 and fitted.end.y <= root.size.y+.1, "Full room fits")
	assert(Rect2(Vector2.ZERO,Vector2(1280,800)).encloses(display.fullscreen_button.get_global_rect()))
	print("PASS: physical window ",root.size," -> full logical room, equal horizontal/vertical scale, accessible display button")

func f11(echo: bool = false) -> void:
	var event := InputEventKey.new()
	event.keycode = KEY_F11
	event.pressed = true
	event.echo = echo
	display._input(event)

func check() -> void:
	assert(DisplayServer.get_name() != "headless")
	display = root.get_node("DisplayControl")
	state = root.get_node("RunState")
	state.record_persistence_enabled = false
	assert(root.content_scale_size == Vector2i(1280,800))
	assert(root.content_scale_mode == Window.CONTENT_SCALE_MODE_CANVAS_ITEMS)
	assert(root.content_scale_aspect == Window.CONTENT_SCALE_ASPECT_KEEP)
	assert(ProjectSettings.get_setting("display/window/size/mode") == Window.MODE_MAXIMIZED)
	assert(display.fullscreen_button.focus_mode == Control.FOCUS_NONE)
	var title = load("res://scenes/title_screen.tscn").instantiate()
	root.add_child(title)
	current_scene = title
	await settle()
	for extent in [Vector2i(1280,800),Vector2i(1600,1000),Vector2i(1440,810),Vector2i(1000,900)]:
		root.mode = Window.MODE_WINDOWED
		root.size = extent
		await settle()
		assert_canvas()
		assert(Rect2(Vector2.ZERO,Vector2(1280,800)).encloses(title.start_button.get_global_rect()))
		assert(Rect2(Vector2.ZERO,Vector2(1280,800)).encloses(title.controls_button.get_global_rect()))
	# Click path, repeat guard, keyboard path, and restoring the previous mode.
	var saved_size := root.size
	display.fullscreen_button.pressed.emit()
	await create_timer(1.5).timeout
	assert(display.is_fullscreen())
	assert(display.fullscreen_button.text.contains("WINDOWED"))
	f11(true)
	assert(display.is_fullscreen())
	assert_canvas()
	f11()
	await create_timer(1.5).timeout
	assert(root.mode == Window.MODE_WINDOWED)
	assert(root.size == saved_size, "Restore resizable window size")
	root.mode = Window.MODE_MAXIMIZED
	await settle()
	f11()
	await create_timer(1.5).timeout
	assert(display.is_fullscreen())
	assert_canvas()
	f11()
	await create_timer(1.5).timeout
	assert(root.mode == Window.MODE_MAXIMIZED)
	print("PASS: button and F11 enter/exit fullscreen, key repeat ignored, previous window/maximized mode restored")
	# The global display button remains through real scene changes.
	title.start_night()
	await settle()
	assert(current_scene.has_method("current_objective"))
	assert(root.get_node("DisplayControl") == display)
	assert_canvas()
	assert(state.total_recovered == 0 and state.health == state.max_health)
	print("PASS: title Start still works, persistent display control survives room change, new-run state preserved")
	quit()
