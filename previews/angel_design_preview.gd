extends Node2D
## Static art proof. This scene does not replace Angel in normal play.
var room: Node2D
var candidate: Sprite2D
var marker: Polygon2D
var record: Dictionary

func _ready() -> void:
	RunState.reset_run()
	record = JSON.parse_string(FileAccess.get_file_as_string("res://previews/angel_art_preview.json"))
	room = load("res://scenes/room.tscn").instantiate()
	add_child(room)
	room.opening_thought.continue_night()
	room.process_mode = Node.PROCESS_MODE_DISABLED
	room.main_floor_ui.hide()
	if is_instance_valid(room.test_ui): room.test_ui.hide()
	room.player.position = point(record.protagonist_position)
	room.player.aim_direction = Vector2.RIGHT
	room.player.face_aim(Vector2.RIGHT)
	room.player.queue_redraw()
	room.friendly_dancer.position = point(record.current_angel_position)
	var texture = load(str(record.asset_path)) as Texture2D
	if texture==null:
		push_error("Angel preview artwork has not been imported.")
		get_tree().quit(1)
		return
	candidate = Sprite2D.new()
	candidate.name = "AngelArtProof"
	candidate.texture = texture
	candidate.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	candidate.position = point(record.candidate_position)
	candidate.offset = Vector2(0,-texture.get_height()/2.0)
	candidate.scale = Vector2.ONE*float(record.height)/float(texture.get_height())
	candidate.z_index = 5
	add_child(candidate)
	# The icon stays independent of the artwork, as it does for existing friends.
	marker = Polygon2D.new()
	marker.polygon = PackedVector2Array([Vector2(0,-7),Vector2(7,0),Vector2(0,7),Vector2(-7,0)])
	marker.color = Color(str(record.marker_color))
	marker.position = candidate.position+Vector2(0,-float(record.height)-float(record.marker_gap))
	marker.z_index = 6
	add_child(marker)
	build_notes()

func point(value: Array) -> Vector2:
	return Vector2(float(value[0]),float(value[1]))

func words(parent: Node, at: Vector2, text: String, size: int) -> void:
	var label = Label.new()
	label.position = at
	label.text = text
	label.add_theme_font_size_override("font_size",size)
	label.add_theme_color_override("font_color",Color("f2e4ff"))
	parent.add_child(label)

func build_notes() -> void:
	var overlay = CanvasLayer.new()
	overlay.layer = 100
	add_child(overlay)
	var header = ColorRect.new()
	header.size = Vector2(1280,180)
	header.color = Color("100c1b")
	overlay.add_child(header)
	words(overlay,Vector2(40,22),"ANGEL / SUPPORTING CHARACTER ART PROOF",28)
	words(overlay,Vector2(40,70),"Protagonist:128px. Proposed Angel:112px, with simpler supporting-character detail.",21)
	words(overlay,Vector2(40,109),"Cyan outfit and bun retained. Friendly diamond remains separate from the artwork.",19)
	words(overlay,Vector2(40,142),"Preview only. Angel's live artwork, dialogue and behavior remain unchanged.",17)
	words(overlay,Vector2(340,270),"PROTAGONIST / 128px",16)
	words(overlay,Vector2(589,270),"ANGEL / CURRENT",16)
	words(overlay,Vector2(800,270),"ANGEL / ART PROOF",16)
	var footer = ColorRect.new()
	footer.position = Vector2(0,720)
	footer.size = Vector2(1280,80)
	footer.color = Color("100c1b")
	overlay.add_child(footer)
	words(overlay,Vector2(40,731),"Review Angel's face, bun, outfit and heels at normal game size. Esc: close preview.",20)
	words(overlay,Vector2(40,763),"F5: normal game. Integration and the remaining cast require another approved step.",17)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE:
		get_tree().quit()
