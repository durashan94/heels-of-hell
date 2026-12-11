extends Node
## Shared run record: survives room changes, resets only for a new attempt.
signal stamina_changed
signal money_changed
signal health_changed
signal run_defeated
signal keys_changed
signal checkpoint_changed
signal weapon_changed
var elapsed_seconds: float = 0
var run_started: bool = false
var run_finished: bool = false
var best_normal_seconds: float = 0
var new_best_this_run: bool = false
var best_time_save_ok: bool = true
var best_time_path: String = "user://best_time_v1.cfg"
# Automated headless runs must never replace the player's real personal best.
var record_persistence_enabled: bool = false
var gun_upgraded: bool = false
var base_weapon_damage: int = 20
var gun_upgrade_record: Dictionary = {}
var progress_checkpoint_scene: String = ""
var progress_checkpoint_spawn: Vector2 = Vector2.ZERO
var progress_checkpoint_title: String = ""
var room_transition_pending: bool = false
var test_run: bool = false
var club_lights_enabled: bool = true # Visual preference survives rooms/retries.
var vip_checkpoint: Dictionary = {}
var max_stamina: int = 100
var stamina: int = 100
var minimum_speed_multiplier: float = 0.6
var defeated: bool = false
var has_arrival_position: bool = false
var arrival_position: Vector2 = Vector2.ZERO
var max_health: int = 100
var health: int = 100
var hit_protection_remaining: float = 0.0

func _ready() -> void:
	var config = JSON.parse_string(FileAccess.get_file_as_string("res://data/game_settings.json"))
	max_health = maxi(1, int(config.player.max_health))
	health = max_health
	max_stamina = maxi(1, int(config.stamina.maximum))
	stamina = max_stamina
	minimum_speed_multiplier = clampf(float(config.stamina.minimum_speed_multiplier), 0.1, 1.0)
	base_weapon_damage = int(config.weapon.damage)
	gun_upgrade_record = config.weapon.upgrade.duplicate(true)
	record_persistence_enabled = DisplayServer.get_name() != "headless"
	if record_persistence_enabled: load_best_time()

func _process(delta: float) -> void:
	if run_started and not defeated and not run_finished:
		elapsed_seconds += delta
	hit_protection_remaining = maxf(0.0, hit_protection_remaining - delta)

func take_enemy_damage(amount: int, protection_seconds: float) -> int:
	if health <= 0 or hit_protection_remaining > 0.0 or amount <= 0:
		return 0
	var lost = take_damage(amount)
	if lost > 0:
		hit_protection_remaining = maxf(0.0, protection_seconds)
	return lost

func take_damage(amount: int) -> int:
	# Clamp means keep a number inside a permitted range: here zero to maximum.
	if defeated or amount <= 0:
		return 0
	var previous = health
	health = clampi(health - amount, 0, max_health)
	var just_defeated = health == 0 and not defeated
	if just_defeated:
		defeated = true
	if health != previous:
		health_changed.emit()
	if just_defeated:
		run_defeated.emit()
	return previous - health

var total_recovered: int = 0
var available_money: int = 0
var total_spent: int = 0
var rewarded_ids: Dictionary = {}
var defeated_enemies: Dictionary = {}
var collected_keys: Dictionary = {}
var pending_key_drops: Dictionary = {}
var unlocked_doors: Dictionary = {}
var story_flags: Dictionary = {}

func award_earnings(reward_id: String, amount: int, source: String) -> bool:
	if defeated or reward_id.is_empty() or amount <= 0 or rewarded_ids.has(reward_id):
		return false
	rewarded_ids[reward_id] = {"amount": amount, "source": source}
	total_recovered += amount
	available_money += amount
	money_changed.emit()
	return true

