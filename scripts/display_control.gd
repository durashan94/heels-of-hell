extends Node
## One display control survives room changes; it never alters the room or player.
const DESIGN_SIZE := Vector2i(1280, 800)
var fullscreen_button: Button
var return_mode: Window.Mode = Window.MODE_MAXIMIZED
var changing_mode: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var layer := CanvasLayer.new()
	layer.layer = 300
	add_child(layer)
	fullscreen_button = Button.new()
	fullscreen_button.name = "FullscreenButton"
	fullscreen_button.position = Vector2(1044, 756)
	fullscreen_button.size = Vector2(196, 32)
	# Clicking this must not move Enter/Space focus away from dialogue or Start.
	fullscreen_button.focus_mode = Control.FOCUS_NONE
	fullscreen_button.add_theme_font_size_override("font_size", 16)
	fullscreen_button.tooltip_text = "Toggle fullscreen: F11 (Fn + F11 on some Macs). Escape still closes conversations."
	for state in ["normal", "hover", "pressed"]:
		var border := StyleBoxFlat.new()
		border.bg_color = Color("281a36") if state == "normal" else Color("54316d")
		border.border_color = Color("bfa3d2")
		border.set_border_width_all(2)
		fullscreen_button.add_theme_stylebox_override(state, border)
	layer.add_child(fullscreen_button)
	fullscreen_button.pressed.connect(toggle_fullscreen)
	refresh_button()

func is_fullscreen() -> bool:
	return get_window().mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]

func toggle_fullscreen() -> void:
	if changing_mode:
		return
	var window := get_window()
	if is_fullscreen():
		if OS.get_name() == "macOS" and return_mode == Window.MODE_MAXIMIZED:
			# macOS finishes leaving its fullscreen desktop asynchronously.
			# Asking it to zoom at the same instant can lose the maximization.
			changing_mode = true
			fullscreen_button.disabled = true
			window.mode = Window.MODE_WINDOWED
			await get_tree().create_timer(.75, true, false, true).timeout
			window.mode = Window.MODE_MAXIMIZED
			fullscreen_button.disabled = false
			changing_mode = false
		else:
			window.mode = return_mode
	else:
		return_mode = Window.MODE_MAXIMIZED if window.mode == Window.MODE_MAXIMIZED else Window.MODE_WINDOWED
		# Ordinary fullscreen is friendlier to screen recording than exclusive mode.
		window.mode = Window.MODE_FULLSCREEN
	refresh_button()

func refresh_button() -> void:
	fullscreen_button.text = "WINDOWED  [F11]" if is_fullscreen() else "FULLSCREEN  [F11]"

func _process(_delta: float) -> void:
	# Also follows the Mac's green window button and browser/OS fullscreen exits.
	refresh_button()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and (event.keycode == KEY_F11 or event.physical_keycode == KEY_F11):
		get_viewport().set_input_as_handled()
		if not event.echo:
			toggle_fullscreen()
