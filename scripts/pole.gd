extends StaticBody2D
## Raised base blocks feet; separate thin shaft blocks bullets at gun height.
var victory_record: Dictionary
var rain_remaining: float = 0
var rain_duration: float = 3
var confetti_enabled: bool = false
var reserved_by_dancer: bool = false
var base_radius: float = 28.0
var pole_height: float = 190.0
var shaft_radius: float = 5.0
var player: Node2D
var interaction_distance: float = 82.0
var clear_enemy_id: String = "main_floor_bouncer"
var prompt: Label

func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	var base_collision = CollisionShape2D.new()
	var circle = CircleShape2D.new()
	circle.radius = base_radius
	base_collision.shape = circle
	add_child(base_collision)
	var shaft = StaticBody2D.new()
	shaft.collision_layer = 1
	shaft.collision_mask = 0
	var shaft_collision = CollisionShape2D.new()
	var shaft_circle = CircleShape2D.new()
	shaft_circle.radius = shaft_radius
	shaft_collision.shape = shaft_circle
	shaft.add_child(shaft_collision)
	add_child(shaft)
	prompt = Label.new()
	prompt.position = Vector2(-145,42)
	prompt.size = Vector2(290,60)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.add_theme_font_size_override("font_size",18)
	add_child(prompt)

func _draw() -> void:
	if rain_remaining > 0:
		var elapsed = rain_duration-rain_remaining
		for i in range(22):
			var fall = fmod(elapsed*150+float(i)*29,280)
			var x = sin(float(i)*2.4)*65
			draw_set_transform(Vector2(x,-270+fall),sin(elapsed*3+float(i))*0.5)
			draw_rect(Rect2(-8,-4,16,8),Color("8de4a3"))
			draw_line(Vector2(-5,0),Vector2(5,0),Color("295b42"),2)
			if confetti_enabled and i%2 == 0:
				draw_rect(Rect2(10,-12,4,7),Color("f1c76d") if i%4 == 0 else Color("ea85d1"))
		draw_set_transform(Vector2.ZERO)
	draw_circle(Vector2.ZERO,base_radius,Color("64376f"))
	draw_arc(Vector2.ZERO,base_radius,0,TAU,48,Color("c992dd"),3)
	draw_line(Vector2.ZERO,Vector2(0,-pole_height),Color("91a4bd"),shaft_radius*2)
	draw_line(Vector2(-2,0),Vector2(-2,-pole_height),Color("e5f0ff"),2)
	draw_circle(Vector2(0,-pole_height),7,Color("d9e6f6"))

func is_player_near() -> bool:
	return is_instance_valid(player) and global_position.distance_to(player.global_position) <= interaction_distance

func can_practice() -> bool:
	return not reserved_by_dancer and not RunState.defeated and RunState.defeated_enemies.has(clear_enemy_id)

func _process(_delta: float) -> void:
	rain_remaining = maxf(0,rain_remaining-_delta)
	queue_redraw()
	if not is_player_near():
		prompt.text = ""
	elif reserved_by_dancer:
		prompt.text = "Honey’s victory dance!"
	elif player.on_pole:
		prompt.text = "E: step off pole\nVictory tips +$%d!" % int(victory_record.amount) if rain_remaining > 0 else "E: step off pole\nPractice — no cost"
	elif can_practice():
		prompt.text = "E: victory pole pose • +$%d tips once" % int(victory_record.amount) if not RunState.rewarded_ids.has(str(victory_record.reward_id)) else "E: practice on pole • no extra payment"
	else:
		prompt.text = "Clear the bouncer before pole practice"

func celebrate_victory() -> bool:
	if not can_practice() or victory_record.is_empty():
		return false
	if not RunState.award_earnings(str(victory_record.reward_id),int(victory_record.amount),"victory_tips"):
		return false
	start_money_rain(float(victory_record.rain_seconds))
	queue_redraw()
	return true

func start_money_rain(seconds: float, with_confetti: bool = false) -> void:
	# Visual-only helper. Only celebrate_victory awards the player's unique tips.
	rain_duration = maxf(0.1,seconds)
	rain_remaining = rain_duration
	confetti_enabled = with_confetti
	queue_redraw()
