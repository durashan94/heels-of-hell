extends StaticBody2D
## Side seating furniture blocks walking, not bullets; it is not combat cover yet.
var furniture_style: String = "table"
var base_radius: float = 30.0

func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	var collision = CollisionShape2D.new()
	var circle = CircleShape2D.new()
	circle.radius = base_radius
	collision.shape = circle
	add_child(collision)

func _draw() -> void:
	if furniture_style == "stool":
		# A narrow pedestal and upholstered seat; the base is the walking obstacle.
		draw_circle(Vector2.ZERO,base_radius,Color("292337"))
		draw_arc(Vector2.ZERO,base_radius,0,TAU,32,Color("9b86b4"),2)
		draw_line(Vector2(0,-31),Vector2.ZERO,Color("b5a5c6"),5)
		draw_set_transform(Vector2(0,-34),0,Vector2(1,0.5))
		draw_circle(Vector2.ZERO,24,Color("743d94"))
		draw_arc(Vector2.ZERO,24,0,TAU,32,Color("e1b1f5"),3)
		draw_set_transform(Vector2.ZERO)
		return
	draw_circle(Vector2.ZERO,base_radius,Color("30283d"))
	draw_arc(Vector2.ZERO,base_radius,0,TAU,40,Color("665274"),1)
	draw_line(Vector2(0,-30),Vector2.ZERO,Color("8b799b"),7)
	draw_set_transform(Vector2(0,-32),0.0,Vector2(1.0,0.48))
	draw_circle(Vector2.ZERO,46,Color("795580"))
	draw_arc(Vector2.ZERO,46,0,TAU,48,Color("d2a8d9"),3)
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(-15,-52,10,17),Color("a6d5df"))
	draw_rect(Rect2(12,-47,10,13),Color("a6d5df"))
