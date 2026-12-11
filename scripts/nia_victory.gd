extends Node2D
## Short, skippable celebration. It never awards money itself.
signal finished
var player: CharacterBody2D
var nia: Node2D
var obstacles: Array[Node2D] = []
var record: Dictionary
var phase: String = "walking"
var active: bool = true
var elapsed: float = 0
var dance_remaining: float = 0
var path: PackedVector2Array
var player_path: PackedVector2Array
var player_spot: Vector2
var nia_spot: Vector2
var bubble: CanvasLayer
var words: Label

func _ready() -> void:
	player.input_locked = true
	player.shot_pending = false
	player_spot = Vector2(record.player_spot[0],record.player_spot[1])
	nia_spot = Vector2(record.nia_spot[0],record.nia_spot[1])
	path = walking_path(nia.position,nia_spot)
	player_path = walking_path(player.position,player_spot)
	bubble = CanvasLayer.new()
	bubble.layer = 25
	add_child(bubble)
	var panel = Panel.new()
	panel.position = Vector2(650,88)
	panel.size = Vector2(590,84)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style = StyleBoxFlat.new()
	style.bg_color = Color("2c183a")
	style.border_color = Color("e3bd77")
	style.set_border_width_all(2)
	panel.add_theme_stylebox_override("panel",style)
	bubble.add_child(panel)
	words = Label.new()
	words.position = Vector2(12,8)
	words.size = Vector2(566,68)
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.add_theme_font_size_override("font_size",20)
	words.text = str(record.arrival_line)
	panel.add_child(words)

func walking_path(start: Vector2, target: Vector2) -> PackedVector2Array:
	var prefix = PackedVector2Array()
	var safe_start = start
	# First step outward if the player is standing close to a table base.
	for obstacle in obstacles:
		var offset = safe_start-obstacle.position
		var clearance = obstacle.base_radius+26
		if offset.length()<clearance:
			safe_start = obstacle.position+(offset.normalized() if offset.length()>0 else Vector2.DOWN)*clearance
			prefix.append(safe_start)
	var points: Array[Vector2] = [safe_start,target]
	for obstacle in obstacles:
		var radius = (obstacle.base_radius+30)/cos(PI/8)
		for i in range(8):
			var point = obstacle.position+Vector2.from_angle(i*TAU/8)*radius
			if Rect2(70,210,1140,480).has_point(point):
				points.append(point)
	var graph = AStar2D.new()
	for i in range(points.size()):
		graph.add_point(i,points[i])
	for i in range(points.size()):
		for j in range(i+1,points.size()):
			var clear = true
			for obstacle in obstacles:
				if Geometry2D.segment_intersects_circle(points[i],points[j],obstacle.position,obstacle.base_radius+24)>=0:
					clear = false
					break
			if clear:
				graph.connect_points(i,j)
	var route = graph.get_point_path(0,1)
	prefix.append_array(route.slice(1) if route.size()>1 else PackedVector2Array([target]))
	return prefix

func _process(delta: float) -> void:
	if not active or RunState.defeated:
		return
	elapsed += delta
	if phase=="walking":
		if not path.is_empty():
			nia.position = nia.position.move_toward(path[0],float(record.walk_speed)*delta)
			if nia.position.distance_to(path[0])<1:
				nia.position = path[0]
				path.remove_at(0)
		if not player_path.is_empty():
			player.position = player.position.move_toward(player_path[0],float(record.player_walk_speed)*delta)
			if player.position.distance_to(player_path[0])<1:
				player.position = player_path[0]
				player_path.remove_at(0)
		if path.is_empty() and player_path.is_empty():
			phase = "dancing"
			dance_remaining = float(record.dance_seconds)
			nia.is_pole_dancing = true
			player.on_pole = true # Existing victory pose; no actual pole interaction.
			words.text = str(record.victory_line)
	else:
		dance_remaining -= delta
		if dance_remaining<=0:
			finish()
	queue_redraw()

func _draw() -> void:
	if not active or phase!="dancing":
		return
	var center = (player.position+nia.position)*.5
	for i in range(36):
		var x = clampf(center.x+sin(i*2.3)*140,55,1225)
		var top = maxf(190,center.y-220)
		var y = top+fmod(elapsed*110+i*23,maxf(60,center.y-top))
		draw_set_transform(Vector2(x,y),sin(elapsed*2+i)*.5)
		if i%3==0:
			draw_rect(Rect2(-8,-4,16,8),Color("8de4a3"))
			draw_line(Vector2(-5,0),Vector2(5,0),Color("295b42"),2)
		else:
			draw_rect(Rect2(-2,-4,4,8),Color("e6bd70") if i%2==0 else Color("ca87e2"))
	draw_set_transform(Vector2.ZERO)

func finish() -> void:
	if not active:
		return
	active = false
	# Skipping also ends at the intended dance spot, never at the fight location.
	player.position = player_spot
	nia.position = nia_spot
	nia.is_pole_dancing = false
	player.on_pole = false
	player.rotation = 0
	player.input_locked = false
	player.shot_pending = false
	bubble.hide()
	finished.emit()
	queue_free()