func reset_run() -> void:
	elapsed_seconds = 0
	run_started = false
	run_finished = false
	new_best_this_run = false
	gun_upgraded = false
	weapon_changed.emit()
	progress_checkpoint_scene = ""
	progress_checkpoint_spawn = Vector2.ZERO
	progress_checkpoint_title = ""
	room_transition_pending = false
	test_run = false
	vip_checkpoint.clear()
	stamina = max_stamina
	stamina_changed.emit()
	has_arrival_position = false
	arrival_position = Vector2.ZERO
	defeated = false
	hit_protection_remaining = 0.0
	health = max_health
	health_changed.emit()
	total_recovered = 0
	available_money = 0
	total_spent = 0
	rewarded_ids.clear()
	defeated_enemies.clear()
	collected_keys.clear()
	pending_key_drops.clear()
	unlocked_doors.clear()
	story_flags.clear()
	keys_changed.emit()
	money_changed.emit()

func begin_run_timer() -> void:
	# Room changes keep the same timer. Title screen never calls this.
	if not run_finished: run_started = true

func finish_run() -> void:
	if run_finished: return
	run_finished = true
	new_best_this_run = false
	if test_run or not run_started or elapsed_seconds <= 0: return
	if best_normal_seconds<=0 or elapsed_seconds<best_normal_seconds:
		best_normal_seconds = elapsed_seconds
		new_best_this_run = true
		best_time_save_ok = save_best_time()

func format_run_time(seconds: float) -> String:
	var tenths = int(round(maxf(0,seconds)*10.0))
	return "%d:%02d.%d" % [floori(float(tenths)/600.0),floori(float(tenths)/10.0)%60,tenths%10]

func load_best_time(path_override: String = "") -> void:
	if not path_override.is_empty(): best_time_path = path_override
	best_normal_seconds = 0
	var saved = ConfigFile.new()
	if saved.load(best_time_path)!=OK: return
	var value = float(saved.get_value("normal_run","seconds",0))
	if is_finite(value) and value>0 and value<604800:
		best_normal_seconds = value

func save_best_time() -> bool:
	if not record_persistence_enabled: return false
	var saved = ConfigFile.new()
	saved.set_value("normal_run","seconds",best_normal_seconds)
	saved.set_value("normal_run","rules","v1: title excluded; in-run dialogue included; paused menus/defeat excluded")
	return saved.save(best_time_path)==OK

func buy_healing(price: int, heal_amount: int) -> Dictionary:
	# Check everything before changing health or money.
	if defeated:
		return {"success": false, "message": "Attempt ended — restart to play again."}
	if price < 0 or heal_amount <= 0:
		return {"success": false, "message": "Invalid drink settings — no purchase made."}
	if health >= max_health:
		return {"success": false, "message": "Health is full — no purchase made."}
	if available_money < price:
		return {"success": false, "message": "Not enough money — no purchase made."}
	var restored = mini(heal_amount, max_health - health)
	health += restored
	available_money -= price
	total_spent += price
	health_changed.emit()
	money_changed.emit()
	return {"success": true, "message": "Restored %d health. Paid $%d." % [restored, price]}

func collect_key(key_id: String) -> bool:
	if defeated or key_id.is_empty() or collected_keys.has(key_id) or not pending_key_drops.has(key_id):
		return false
	collected_keys[key_id] = true
	pending_key_drops.erase(key_id)
	keys_changed.emit()
	return true

func unlock_door(door_id: String, required_key: String, required_recovered: int = 0) -> bool:
	if defeated or door_id.is_empty() or required_key.is_empty():
		return false
	if total_recovered < required_recovered:
		return false
	if unlocked_doors.has(door_id):
		return true
	if not collected_keys.has(required_key):
		return false
	unlocked_doors[door_id] = true
	return true # Key stays with the player; no money is spent.

func stamina_speed_multiplier() -> float:
	# At full stamina use normal speed; exhaustion never prevents walking.
	return lerpf(minimum_speed_multiplier, 1.0, float(stamina) / max_stamina)

func accept_customer_payment(reward_id: String, amount: int, stamina_cost: int) -> bool:
	# Validate before either change, so repeated rewards cannot repeat the cost.
	if stamina_cost < 0 or stamina < stamina_cost:
		return false
	if not award_earnings(reward_id, amount, "customer"):
		return false
	stamina -= stamina_cost
	stamina_changed.emit()
	return true

