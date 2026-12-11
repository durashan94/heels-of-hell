extends Control
## Real keyboard input is handled before GUI focus can consume Enter.
var starting: bool = false
var start_button: Button
var controls_button: Button
var best_label: Label
var record: Dictionary
var selected: int = 0
var controls_open: bool = false
var controls_panel: Panel
var press_start: Label
var clock: float = 0
var stage: Node2D

func text_at(parent: Node, words: String, at: Vector2, extent: Vector2, size: int, tint: Color) -> Label:
	var label = Label.new()
	label.text = words
	label.position = at
	label.size = extent
	label.add_theme_font_size_override("font_size",size)
	label.add_theme_color_override("font_color",tint)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label

func frame(color: Color, border: Color, thickness: int = 3) -> StyleBoxFlat:
	var style = StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(thickness)
	style.content_margin_left = 18
	style.content_margin_right = 18
	return style

func _ready() -> void:
	get_tree().paused = false
	record = JSON.parse_string(FileAccess.get_file_as_string("res://data/flow_presentation.json"))
	stage = Node2D.new()
	stage.set_script(load("res://scripts/title_stage.gd"))
	add_child(stage)
	text_at(self,"1 PLAYER / SUPERNATURAL ACTION",Vector2(44,30),Vector2(620,32),18,Color("c3a7d8"))
	text_at(self,str(record.subtitle),Vector2(560,302),Vector2(650,36),23,Color("e4d6ee"))
	press_start = text_at(self,"PRESS START",Vector2(595,350),Vector2(555,38),26,Color("efd28f"))
	press_start.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	start_button = menu_button("START NIGHT",Vector2(590,410))
	start_button.pressed.connect(start_night)
	controls_button = menu_button("CONTROLS",Vector2(590,494))
	controls_button.pressed.connect(open_controls)
	start_button.mouse_entered.connect(func(): select_item(0,false))
	controls_button.mouse_entered.connect(func(): select_item(1,false))
	start_button.focus_entered.connect(func(): select_item(0,false))
	controls_button.focus_entered.connect(func(): select_item(1,false))
	text_at(self,"UP / DOWN SELECT     ENTER / SPACE CONFIRM",Vector2(590,584),Vector2(610,32),18,Color("cab1dc"))
	text_at(self,"CLICK A BUTTON TO CHOOSE",Vector2(590,617),Vector2(610,30),16,Color("b49ac9"))
	best_label = text_at(self,"BEST  "+(RunState.format_run_time(RunState.best_normal_seconds) if RunState.best_normal_seconds>0 else "--:--.-"),Vector2(590,680),Vector2(610,38),24,Color("efd28f"))
	text_at(self,"NORMAL RUNS / LOCAL RECORD",Vector2(590,719),Vector2(610,25),15,Color("b49ac9"))
	build_controls()
	select_item(0)

func menu_button(words: String, at: Vector2) -> Button:
	var button = Button.new()
	button.text = words
	button.position = at
	button.size = Vector2(560,68)
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size",28)
	button.add_theme_stylebox_override("hover",frame(Color("44245e"),Color("f0dcff"),4))
	button.add_theme_stylebox_override("pressed",frame(Color("7943a0"),Color("ffffff"),4))
	button.add_theme_stylebox_override("focus",frame(Color(0,0,0,0),Color("f2d598"),4))
	add_child(button)
	return button

func select_item(index: int, focus: bool = true) -> void:
	selected = posmod(index,2)
	for i in range(2):
		var button = start_button if i==0 else controls_button
		button.text = (">  " if selected==i else "    ")+("START NIGHT" if i==0 else "CONTROLS")
		button.add_theme_stylebox_override("normal",frame(Color("593078") if selected==i else Color("191324"),Color("dcc0f3") if selected==i else Color("634279"),4 if selected==i else 2))
	if focus:
		(start_button if selected==0 else controls_button).grab_focus()

func build_controls() -> void:
	controls_panel = Panel.new()
	controls_panel.position = Vector2(450,230)
	controls_panel.size = Vector2(760,480)
	controls_panel.add_theme_stylebox_override("panel",frame(Color("171020"),Color("d7acf2"),5))
	add_child(controls_panel)
	text_at(controls_panel,"HOW TO PLAY",Vector2(26,20),Vector2(700,48),31,Color("ecd6fc"))
	text_at(controls_panel,"ARROWS — move\nWASD — aim and fire\nMOUSE + SPACE / CLICK — aim and fire\nE — interact\nP — retry menu\nL — club lights",Vector2(26,82),Vector2(700,225),23,Color("e7daee"))
	text_at(controls_panel,"Read offers before accepting. Your personal best uses completed normal runs.",Vector2(26,310),Vector2(700,65),19,Color("c7aad9"))
	var back = Button.new()
	back.text = "BACK  [ESC]"
	back.position = Vector2(210,398)
	back.size = Vector2(340,55)
	back.add_theme_font_size_override("font_size",24)
	back.pressed.connect(close_controls)
	controls_panel.add_child(back)
	controls_panel.hide()

func open_controls() -> void:
	if starting: return
	controls_open = true
	controls_panel.show()

func close_controls() -> void:
	controls_open = false
	controls_panel.hide()
	select_item(0)

func _process(delta: float) -> void:
	clock += delta
	press_start.modulate.a = .7+.3*(sin(clock*3.0)*.5+.5)

func _input(event: InputEvent) -> void:
	if starting or not event is InputEventKey or not event.pressed: return
	var codes = [event.keycode,event.physical_keycode]
	var confirm = KEY_ENTER in codes or KEY_KP_ENTER in codes or KEY_SPACE in codes
	var up = KEY_UP in codes or KEY_W in codes
	var down = KEY_DOWN in codes or KEY_S in codes
	var cancel = KEY_ESCAPE in codes
	if not (confirm or up or down or cancel): return
	get_viewport().set_input_as_handled()
	if event.echo: return
	if controls_open:
		if cancel or confirm: close_controls()
	elif up:
		select_item(selected-1)
	elif down:
		select_item(selected+1)
	elif confirm:
		if selected==0: start_night()
		else: open_controls()

func start_night() -> void:
	if starting or controls_open: return
	starting = true
	start_button.disabled = true
	controls_button.disabled = true
	RunState.reset_run()
	get_tree().call_deferred("change_scene_to_file","res://scenes/room.tscn")
