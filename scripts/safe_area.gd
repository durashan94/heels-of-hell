extends StaticBody2D
## Only enemies collide with this boundary. Player and bullets pass freely.
var base_radius: float = 100.0
func _ready() -> void:
	collision_layer = 8
	collision_mask = 0
	var collision = CollisionShape2D.new()
	var shape = CircleShape2D.new()
	shape.radius = base_radius + 8.0 # Extra clearance keeps navigation away from edge.
	collision.shape = shape
	add_child(collision)
func contains_floor_point(point: Vector2) -> bool:
	return global_position.distance_to(point) <= base_radius
func _draw() -> void:
	draw_circle(Vector2.ZERO,base_radius,Color(0.12,0.55,0.48,0.08))
	draw_arc(Vector2.ZERO,base_radius,0,TAU,80,Color(0.4,0.85,0.72,0.5),2)
