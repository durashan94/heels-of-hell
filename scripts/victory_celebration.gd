extends Node2D
## Decorative celebration only. No payment, damage, input or progress changes.
var elapsed: float = 0
var performer: CharacterBody2D
var source_player: CharacterBody2D

func _ready() -> void:
	performer = CharacterBody2D.new()
	performer.set_script(load("res://scripts/player.gd"))
	for property in ["skin_color","outfit_color","hair_base_color","hair_accent_color"]:
		performer.set(property,source_player.get(property))
	performer.visual_height = 190
	performer.position = Vector2(310,605)
	performer.input_locked = true
	performer.on_pole = true
	add_child(performer)
	performer.collision_layer = 0
	performer.collision_mask = 0
	performer.set_physics_process(false)

func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()

func _draw() -> void:
	# Slow moving spotlights, not a flashing strobe.
	for i in range(3):
		var center = Vector2(220+i*390+sin(elapsed*.6+i)*65,540)
		draw_colored_polygon(PackedVector2Array([Vector2(150+i*460,0),center+Vector2(-160,60),center+Vector2(160,60)]),Color(.6,.2,.85,.08))
	draw_set_transform(Vector2(310,620),0,Vector2(1,.27))
	draw_circle(Vector2.ZERO,190,Color("432151"))
	draw_arc(Vector2.ZERO,190,0,TAU,72,Color("e6ba74"),4)
	draw_set_transform(Vector2.ZERO)
	# Existing pole-pose artwork gets a matching decorative pole.
	draw_line(Vector2(277,330),Vector2(277,620),Color("8594ae"),8)
	draw_line(Vector2(275,330),Vector2(275,620),Color("e7dbf4"),3)
	draw_circle(Vector2(277,330),7,Color("e7dbf4"))
	for i in range(65):
		var x = fmod(float(i)*173.0+sin(elapsed*1.2+i)*25+1280,1280)
		var y = fmod(float(i)*97.0+elapsed*(55+i%5*14),860)-35
		draw_set_transform(Vector2(x,y),sin(elapsed+i)*.8)
		if i%3==0:
			draw_rect(Rect2(-12,-6,24,12),Color("91d9ad"))
			draw_rect(Rect2(-9,-4,18,8),Color("285b45"),false,1)
			draw_circle(Vector2.ZERO,2,Color("285b45"))
		else:
			draw_rect(Rect2(-3,-5,6,10),Color("e7ba6b") if i%2==0 else Color("c982eb"))
	draw_set_transform(Vector2.ZERO)
