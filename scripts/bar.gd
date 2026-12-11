extends Node2D
## A safe test bar: opening its menu never spends money.
signal menu_opened
signal menu_closed
var stamina_record: Dictionary = {"name":"Second Wind", "price":15, "restore_amount":30}
var upgrade_enabled: bool = false
var upgrade_selected: bool = false
var upgrade_record: Dictionary = {}
var stamina_selected: bool = false
var player: Node2D
var price: int = 20
var heal_amount: int = 30
var interaction_distance: float = 85.0
var menu_open: bool = false
var purchase_completed: bool = false
var menu_panel: Panel
var menu_text: Label
var prompt: Label
var result_message: String = ""

func _ready() -> void:
	prompt = Label.new()
	prompt.position = Vector2(-150, -98)
	prompt.size = Vector2(300, 48)
	prompt.add_theme_font_size_override("font_size", 20)
	prompt.z_index = 5
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(prompt)
	var overlay = CanvasLayer.new()
	add_child(overlay)
	menu_panel = Panel.new()
	menu_panel.size = Vector2(760, 440)
	menu_panel.position = (get_viewport_rect().size - menu_panel.size) / 2.0
	menu_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color("171b30")
	panel_style.border_color = Color("8de4d8")
	panel_style.set_border_width_all(3)
	menu_panel.add_theme_stylebox_override("panel", panel_style)
	overlay.add_child(menu_panel)
	menu_text = Label.new()
	menu_text.position = Vector2(18, 14)
	menu_text.size = Vector2(724, 408)
	menu_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	menu_text.add_theme_font_size_override("font_size", 21)
	menu_panel.add_child(menu_text)
	menu_panel.hide()

func is_player_near() -> bool:
	return is_instance_valid(player) and global_position.distance_to(player.global_position) <= interaction_distance

func open_menu() -> bool:
	if not is_player_near():
		return false
	menu_open = true
	purchase_completed = false
	stamina_selected = false
	upgrade_selected = false
	result_message = ""
	menu_panel.show()
	refresh_menu()
	menu_opened.emit()
	return true

func close_menu() -> void:
	var was_open = menu_open
	menu_open = false
	menu_panel.hide()
	if was_open:
		menu_closed.emit()

func confirm_purchase() -> void:
	if not menu_open or not is_player_near():
		return
	var result: Dictionary
	if upgrade_selected and upgrade_enabled:
		result = RunState.claim_gun_upgrade()
	else:
		result = RunState.buy_stamina(int(stamina_record.price), int(stamina_record.restore_amount)) if stamina_selected else RunState.buy_healing(price, heal_amount)
	result_message = result.message
	purchase_completed = result.success
	refresh_menu()

func select_drink(select_stamina: bool) -> void:
	upgrade_selected = false
	stamina_selected = select_stamina
	result_message = ""
	refresh_menu()

func select_upgrade() -> void:
	if not upgrade_enabled:
		return
	upgrade_selected = true
	result_message = ""
	refresh_menu()

func refresh_menu() -> void:
	var selected = str(upgrade_record.display_name) if upgrade_selected else (str(stamina_record.name) if stamina_selected else "Healing")
	var lines = ["SAFE BAR", "1. Healing: $%d — restore up to %d health" % [price,heal_amount],
		"2. %s: $%d — restore up to %d stamina" % [stamina_record.name,stamina_record.price,stamina_record.restore_amount]]
	if upgrade_enabled:
		var cost = "FREE" if int(upgrade_record.price) == 0 else "$%d" % int(upgrade_record.price)
		lines.append("3. %s: %s — gun damage %d → %d" % [upgrade_record.display_name,cost,RunState.base_weapon_damage,int(upgrade_record.damage)])
		lines.append("Upgrade: " + ("CLAIMED" if RunState.gun_upgraded else ("READY — earned by clearing Level 2" if RunState.gun_upgrade_unlocked() else "LOCKED — clear VIP bouncer, host and four captors")))
	lines.append("Selected: %s | Available: $%d" % [selected,RunState.available_money])
	lines.append("Health: %d/%d | Stamina: %d/%d | Gun damage: %d" % [RunState.health,RunState.max_health,RunState.stamina,RunState.max_stamina,RunState.current_weapon_damage()])
	lines.append("Drinks are fictional game effects.")
	lines.append(result_message)
	lines.append("1/2: drinks | 3: upgrade | Enter: confirm | Esc: close" if upgrade_enabled else "1/2: drinks | Enter: buy | Esc: close")
	menu_text.text = "\n".join(lines)

func _process(_delta: float) -> void:
	prompt.text = "SAFE BAR\n%s" % (("E: drinks + upgrade" if upgrade_enabled else "E: view drinks") if is_player_near() else ("Drinks + gun tuning • approach" if upgrade_enabled else "Health + stamina • approach"))
	if menu_open:
		if not is_player_near():
			close_menu() # Walking away cancels without charging.
		else:
			refresh_menu()

func _draw() -> void:
	# Larger back-of-room counter and sign backing improve visibility.
	draw_rect(Rect2(-158,-103,316,58), Color("151f31"))
	draw_rect(Rect2(-158,-103,316,58), Color("8de4d8"), false, 2.0)
	draw_rect(Rect2(-140,-20,280,38), Color("36576e"))
	draw_rect(Rect2(-146,-26,292,8), Color("b7dce8"))
	for x in [-90, -30, 30, 90]:
		draw_rect(Rect2(x-6,-41,12,15), Color("9be0c6"))
	draw_line(Vector2(-135, 10), Vector2(135, 10), Color("8de4d8"), 3.0)
