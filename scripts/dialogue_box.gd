extends CanvasLayer
## Reusable framed conversation. It reports a choice; it does not award money.
signal choice_made(accepted: bool)
signal left_conversation
var is_open: bool = false
var emblem: Label
var speaker: Label
var message: Label
var accept_button: Button
var decline_button: Button
var leave_button: Button
var portrait: TextureRect
var portrait_id: String = ""
var portrait_art = preload("res://scripts/cast_art.gd").new()

func _ready() -> void:
	layer = 50
	var panel = Panel.new()
	panel.position = Vector2(64, get_viewport().get_visible_rect().size.y - 310)
	panel.size = Vector2(get_viewport().get_visible_rect().size.x - 128, 260)
	var frame = StyleBoxFlat.new()
	frame.bg_color = Color("130f22")
	frame.border_color = Color("e6dcff")
	frame.set_border_width_all(5)
	frame.shadow_color = Color("5a317e")
	frame.shadow_size = 5
	panel.add_theme_stylebox_override("panel",frame)
	add_child(panel)
	emblem = Label.new()
	var portrait_frame = Panel.new()
	portrait_frame.position = Vector2(20,20)
	portrait_frame.size = Vector2(112,112)
	portrait_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(portrait_frame)
	portrait = TextureRect.new()
	portrait.position = Vector2(4,4)
	portrait.size = Vector2(104,104)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait_frame.add_child(portrait)
	emblem.position = Vector2(20,142)
	emblem.size = Vector2(112,64)
	emblem.text = "FRIENDLY"
	emblem.modulate = Color("8affdf")
	emblem.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	emblem.add_theme_font_size_override("font_size",15)
	emblem.modulate = Color("8affdf")
	panel.add_child(emblem)
	speaker = Label.new()
	speaker.position = Vector2(150,18)
	speaker.add_theme_font_size_override("font_size",24)
	speaker.modulate = Color("d7b4ff")
	panel.add_child(speaker)
	message = Label.new()
	message.position = Vector2(150,58)
	message.size = Vector2(panel.size.x-180,115)
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.add_theme_font_size_override("font_size",22)
	panel.add_child(message)
	accept_button = Button.new()
	accept_button.position = Vector2(150,182)
	accept_button.size = Vector2(460,54)
	accept_button.focus_mode = Control.FOCUS_NONE
	accept_button.add_theme_font_size_override("font_size",19)
	accept_button.pressed.connect(func(): choose(true))
	panel.add_child(accept_button)
	decline_button = Button.new()
	decline_button.position = Vector2(630,182)
	decline_button.size = Vector2(460,54)
	decline_button.focus_mode = Control.FOCUS_NONE
	decline_button.add_theme_font_size_override("font_size",19)
	decline_button.pressed.connect(func(): choose(false))
	panel.add_child(decline_button)
	leave_button = Button.new()
	leave_button.text = "Leave [Esc]"
	leave_button.position = Vector2(panel.size.x-150,16)
	leave_button.size = Vector2(130,36)
	leave_button.focus_mode = Control.FOCUS_NONE
	leave_button.pressed.connect(leave_conversation)
	panel.add_child(leave_button)
	leave_button.hide()
	hide()

func show_offer(payment: int, record: Dictionary, art_id: String = "") -> void:
	set_portrait(art_id)
	leave_button.hide()
	emblem.text = "FRIENDLY"
	emblem.modulate = Color("8affdf")
	speaker.text = str(record.speaker)
	message.text = str(record.offer_line) % payment + "\n" + str(record.payment_note)
	accept_button.text = "[1 / Enter] " + str(record.accept_line)
	decline_button.text = "[2 / Esc] " + str(record.decline_line)
	is_open = true
	show()

func dismiss() -> void:
	is_open = false
	hide()
	portrait_id = ""
	portrait.texture = null

func choose(accepted: bool) -> void:
	if not is_open:
		return
	dismiss() # Close first so a second click cannot repeat payment.
	choice_made.emit(accepted)

func show_conversation(record: Dictionary, art_id: String = "") -> void:
	set_portrait(art_id)
	leave_button.visible = bool(record.get("allow_leave",false))
	emblem.text = str(record.get("marker","FRIENDLY")).replace("◇","")
	emblem.modulate = Color("ffb78c") if emblem.text.contains("BOSS") or emblem.text.contains("HOSTILE") else Color("8affdf")
	speaker.text = str(record.speaker)
	message.text = str(record.message)
	accept_button.text = "[1 / Enter] " + str(record.accept_line)
	decline_button.text = ("[2] " if leave_button.visible else "[2 / Esc] ") + str(record.decline_line)
	is_open = true
	show()

func set_portrait(art_id: String) -> void:
	portrait_id = art_id
	portrait.texture = null
	if art_id.is_empty(): return
	# Use a region of existing approved art, without editing the source image.
	if not portrait_art.ensure_catalog(): return
	var entry = portrait_art.catalog.assets.get(art_id,{})
	if entry.is_empty(): return
	var texture = load(str(entry.path)) as Texture2D
	if texture == null: return
	var region = entry.get("portrait_region",[280,0,480,480])
	var face = AtlasTexture.new()
	face.atlas = texture
	face.region = Rect2(float(region[0]),float(region[1]),float(region[2]),float(region[3]))
	portrait.texture = face

func leave_conversation() -> void:
	if not is_open or not leave_button.visible:
		return
	dismiss()
	left_conversation.emit()
