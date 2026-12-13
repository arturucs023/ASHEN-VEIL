extends Node

## Global run state. It survives room changes and is the single source of truth
## for progression, checkpoints, shortcuts and narrative flags.
## Registered as an autoload named "GameState".

signal names_changed(total: int)
signal lost_names_changed(active: bool, position: Vector2)
signal checkpoint_changed(checkpoint_id: StringName, position: Vector2)
signal boss_defeated(boss_id: StringName)
signal shortcut_opened(shortcut_id: StringName)
signal item_acquired(item_id: StringName)
signal equipment_changed()
signal stats_changed()
signal inventory_changed()
signal room_visited(room_id: StringName)
signal quests_changed()

const START_CHECKPOINT := &"umbral"
const START_POSITION := Vector2(72.0, 1024.0)

var player_names: int = 0
var lost_names: int = 0
var lost_names_position: Vector2 = Vector2.ZERO
var lost_names_region: StringName = &""
var has_lost_names: bool = false

var checkpoint_id: StringName = START_CHECKPOINT
var checkpoint_position: Vector2 = START_POSITION
var checkpoint_room: StringName = &"umbral"
var current_region: StringName = &"marchitas"
var pending_entry: StringName = &""

var defeated_bosses: Array[StringName] = []
var opened_shortcuts: Array[StringName] = []
var acquired_items: Array[StringName] = []
var equipped_weapon: StringName = &"sword_broken_voice"
var equipped_armor: StringName = &"mantle_veedor"

var npc_states: Dictionary = {}
var world_flags: Dictionary = {}
var playtime: float = 0.0

var stats: CharacterStats = CharacterStats.new()
var inventory: Dictionary = {"name_wax": 3}
var weapon_levels: Dictionary = {}
var visited_rooms: Array[StringName] = []
var current_room: StringName = &""
var quest_stages: Dictionary = {}

var _track_playtime: bool = false


func _process(delta: float) -> void:
	if _track_playtime and not get_tree().paused:
		playtime += delta


func set_playtime_tracking(enabled: bool) -> void:
	_track_playtime = enabled


func add_names(amount: int) -> void:
	if amount <= 0:
		return
	player_names += amount
	names_changed.emit(player_names)


func spend_names(amount: int) -> bool:
	if amount < 0 or player_names < amount:
		return false
	player_names -= amount
	names_changed.emit(player_names)
	return true


func drop_names_on_death(position: Vector2) -> void:
	lost_names = player_names
	lost_names_position = position
	lost_names_region = current_region
	has_lost_names = lost_names > 0
	player_names = 0
	names_changed.emit(player_names)
	lost_names_changed.emit(has_lost_names, lost_names_position)


func recover_lost_names() -> int:
	if not has_lost_names:
		return 0
	var recovered := lost_names
	player_names += recovered
	lost_names = 0
	lost_names_region = &""
	has_lost_names = false
	lost_names_changed.emit(false, Vector2.ZERO)
	names_changed.emit(player_names)
	return recovered


func clear_lost_names() -> void:
	lost_names = 0
	lost_names_region = &""
	has_lost_names = false
	lost_names_changed.emit(false, Vector2.ZERO)


func set_checkpoint(id: StringName, position: Vector2, room: StringName = &"") -> void:
	checkpoint_id = id
	checkpoint_position = position
	if not room.is_empty():
		checkpoint_room = room
	checkpoint_changed.emit(checkpoint_id, checkpoint_position)


func mark_boss_defeated(boss_id: StringName) -> void:
	if defeated_bosses.has(boss_id):
		return
	defeated_bosses.append(boss_id)
	boss_defeated.emit(boss_id)


func is_boss_defeated(boss_id: StringName) -> bool:
	return defeated_bosses.has(boss_id)


func open_shortcut(shortcut_id: StringName) -> void:
	if opened_shortcuts.has(shortcut_id):
		return
	opened_shortcuts.append(shortcut_id)
	shortcut_opened.emit(shortcut_id)


