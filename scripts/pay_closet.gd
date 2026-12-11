extends StaticBody2D
## A visible staff-pay cupboard; room code owns its one-time opening/reward.
var player: Node2D
var opened: bool = false
var base_radius: float = 55
var interaction_distance: float = 85

func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	var shape = CollisionShape2D.new()
	var rectangle = RectangleShape2D.new()
	rectangle.size = Vector2(110,20)
	shape.shape = rectangle
	add_child(shape)

func is_player_near() -> bool:
	return is_instance_valid(player) and position.distance_to(player.position)<=interaction_distance

func _draw() -> void:
	draw_rect(Rect2(-58,-110,116,110),Color("ba8bc7"))
	draw_rect(Rect2(-54,-106,108,106),Color("160f20"))
	if opened:
		draw_rect(Rect2(-75,-103,18,103),Color("56305f"))
		draw_rect(Rect2(57,-103,18,103),Color("56305f"))
		draw_line(Vector2(-50,-54),Vector2(50,-54),Color("aa80b5"),3)
	else:
		draw_rect(Rect2(-52,-103,50,103),Color("4a2857"))
		draw_rect(Rect2(2,-103,50,103),Color("4a2857"))
		draw_rect(Rect2(-10,-63,20,23),Color("e5bf78"))
		draw_circle(Vector2(0,-53),3,Color("302035"))
	draw_string(ThemeDB.fallback_font,Vector2(-45,-84),"STAFF PAY",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("f2d799"))
