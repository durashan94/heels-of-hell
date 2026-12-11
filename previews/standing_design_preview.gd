extends Node2D
## Isolated art comparison. F6 runs this scene; F5 still runs the unchanged game.
const ART_PATH = "res://assets/characters/protagonist/standing-design-v3.png"
var room: Node2D
var candidate: Sprite2D
var candidate_larger: Sprite2D
var target_height: float
var larger_height: float = 128.0

func _ready() -> void:
	RunState.reset_run()
	room = load("res://scenes/room.tscn").instantiate()
	add_child(room)
	# Freeze the comparison without changing the source scene or its code.
	room.opening_thought.continue_night()
	room.process_mode = Node.PROCESS_MODE_DISABLED
	room.main_floor_ui.hide()
	if is_instance_valid(room.test_ui):
		room.test_ui.hide()
	room.player.use_standing_art = false
	room.player.visual_height = 112
	room.player.position = Vector2(420,450)
	room.player.aim_direction = Vector2.RIGHT
	room.player.queue_redraw()
	target_height = 112.0 # Keep the approved112/128 comparison after integration.
	var texture = load(ART_PATH) as Texture2D
	if texture == null:
		push_error("Standing design preview: artwork could not be loaded.")
		get_tree().quit(1)
		return
	candidate = Sprite2D.new()
	candidate.name = "StandingArtProof"
	candidate.texture = texture
	candidate.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# Anchor the image at its feet, as the existing character drawing does.
	candidate.position = Vector2(640,450)
	candidate.offset = Vector2(0,-texture.get_height()/2.0)
	candidate.scale = Vector2.ONE*target_height/float(texture.get_height())
	candidate.z_index = 20
	add_child(candidate)
	# Same image, slightly larger display only; no gameplay or collision changes.
	candidate_larger = candidate.duplicate() as Sprite2D
	candidate_larger.name = "StandingArtProof128"
	candidate_larger.position = Vector2(850,450)
	candidate_larger.scale = Vector2.ONE*larger_height/float(texture.get_height())
	add_child(candidate_larger)
	build_notes()
	if "--capture-standing-proof" in OS.get_cmdline_user_args():
		capture_proof()

func words(parent: Node, at: Vector2, text: String, font_size: int, color: Color = Color("f2e4ff")) -> Label:
	var label = Label.new()
	label.position = at
	label.text = text
	label.add_theme_font_size_override("font_size",font_size)
	label.add_theme_color_override("font_color",color)
	parent.add_child(label)
	return label

func build_notes() -> void:
	var overlay = CanvasLayer.new()
	overlay.layer = 100
	add_child(overlay)
	var header = ColorRect.new()
	header.position = Vector2.ZERO
	header.size = Vector2(1280,180)
	header.color = Color("100c1b")
	overlay.add_child(header)
	words(overlay,Vector2(40,22),"HEELS OF HELL / STANDING DESIGN PROOF",28)
	words(overlay,Vector2(40,70),"New art: current 112px height vs. 128px (about 14% larger).",22)
	words(overlay,Vector2(40,109),"Review skin tone, hair stripe, stars, silhouette and heel shape at normal window size.",19)
	words(overlay,Vector2(40,142),"Preview only. The playable character, aiming, combat and progression are unchanged.",17,Color("c5a9db"))
	words(overlay,Vector2(330,287),"PLACEHOLDER / 112px",16)
	words(overlay,Vector2(566,287),"NEW ART / 112px",16)
	words(overlay,Vector2(774,287),"NEW ART / 128px",16)
	var footer = ColorRect.new()
	footer.position = Vector2(0,720)
	footer.size = Vector2(1280,80)
	footer.color = Color("100c1b")
	overlay.add_child(footer)
	words(overlay,Vector2(40,731),"Static art comparison. Esc: close preview. F5 in Godot: play the normal game.",20)
	words(overlay,Vector2(40,763),"Weapon stays separate. Walking, shooting and hurt artwork require a later approved step.",17,Color("c5a9db"))

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		get_tree().quit()

func capture_proof() -> void:
	# Save a real Godot-rendered frame, not an edited mockup.
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var path = ProjectSettings.globalize_path("user://standing-main-floor.png")
	var error = get_viewport().get_texture().get_image().save_png(path)
	print("STANDING PREVIEW CAPTURE: ",path," result=",error)
	get_tree().quit(0 if error==OK else 1)