func is_shortcut_open(shortcut_id: StringName) -> bool:
	return opened_shortcuts.has(shortcut_id)


func acquire_item(item_id: StringName) -> void:
	if acquired_items.has(item_id):
		return
	acquired_items.append(item_id)
	item_acquired.emit(item_id)


func has_item(item_id: StringName) -> bool:
	return acquired_items.has(item_id)


func set_npc_state(npc_id: StringName, state_value: StringName) -> void:
	npc_states[String(npc_id)] = String(state_value)


func get_npc_state(npc_id: StringName) -> StringName:
	return StringName(str(npc_states.get(String(npc_id), "")))


func set_world_flag(flag: StringName, value: Variant) -> void:
	world_flags[String(flag)] = value


func get_world_flag(flag: StringName, default_value: Variant = null) -> Variant:
	return world_flags.get(String(flag), default_value)


func add_item(item_id: StringName, count: int = 1) -> void:
	if count <= 0:
		return
	var key := String(item_id)
	inventory[key] = int(inventory.get(key, 0)) + count
	inventory_changed.emit()


func remove_item(item_id: StringName, count: int = 1) -> bool:
	var key := String(item_id)
	var current := int(inventory.get(key, 0))
	if current < count:
		return false
	inventory[key] = current - count
	if int(inventory[key]) <= 0:
		inventory.erase(key)
	inventory_changed.emit()
	return true


func item_count(item_id: StringName) -> int:
	return int(inventory.get(String(item_id), 0))


func upgrade_attribute(attribute: StringName) -> bool:
	var cost := stats.level_cost()
	if not spend_names(cost):
		return false
	if not stats.increase_attribute(attribute):
		return false
	stats_changed.emit()
	return true


func upgrade_weapon(weapon_id: StringName) -> bool:
	if not remove_item(&"name_shard", 1):
		return false
	var key := String(weapon_id)
	weapon_levels[key] = int(weapon_levels.get(key, 0)) + 1
	equipment_changed.emit()
	stats_changed.emit()
	return true


func weapon_level(weapon_id: StringName) -> int:
	return int(weapon_levels.get(String(weapon_id), 0))


func set_equipped_weapon(weapon_id: StringName) -> void:
	equipped_weapon = weapon_id
	equipment_changed.emit()


func set_equipped_armor(armor_id: StringName) -> void:
	equipped_armor = armor_id
	equipment_changed.emit()


func mark_room_visited(room_id: StringName) -> void:
	if visited_rooms.has(room_id):
		return
	visited_rooms.append(room_id)
	room_visited.emit(room_id)


func quest_stage(quest_id: StringName) -> int:
	return int(quest_stages.get(String(quest_id), -1))


func start_quest(quest_id: StringName) -> void:
	if quest_stage(quest_id) >= 0:
		return
	quest_stages[String(quest_id)] = 0
	quests_changed.emit()


func set_quest_stage(quest_id: StringName, stage: int) -> void:
	quest_stages[String(quest_id)] = maxi(stage, 0)
	quests_changed.emit()


func reset_new_game() -> void:
	player_names = 0
	lost_names = 0
	lost_names_position = Vector2.ZERO
	lost_names_region = &""
	has_lost_names = false
	checkpoint_id = START_CHECKPOINT
	checkpoint_position = START_POSITION
	checkpoint_room = &"umbral"
	current_region = &"marchitas"
	pending_entry = &""
	defeated_bosses.clear()
	opened_shortcuts.clear()
	acquired_items.clear()
	equipped_weapon = &"sword_broken_voice"
	equipped_armor = &"mantle_veedor"
	npc_states.clear()
	world_flags.clear()
	playtime = 0.0
	stats = CharacterStats.new()
	inventory = {"name_wax": 3}
	weapon_levels.clear()
	visited_rooms.clear()
	quest_stages.clear()
	names_changed.emit(player_names)
	lost_names_changed.emit(false, Vector2.ZERO)
	checkpoint_changed.emit(checkpoint_id, checkpoint_position)
	equipment_changed.emit()
	stats_changed.emit()
	inventory_changed.emit()


