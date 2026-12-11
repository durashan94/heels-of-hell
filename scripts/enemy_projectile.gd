extends CharacterBody2D
## Slow supernatural shot: swept movement prevents passing through walls.
var player: Node2D
var damage: int = 20
var protection_seconds: float = 0.75
var remaining_life: float = 6.0
var radius: float = 8.0
var visual_height: float = 58.0

func _ready() -> void:
	add_to_group("enemy_projectiles")
	collision_layer = 0
	collision_mask = 1 # Walls and player. Furniture and friendly people aren't cover.
	var collision = CollisionShape2D.new()
	var shape = CircleShape2D.new()
	shape.radius = radius
	collision.shape = shape
	add_child(collision)

func _physics_process(delta: float) -> void:
	if RunState.defeated or not is_instance_valid(player):
		queue_free()
		return
	if player.input_locked:
		return # Never damage someone reading or buying supplies.
	remaining_life -= delta
	if remaining_life <= 0:
		queue_free()
		return
	var hit = move_and_collide(velocity*delta)
	if hit != null:
		if hit.get_collider() == player:
			RunState.take_enemy_damage(damage,protection_seconds)
		queue_free()

func _draw() -> void:
	draw_arc(Vector2.ZERO,radius+3,0,TAU,24,Color("ab608b"),2)
	draw_line(Vector2.ZERO,Vector2(0,-visual_height),Color(0.7,0.3,0.6,0.35),1)
	draw_circle(Vector2(0,-visual_height),radius+3,Color("773778"))
	draw_circle(Vector2(0,-visual_height),radius,Color("ef8bd3"))
	draw_circle(Vector2(0,-visual_height),radius*0.4,Color("ffe9ec"))
