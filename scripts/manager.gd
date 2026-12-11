extends "res://scripts/bouncer.gd"
## Reuses normal chase/slam. Every second attack becomes a warned straight rush.
var charge_warning: float = 0.85
var charge_seconds: float = 0.55
var charge_speed: float = 600
var charge_damage: int = 30
var charge_phase: String = ""
var charge_remaining: float = 0
var charge_direction: Vector2 = Vector2.RIGHT
var attack_number: int = 0
var charge_hit: bool = false

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player) or player.input_locked or RunState.defeated:
		charge_phase = ""
		super._physics_process(delta)
		return
	if charge_phase.is_empty():
		var previous = phase
		super._physics_process(delta)
		if phase == "windup" and previous != "windup":
			attack_number += 1
			if attack_number % 2 == 0:
				charge_phase = "warning"
				charge_remaining = charge_warning
				charge_direction = (player.global_position-global_position).normalized()
				charge_hit = false
		return
	flash_remaining = maxf(0,flash_remaining-delta)
	self_modulate = hit_flash_color if flash_remaining>0 else Color.WHITE
	charge_remaining -= delta
	if charge_phase == "warning":
		if charge_remaining<=0:
			charge_phase = "rush"
			charge_remaining = charge_seconds
	else:
		var start = global_position
		var hit = move_and_collide(charge_direction*charge_speed*delta)
		var nearest = Geometry2D.get_closest_point_to_segment(player.global_position,start,global_position)
		if not charge_hit and nearest.distance_to(player.global_position)<=radius+player.radius+8:
			charge_hit = RunState.take_enemy_damage(charge_damage,protection_seconds)>0
		if charge_remaining<=0 or hit!=null:
			charge_phase = ""
			phase = "recovery"
			phase_remaining = recovery_seconds
	queue_redraw()

func _draw() -> void:
	super._draw()
	# Crown and locked direction line distinguish the boss and his rush.
	if not cast_art.available():
		draw_colored_polygon(PackedVector2Array([Vector2(-20,-145),Vector2(-24,-165),Vector2(-8,-155),Vector2(0,-174),Vector2(8,-155),Vector2(24,-165),Vector2(20,-145)]),Color("e8bd68"))
	if not charge_phase.is_empty():
		var end = charge_direction*charge_speed*charge_seconds
		draw_line(Vector2.ZERO,end,Color(1,.7,.3,.45),20)
		draw_line(Vector2.ZERO,end,Color("ffe3a1"),3)
		var side = charge_direction.orthogonal()*14
		draw_colored_polygon(PackedVector2Array([end,end-charge_direction*25+side,end-charge_direction*25-side]),Color("ffe3a1"))
