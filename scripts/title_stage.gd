extends Node2D
## Menu-only arcade stage. Reuses the approved actor; never shoots or collides.
var clock: float = 0
var performer: CharacterBody2D
const GLYPHS = {
	"H":["10001","10001","10001","11111","10001","10001","10001"],
	"E":["11111","10000","10000","11110","10000","10000","11111"],
	"L":["10000","10000","10000","10000","10000","10000","11111"],
	"S":["11111","10000","10000","11111","00001","00001","11111"],
	"O":["01110","10001","10001","10001","10001","10001","01110"],
	"F":["11111","10000","10000","11110","10000","10000","10000"]
}

func _ready() -> void:
	performer = CharacterBody2D.new()
	performer.set_script(load("res://scripts/player.gd"))
	performer.position = Vector2(285,664)
	performer.scale = Vector2.ONE*3.5
	performer.input_locked = true
	performer.aim_direction = Vector2(1,-0.12).normalized()
	performer.aim_distance = 31
	performer.aim_marker_radius = 0
	add_child(performer)
	performer.collision_layer = 0
	performer.collision_mask = 0
	performer.set_physics_process(false)
	performer.set_process(false)
	performer.set_process_unhandled_input(false)

func _process(delta: float) -> void:
	clock += delta
	# A few pixels of motion; no flashing strobe and no new animation frames.
	performer.position.y = 664+sin(clock*2.4)*3
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0,0,1280,800),Color("100c1b"))
	for i in range(7):
		var x = float(i)*210+sin(clock*0.35+i)*35
		draw_colored_polygon(PackedVector2Array([Vector2(x,-40),Vector2(x-200,800),Vector2(x+130,800)]),Color(0.5,0.15,0.7,0.035))
	# Restrained arcade floor grid recedes behind the character stage.
	for i in range(10):
		var y = 540+float(i*i)*3.2
		draw_line(Vector2(0,y),Vector2(1280,y),Color("382345"),1)
	for i in range(13):
		draw_line(Vector2(640,470),Vector2(float(i)*128-128,800),Color("382345"),1)
	draw_set_transform(Vector2(285,680),0,Vector2(1,.27))
	draw_circle(Vector2.ZERO,210,Color("3b1e4a"))
	draw_arc(Vector2.ZERO,210,0,TAU,64,Color("ba7cdf"),5)
	draw_arc(Vector2.ZERO,190,0,TAU,64,Color("6c3d89"),2)
	draw_set_transform(Vector2.ZERO)
	for i in range(11):
		var h = 14+absf(sin(clock*1.8+i*.7))*30
		draw_rect(Rect2(42+i*22,730-h,12,h),Color("8550aa"))
	# A few slow decorative bill/spark shapes rather than busy particle rain.
	for i in range(7):
		var at = Vector2(70+i*58,290+sin(clock*.65+i*2)*120)
		draw_rect(Rect2(at,Vector2(6,6)),Color("bca2d4"))
	# Original5x7 block lettering, drawn on a pixel grid without an outside font.
	draw_word("HEELS",Vector2(552,105),Color("f0dcff"))
	draw_word("OF HELL",Vector2(552,205),Color("bd78ef"))

func draw_word(word: String, at: Vector2, color: Color) -> void:
	var x = at.x
	for character in word:
		if character==" ":
			x += 48
			continue
		var rows = GLYPHS[character]
		for row in range(7):
			for column in range(5):
				if rows[row][column]=="1":
					var rect = Rect2(x+column*16,at.y+row*12,16,12)
					draw_rect(Rect2(rect.position+Vector2(5,6),rect.size),Color("5c2579"))
					draw_rect(rect,color)
		x += 96
