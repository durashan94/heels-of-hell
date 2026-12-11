extends CanvasLayer
## A short opening thought, dismissed deliberately before controls begin.
signal continued
var is_open: bool = false
var continue_text: String = "Begin night  [Enter]"
var thoughts: Label

func _ready() -> void:
	layer = 40
	var bubble = Panel.new()
	bubble.position = Vector2(350,110)
	bubble.size = Vector2(580,170)
	var style = StyleBoxFlat.new()
	style.bg_color = Color("f1e5ff")
	style.border_color = Color("7b4b9d")
	style.set_border_width_all(3)
	style.set_corner_radius_all(28)
	bubble.add_theme_stylebox_override("panel",style)
	add_child(bubble)
	thoughts = Label.new()
	thoughts.position = Vector2(28,20)
	thoughts.size = Vector2(524,90)
	thoughts.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	thoughts.add_theme_font_size_override("font_size",25)
	thoughts.add_theme_color_override("font_color",Color("2b173a"))
	bubble.add_child(thoughts)
	var button = Button.new()
	button.position = Vector2(170,120)
	button.size = Vector2(240,36)
	button.text = continue_text
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(continue_night)
	bubble.add_child(button)
	var trail = Label.new()
	trail.position = Vector2(620,268)
	trail.text = "•\n  ·"
	trail.add_theme_font_size_override("font_size",24)
	trail.modulate = Color("f1e5ff")
	add_child(trail)
	hide()

func open_thought(words: String) -> void:
	thoughts.text = words
	is_open = true
	show()

func continue_night() -> void:
	if not is_open:
		return
	is_open = false
	hide()
	continued.emit()