func to_dict() -> Dictionary:
	return {
		"player_names": player_names,
		"lost_names": lost_names,
		"lost_names_position": [lost_names_position.x, lost_names_position.y],
		"lost_names_region": String(lost_names_region),
		"has_lost_names": has_lost_names,
		"checkpoint_id": String(checkpoint_id),
		"checkpoint_position": [checkpoint_position.x, checkpoint_position.y],
		"checkpoint_room": String(checkpoint_room),
		"current_region": String(current_region),
		"defeated_bosses": _string_array(defeated_bosses),
		"opened_shortcuts": _string_array(opened_shortcuts),
		"acquired_items": _string_array(acquired_items),
		"equipped_weapon": String(equipped_weapon),
		"equipped_armor": String(equipped_armor),
		"npc_states": npc_states.duplicate(true),
		"world_flags": world_flags.duplicate(true),
		"playtime": playtime,
		"stats": stats.to_dict(),
		"inventory": inventory.duplicate(true),
		"weapon_levels": weapon_levels.duplicate(true),
		"visited_rooms": _string_array(visited_rooms),
		"quest_stages": quest_stages.duplicate(true),
	}


func from_dict(data: Dictionary) -> void:
	player_names = int(data.get("player_names", 0))
	lost_names = int(data.get("lost_names", 0))
	lost_names_position = _vector_from_data(data.get("lost_names_position", [0.0, 0.0]))
	lost_names_region = StringName(str(data.get("lost_names_region", "")))
	has_lost_names = bool(data.get("has_lost_names", false))
	checkpoint_id = StringName(str(data.get("checkpoint_id", START_CHECKPOINT)))
	checkpoint_position = _vector_from_data(data.get("checkpoint_position", [START_POSITION.x, START_POSITION.y]))
	checkpoint_room = StringName(str(data.get("checkpoint_room", "umbral")))
	current_region = StringName(str(data.get("current_region", "marchitas")))
	defeated_bosses = _name_array(data.get("defeated_bosses", []))
	opened_shortcuts = _name_array(data.get("opened_shortcuts", []))
	acquired_items = _name_array(data.get("acquired_items", []))
	equipped_weapon = StringName(str(data.get("equipped_weapon", "sword_broken_voice")))
	equipped_armor = StringName(str(data.get("equipped_armor", "mantle_veedor")))
	npc_states = data.get("npc_states", {}) as Dictionary
	world_flags = data.get("world_flags", {}) as Dictionary
	playtime = float(data.get("playtime", 0.0))
	stats = CharacterStats.new()
	stats.from_dict(data.get("stats", {}) as Dictionary)
	inventory = data.get("inventory", {}) as Dictionary
	weapon_levels = data.get("weapon_levels", {}) as Dictionary
	visited_rooms = _name_array(data.get("visited_rooms", []))
	quest_stages = data.get("quest_stages", {}) as Dictionary

	names_changed.emit(player_names)
	lost_names_changed.emit(has_lost_names, lost_names_position)
	checkpoint_changed.emit(checkpoint_id, checkpoint_position)
	equipment_changed.emit()
	stats_changed.emit()
	inventory_changed.emit()


func _string_array(values: Array[StringName]) -> Array[String]:
	var result: Array[String] = []
	for value in values:
		result.append(String(value))
	return result


func _name_array(values: Variant) -> Array[StringName]:
	var result: Array[StringName] = []
	if values is Array:
		for value in values:
			result.append(StringName(str(value)))
	return result


func _vector_from_data(values: Variant) -> Vector2:
	if values is Array and values.size() >= 2:
		return Vector2(float(values[0]), float(values[1]))
	return Vector2.ZERO
