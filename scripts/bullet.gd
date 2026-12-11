extends CharacterBody2D
## A projectile is a moving object fired by a weapon.

var radius: float = 4.0
var damage: int = 20
var visual_height: float = 58.0
var remaining_life: float = 2.0

func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	collision_layer = 0 # Bullets do not block the player or other bullets.
	collision_mask = 3 # Detect walls/player (1) and enemies (2); shooter is ignored.
	var collision = CollisionShape2D.new()
	var circle = CircleShape2D.new()
	circle.radius = radius
	collision.shape = circle
	add_child(collision)

func _physics_process(delta: float) -> void:
	remaining_life -= delta
	if remaining_life <= 0.0:
		queue_free() # Remove this temporary game object, not any project file.
		return
	# Sweep along the whole movement path so fast shots still detect walls.
	sweep_motion(velocity * delta)

func sweep_motion(motion: Vector2) -> void:
	var hit = move_and_collide(motion)
	if hit != null:
		var target = hit.get_collider()
		if is_instance_valid(target) and target.has_method("take_damage"):
			target.take_damage(damage)
		queue_free()

func _draw() -> void:
	draw_circle(Vector2(0, -visual_height), radius, Color("fff0a6"))