func buy_stamina(price: int, restore_amount: int) -> Dictionary:
	if defeated:
		return {"success": false, "message": "Attempt ended — restart to play again."}
	if price < 0 or restore_amount <= 0:
		return {"success": false, "message": "Invalid drink settings — no purchase made."}
	if stamina >= max_stamina:
		return {"success": false, "message": "Stamina is full — no purchase made."}
	if available_money < price:
		return {"success": false, "message": "Not enough money — no purchase made."}
	var restored = mini(restore_amount, max_stamina - stamina)
	stamina += restored
	available_money -= price
	total_spent += price
	stamina_changed.emit()
	money_changed.emit()
	return {"success": true, "message": "Restored %d stamina. Paid $%d." % [restored, price]}

func capture_vip_checkpoint() -> void:
	if not vip_checkpoint.is_empty():
		return # Backtracking cannot overwrite entry money or duplicate rewards.
	vip_checkpoint = {
		"test_run": test_run, "total_recovered": total_recovered, "available_money": available_money,
		"total_spent": total_spent, "rewarded_ids": rewarded_ids.duplicate(true),
		"defeated_enemies": defeated_enemies.duplicate(true),
		"collected_keys": collected_keys.duplicate(true),
		"pending_key_drops": pending_key_drops.duplicate(true),
		"unlocked_doors": unlocked_doors.duplicate(true), "story_flags": story_flags.duplicate(true)
	}

func restore_vip_checkpoint() -> bool:
	if vip_checkpoint.is_empty():
		return false
	var saved = vip_checkpoint.duplicate(true)
	reset_run()
	vip_checkpoint = saved.duplicate(true)
	test_run = bool(saved.get("test_run",false))
	total_recovered = int(saved.total_recovered)
	available_money = int(saved.available_money)
	total_spent = int(saved.total_spent)
	rewarded_ids = saved.rewarded_ids.duplicate(true)
	defeated_enemies = saved.defeated_enemies.duplicate(true)
	collected_keys = saved.collected_keys.duplicate(true)
	pending_key_drops = saved.pending_key_drops.duplicate(true)
	unlocked_doors = saved.unlocked_doors.duplicate(true)
	story_flags = saved.story_flags.duplicate(true)
	# Retry replenishes health/stamina but restores money, not an extra payment.
	health = max_health
	stamina = max_stamina
	health_changed.emit()
	stamina_changed.emit()
	money_changed.emit()
	keys_changed.emit()
	return true

