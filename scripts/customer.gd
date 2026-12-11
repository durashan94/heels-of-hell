extends Node2D
## A friendly customer has no collision shape and no damage handler.
## Bullets therefore pass through without harming or stopping at this customer.
signal payment_earned(amount: int)

var player: Node2D
var role: String = "customer"
var display_name: String = "Customer"
var reward_id: String = ""
var dialogue_record: Dictionary = {}
var blocked_dialogue: Dictionary = {}
var blocking_enemy_id: String = ""
var outfit_color: Color = Color("258d85")
var stamina_cost: int = 0
var payment: int = 50
var interaction_distance: float = 80.0
var paid: bool = false
var seated: bool = false
var offer_label: Label
var cast_art = preload("res://scripts/cast_art.gd").new()

func _ready() -> void:
	cast_art.setup("customers",reward_id)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	offer_label = Label.new()
	offer_label.position = Vector2(-125, -168)
	offer_label.size = Vector2(250, 76)
	offer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	offer_label.add_theme_font_size_override("font_size", 17)
	add_child(offer_label)
	update_offer()

func is_player_near() -> bool:
	return is_instance_valid(player) and global_position.distance_to(player.global_position) <= interaction_distance

func accept_offer() -> bool:
	if RunState.defeated or paid or is_blocked() or not is_player_near():
		return false
	# First milestone: immediate test payment. Timing/dance challenge comes later.
	if not RunState.accept_customer_payment(reward_id, payment, stamina_cost):
		return false
	paid = true
	payment_earned.emit(payment)
	update_offer()
	return true

func _process(_delta: float) -> void:
	update_offer()
	queue_redraw()

func update_offer() -> void:
	if paid:
		offer_label.text = "FRIENDLY PAID  %s • paid $%d" % [display_name, payment]
	elif is_player_near() and is_blocked():
		offer_label.text = "FRIENDLY %s\nBouncer blocks dances • E: talk" % display_name
	elif is_player_near():
		offer_label.text = "FRIENDLY %s\nOffer: $%d • E: talk" % [display_name,payment]
	else:
		offer_label.text = "FRIENDLY %s" % display_name

func _draw() -> void:
	# A teal diamond and explicit text identify friendliness without color alone.
	if not paid and is_player_near():
		draw_arc(Vector2.ZERO, interaction_distance, 0, TAU, 64, Color("548d86"), 2.0)
	draw_circle(Vector2.ZERO, 18, Color("183b3b"))
	if cast_art.draw_body(self):
		# The approved image includes its chair. Do not draw a duplicate below it.
		cast_art.draw_friend_marker(self)
		return
	if seated:
		draw_rect(Rect2(-22,-62,44,55),Color("4b3557"))
		draw_rect(Rect2(-22,-62,44,55),Color("a389b4"),false,2)
		draw_rect(Rect2(-15,-82,30,40),outfit_color)
		draw_circle(Vector2(0,-97),13,Color("ab7961"))
		for side in [-1,1]:
			var x = float(side)*8.0
			draw_line(Vector2(x,-42),Vector2(x*2,-22),Color("b8d3d0"),8)
			draw_line(Vector2(x*2,-22),Vector2(x*2,0),Color("b8d3d0"),8)
	else:
		draw_rect(Rect2(-15,-76,30,56), outfit_color)
		draw_circle(Vector2(0,-91), 13, Color("ab7961"))
		draw_line(Vector2(-8,-20), Vector2(-10,0), Color("b8d3d0"), 8)
		draw_line(Vector2(8,-20), Vector2(10,0), Color("b8d3d0"), 8)
	draw_colored_polygon(PackedVector2Array([Vector2(0,-117),Vector2(9,-108),Vector2(0,-99),Vector2(-9,-108)]), Color("8affdf"))

func is_blocked() -> bool:
	return not blocking_enemy_id.is_empty() and not RunState.defeated_enemies.has(blocking_enemy_id)
