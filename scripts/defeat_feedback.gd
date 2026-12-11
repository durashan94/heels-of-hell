extends Node2D
## Decorative defeat cue only. Enemy removal/rewards still happen immediately.
var record: Dictionary
var elapsed: float = 0

func _process(delta: float) -> void:
	elapsed += delta
	if elapsed>=float(record.get("defeat_seconds",.45)):
		queue_free()
	else:
		queue_redraw()

func _draw() -> void:
	var progress = clampf(elapsed/float(record.get("defeat_seconds",.45)),0,1)
	var alpha = 1-progress
	var center = Vector2(0,-65)
	var radius = lerpf(10,float(record.get("defeat_radius",52)),progress)
	draw_arc(center,radius,0,TAU,40,Color(.8,.45,1,alpha),3)
	for i in range(9):
		var direction = Vector2.from_angle(i*TAU/9)
		draw_line(center+direction*radius*.7,center+direction*(radius+9),Color(1,.83,.5,alpha),3)
	draw_string(ThemeDB.fallback_font,Vector2(-43,-112-progress*15),str(record.get("defeat_text","BANISHED")),HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color(1,.9,.65,alpha))