func prepare_test_run(stage: String, config: Dictionary) -> bool:
	# Only this explicit test helper prepares earlier progress; normal play is unchanged.
	if stage not in ["main","vip","suite_one","suite_two","vip_house_mom","vip_celebration","office"]:
		return false
	reset_run()
	test_run = true
	if stage == "main":
		return true
	var main_reward = config.earnings.pickup
	award_earnings(str(main_reward.id),int(main_reward.amount),"collectible")
	var main_people = [config.customer]+config.additional_customers
	for person in main_people:
		if total_recovered >= int(config.earnings.escape_goal):
			break
		award_earnings(str(person.reward_id),int(person.payment),"customer")
	if total_recovered < int(config.earnings.escape_goal):
		award_earnings("test_main_topup",int(config.earnings.escape_goal)-total_recovered,"test_setup")
	defeated_enemies[str(config.enemies.bouncer.id)] = true
	collected_keys[str(config.progression.vip_key.id)] = true
	unlocked_doors[str(config.progression.vip_door.id)] = true
	for flag in ["intro_seen","dancer_spoken","bouncer_awake","bouncer_celebrated"]:
		story_flags[flag] = true
	# All Level2 test starts keep a valid VIP-entry retry snapshot.
	capture_vip_checkpoint()
	if stage == "vip":
		return true
	var earned_here = 0
	for person in config.vip_room.customers:
		if earned_here >= int(config.vip_room.earnings_goal):
			break
		award_earnings(str(person.reward_id),int(person.payment),"customer")
		earned_here += int(person.payment)
	defeated_enemies[str(config.enemies.vip_bouncer.id)] = true
	for flag in ["vip_intro_seen","vip_luna_spoken","vip_honey_spoken","vip_bouncer_awake"]:
		story_flags[flag] = true
	if stage in ["suite_one","vip_house_mom"]:
		return true
	defeated_enemies[str(config.enemies.shadow_host.id)] = true
	var suite_one_pay = config.vip_suite_one.guarded_earnings
	award_earnings(str(suite_one_pay.id),int(suite_one_pay.amount),"collectible")
	story_flags[str(config.vip_room.distress.heard_flag)] = true
	if stage == "suite_two":
		return true
	for enemy in config.vip_suite_two.rescue_enemies:
		defeated_enemies[str(enemy.id)] = true
	defeated_enemies[str(config.vip_suite_two.rescue_clear_id)] = true
	defeated_enemies[str(config.enemies.house_mom.id)] = true
	story_flags[str(config.vip_room.house_mom.revealed_flag)] = true
	story_flags["nia_rescued"] = true
	story_flags[str(config.vip_suite_two.antagonist.revealed_flag)] = true
	collected_keys[str(config.vip_suite_two.seal.id)] = true
	if stage == "office":
		gun_upgraded = true
	var suite_two_pay = config.vip_suite_two.guarded_earnings
	award_earnings(str(suite_two_pay.id),int(suite_two_pay.amount),"collectible")
	return true

func set_progress_checkpoint(scene_path: String, spawn: Vector2, title: String) -> void:
	progress_checkpoint_scene = scene_path
	progress_checkpoint_spawn = spawn
	progress_checkpoint_title = title
	checkpoint_changed.emit()

func mark_enemy_defeated(enemy_id: String) -> void:
	if enemy_id.is_empty():
		return
	defeated_enemies[enemy_id] = true
	checkpoint_changed.emit()

func retry_progress_checkpoint() -> String:
	if progress_checkpoint_scene.is_empty():
		return ""
	# Keep all current rewards, purchases, keys, story and defeated-enemy IDs.
	# Only health/stamina and temporary attack/arrival state are reset.
	defeated = false
	health = max_health
	stamina = max_stamina
	hit_protection_remaining = 0
	room_transition_pending = false
	has_arrival_position = true
	arrival_position = progress_checkpoint_spawn
	health_changed.emit()
	stamina_changed.emit()
	keys_changed.emit()
	checkpoint_changed.emit()
	return progress_checkpoint_scene

func current_weapon_damage() -> int:
	return int(gun_upgrade_record.damage) if gun_upgraded else base_weapon_damage

func gun_upgrade_unlocked() -> bool:
	for enemy_id in gun_upgrade_record.get("required_enemy_ids",[]):
		if not defeated_enemies.has(str(enemy_id)):
			return false
	return not gun_upgrade_record.is_empty()

func claim_gun_upgrade() -> Dictionary:
	if defeated:
		return {"success": false, "message": "Attempt ended — retry first."}
	if gun_upgraded:
		return {"success": false, "message": "Gun already upgraded — nothing charged."}
	if not gun_upgrade_unlocked():
		return {"success": false, "message": "Locked: defeat the VIP bouncer, Suite 1 host and all four captors."}
	var price = int(gun_upgrade_record.price)
	var damage = int(gun_upgrade_record.damage)
	if price < 0 or damage <= base_weapon_damage:
		return {"success": false, "message": "Invalid upgrade settings — nothing charged."}
	if available_money < price:
		return {"success": false, "message": "Not enough money — nothing charged."}
	available_money -= price
	total_spent += price
	gun_upgraded = true
	weapon_changed.emit()
	money_changed.emit()
	return {"success": true, "message": "%s claimed! Damage: %d → %d." % [str(gun_upgrade_record.display_name),base_weapon_damage,damage]}
