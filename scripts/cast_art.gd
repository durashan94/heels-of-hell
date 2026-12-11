extends RefCounted
## Presentation only: images share the actor's feet; no collision or game state.
static var catalog: Dictionary = {}
static var textures: Dictionary = {}
var normal_id: String = ""
var revealed_id: String = ""

func ensure_catalog() -> bool:
	if catalog.is_empty():
		var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/cast_art.json"))
		if parsed is Dictionary:
			catalog = parsed
		else:
			push_error("cast_art.json must be a valid art-settings object.")
			return false
	return true

func setup(group: String, identity: String) -> void:
	if not ensure_catalog(): return
	var binding = catalog.get("bindings",{}).get(group,{}).get(identity,"")
	if binding is Dictionary:
		normal_id = str(binding.get("normal",""))
		revealed_id = str(binding.get("revealed",""))
	else:
		normal_id = str(binding)
		revealed_id = ""
	# Cache both forms during construction, before the transformation countdown.
	for id in [normal_id,revealed_id]:
		if not id.is_empty() and not textures.has(id):
			var record = catalog.get("assets",{}).get(id,{})
			if record.has("path"):
				textures[id] = load(str(record.path)) as Texture2D

func art_id(revealed: bool = false) -> String:
	return revealed_id if revealed and not revealed_id.is_empty() else normal_id

func height(revealed: bool = false) -> float:
	return float(catalog.get("assets",{}).get(art_id(revealed),{}).get("height",0))

func available(revealed: bool = false) -> bool:
	return textures.get(art_id(revealed)) is Texture2D

func draw_body(canvas: Node2D, revealed: bool = false) -> bool:
	var texture = textures.get(art_id(revealed)) as Texture2D
	if texture == null:
		return false # Retain the old geometric drawing if a binding is absent.
	var h = height(revealed)
	var w = h * float(texture.get_width()) / float(texture.get_height())
	canvas.draw_texture_rect(texture,Rect2(-w*0.5,-h,w,h),false)
	return true

func draw_friend_marker(canvas: Node2D) -> void:
	var y = -height()-float(catalog.get("marker_gap",14))
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(0,y-8),Vector2(8,y),Vector2(0,y+8),Vector2(-8,y)
	]),Color("8affdf"))
