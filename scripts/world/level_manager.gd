class_name LevelManager
extends Node2D

## Builds and runs a region from the room graph in LevelLayout.
## Rooms are 40x22 screens connected only where the layout declares a connection.

@export var region_id: StringName = &"marchitas"

const TILE_SIZE := 16
const ROOM_WIDTH := 40
const ROOM_HEIGHT := 22
const MAP_WIDTH := LevelLayout.GRID_COLS * ROOM_WIDTH
const MAP_HEIGHT := LevelLayout.GRID_ROWS * ROOM_HEIGHT

const ENEMY_SCENE := preload("res://scenes/entities/enemies/enemy.tscn")
const PLAYER_SCENE := preload("res://scenes/entities/player/player.tscn")
const CHECKPOINT_SCENE := preload("res://scenes/world/checkpoint.tscn")
const NPC_SCENE := preload("res://scenes/world/npc.tscn")
const PICKUP_SCENE := preload("res://scenes/world/world_pickup.tscn")
const GATE_SCENE := preload("res://scenes/world/shortcut_gate.tscn")
const REGION_DOOR_SCENE := preload("res://scenes/world/region_door.tscn")
const INSCRIPTION_SCENE := preload("res://scenes/world/lore_inscription.tscn")
const ENDING_ALTAR_SCENE := preload("res://scenes/world/ending_altar.tscn")
const ENDING_UI_SCENE := preload("res://scenes/ui/ending_choice_ui.tscn")
const BOSS_ARENA_BACKGROUND := preload("res://assets/art/environment/bg_boss_arena.png")
const NAMES_MASK_SCENE := preload("res://scenes/world/names_mask.tscn")
const HUD_SCENE := preload("res://scenes/ui/hud.tscn")
const DIALOGUE_SCENE := preload("res://scenes/ui/dialogue_ui.tscn")
const DEATH_SCENE := preload("res://scenes/ui/death_overlay.tscn")
const PAUSE_SCENE := preload("res://scenes/ui/pause_menu.tscn")

const ENEMY_DATA := {
	&"peregrino": preload("res://resources/enemies/enemy_peregrino.tres"),
	&"cuervo": preload("res://resources/enemies/enemy_cuervo.tres"),
	&"coro_mudo": preload("res://resources/enemies/enemy_coro_mudo.tres"),
	&"abadesa": preload("res://resources/enemies/boss_abadesa.tres"),
	&"primer_veedor": preload("res://resources/enemies/boss_primer_veedor.tres"),
	&"sepulturero": preload("res://resources/enemies/boss_sepulturero.tres"),
	&"custodio": preload("res://resources/enemies/boss_custodio.tres"),
	&"madre_hueca": preload("res://resources/enemies/boss_madre_hueca.tres"),
	&"alcaide": preload("res://resources/enemies/boss_alcaide.tres"),
	&"reina": preload("res://resources/enemies/boss_reina.tres"),
}
const WEAPONS := {
	&"badajo": preload("res://resources/weapons/weapon_badajo.tres"),
}
const ARMORS := {
	&"ashen_mantle": preload("res://resources/items/armor_ashen_mantle.tres"),
}

var _map: Array[String] = []
var _rooms_by_id: Dictionary = {}
var _entity_container: Node2D
var _decor_container: Node2D
var _player: Player
var _hud: CanvasLayer
var _death_overlay: CanvasLayer
var _names_mask: NamesMask
var _boss: EnemyBase
var _current_room_id: StringName = &""
var _death_in_progress: bool = false
var _enemy_counter: int = 0
var _boss_music_active: bool = false
var _background_rect: TextureRect
var _midground_rect: TextureRect
var _fog_rect: ColorRect


func _ready() -> void:
	_index_rooms()
	_map = LevelMap.build(region_id)
	_create_background()
	_create_weather()
	_create_tilemap()
	_create_collision()
	_decor_container = Node2D.new()
	_decor_container.name = "Decorations"
	add_child(_decor_container)
	_spawn_decorations()
	_entity_container = Node2D.new()
	_entity_container.name = "Entities"
	add_child(_entity_container)
	_spawn_player()
	_spawn_world_entities()
	_create_ui()
	_configure_camera()
	_restore_lost_names_mask()
	_spawn_pending_ending_altar()

	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		game_state.set_playtime_tracking(true)
	GameServices.play_region_music(self, region_id)


func _process(_delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		return

	var col := int(floor(_player.global_position.x / float(ROOM_WIDTH * TILE_SIZE)))
	var row := int(floor(_player.global_position.y / float(ROOM_HEIGHT * TILE_SIZE)))
	var room := LevelLayout.get_room_at(region_id, col, row)
	if not room.is_empty():
		var room_id: StringName = room["id"]
		if room_id != _current_room_id:
			_current_room_id = room_id
			var game_state := get_node_or_null("/root/GameState")
			if game_state != null:
				game_state.current_room = room_id
				game_state.mark_room_visited(room_id)
			if _hud != null and _hud.has_method("set_room_name"):
				_hud.set_room_name(str(room["name"]))
			_apply_room_background(room)

	if _player.global_position.y > MAP_HEIGHT * TILE_SIZE + 64:
		var game_state := get_node_or_null("/root/GameState")
		_player.global_position = game_state.checkpoint_position if game_state != null else Vector2(72.0, 1024.0)
		_player.velocity = Vector2.ZERO

	_update_boss_music()


func _update_boss_music() -> void:
	var boss_near := false
	for node in get_tree().get_nodes_in_group("boss"):
		var boss := node as EnemyBase
		if boss == null or boss.state == EnemyBase.State.DEAD or boss.state == EnemyBase.State.PATROL:
			continue
		if boss.global_position.distance_to(_player.global_position) < 420.0:
			boss_near = true
			break

	if boss_near and not _boss_music_active:
		_boss_music_active = true
		GameServices.play_boss_music(self)
	elif not boss_near and _boss_music_active:
		_boss_music_active = false
		GameServices.stop_boss_music(self)


func _index_rooms() -> void:
	for room in LevelLayout.get_rooms(region_id):
		_rooms_by_id[room["id"]] = room


func _create_background() -> void:
	var theme := RegionArt.theme_for(region_id)
	var canvas := CanvasLayer.new()
	canvas.name = "BackgroundLayer"
	canvas.layer = -2
	add_child(canvas)

	var background := TextureRect.new()
	background.name = "Background"
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.texture = theme["background"] as Texture2D
	background.stretch_mode = TextureRect.STRETCH_SCALE
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(background)
	_background_rect = background

	var midground := TextureRect.new()
	midground.name = "Midground"
	midground.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	midground.texture = RegionArt.midground_for(region_id)
	midground.stretch_mode = TextureRect.STRETCH_SCALE
	midground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(midground)
	_midground_rect = midground

	var fog := ColorRect.new()
	fog.name = "Fog"
	fog.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fog.color = theme["fog"] as Color
	fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(fog)
	_fog_rect = fog


func _apply_room_background(room: Dictionary) -> void:
	if _background_rect == null:
		return
	var is_boss_room := _room_has_boss(room)
	_background_rect.texture = BOSS_ARENA_BACKGROUND if is_boss_room else RegionArt.background_for(region_id)
	if _midground_rect != null:
		_midground_rect.visible = not is_boss_room
	if _fog_rect != null:
		_fog_rect.color = Color(0.05, 0.03, 0.04, 0.25) if is_boss_room else RegionArt.theme_for(region_id)["fog"] as Color


func _room_has_boss(room: Dictionary) -> bool:
	for spawn in room.get("spawns", []) as Array:
		var spawn_data := spawn as Dictionary
		if spawn_data.get("type", &"") == &"boss":
			return true
	return false


func _create_weather() -> void:
	var theme := RegionArt.theme_for(region_id)
	var canvas := CanvasLayer.new()
	canvas.name = "WeatherLayer"
	canvas.layer = 5
	add_child(canvas)

	var particles := CPUParticles2D.new()
	particles.position = Vector2(320, 180)
	particles.amount = 110 if region_id == &"fortaleza" else 70
	particles.lifetime = 6.0
	particles.preprocess = 6.0
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	particles.emission_rect_extents = Vector2(340, 200)
	particles.direction = theme["particle_direction"] as Vector2
	particles.spread = 25.0
	particles.gravity = theme["particle_gravity"] as Vector2
	particles.initial_velocity_min = float(theme["particle_speed_min"])
	particles.initial_velocity_max = float(theme["particle_speed_max"])
	particles.scale_amount_min = 0.4
	particles.scale_amount_max = 1.4
	particles.color = theme["particle"] as Color
	particles.texture = RegionArt.PARTICLE_TEXTURE
	canvas.add_child(particles)


func _create_tilemap() -> void:
	var tile_set := TileSet.new()
	tile_set.tile_size = Vector2i(TILE_SIZE, TILE_SIZE)

	var source := TileSetAtlasSource.new()
	source.texture = RegionArt.tile_for(region_id)
	source.texture_region_size = Vector2i(TILE_SIZE, TILE_SIZE)
	source.create_tile(Vector2i.ZERO)
	tile_set.add_source(source, 0)

	var solids := TileMapLayer.new()
	solids.name = "Solids"
	solids.tile_set = tile_set
	add_child(solids)

	var platforms := TileMapLayer.new()
	platforms.name = "Platforms"
	platforms.tile_set = tile_set
	platforms.modulate = Color(0.78, 0.75, 0.68, 1.0)
	add_child(platforms)

	for y in range(MAP_HEIGHT):
		for x in range(MAP_WIDTH):
			var cell := _map[y][x]
			if cell == "#":
				solids.set_cell(Vector2i(x, y), 0, Vector2i.ZERO)
			elif cell == "=":
				platforms.set_cell(Vector2i(x, y), 0, Vector2i.ZERO)


func _create_collision() -> void:
	var body := StaticBody2D.new()
	body.name = "WorldCollision"
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)

	for y in range(MAP_HEIGHT):
		var x := 0
		while x < MAP_WIDTH:
			var cell := _map[y][x]
			if cell != "#" and cell != "=":
				x += 1
				continue

			var start := x
			while x < MAP_WIDTH and _map[y][x] == cell:
				x += 1
			var run := x - start

			var shape := RectangleShape2D.new()
			shape.size = Vector2(run * TILE_SIZE, TILE_SIZE)
			var collision := CollisionShape2D.new()
			collision.shape = shape
			collision.position = Vector2((start + run * 0.5) * TILE_SIZE, (y + 0.5) * TILE_SIZE)
			collision.one_way_collision = cell == "="
			body.add_child(collision)


func _spawn_decorations() -> void:
	var props := RegionArt.props_for(region_id)
	if props.is_empty():
		return

	var room_index := 0
	for room in LevelLayout.get_rooms(region_id):
		var origin := _room_origin(room)
		var x_positions: Array[int] = [4, 10, 16, 22, 28, 34]
		for i in range(x_positions.size()):
			if (room_index + i) % 2 != 0:
				continue
			var x: int = x_positions[i]
			var cell_x := origin.x + x
			var cell_y := origin.y + 19
			if cell_x < 0 or cell_x >= LevelMap.MAP_WIDTH or cell_y + 1 >= LevelMap.MAP_HEIGHT:
				continue
			if _map[cell_y][cell_x] == "#":
				continue
			var below := _map[cell_y + 1][cell_x]
			if below != "#" and below != "=":
				continue
			var texture := props[(room_index + i) % props.size()] as Texture2D
			if texture == null:
				continue
			var prop := Sprite2D.new()
			prop.texture = texture
			prop.position = Vector2(
				(cell_x + 0.5) * TILE_SIZE,
				(cell_y + 1) * TILE_SIZE - texture.get_height() * 0.5
			)
			prop.modulate = Color(1.0, 1.0, 1.0, 0.92)
			_decor_container.add_child(prop)
		room_index += 1


func _spawn_player() -> void:
	var entry := RegionLibrary.entry_for(region_id)
	var entry_room := _rooms_by_id.get(entry["room"], {}) as Dictionary
	if entry_room.is_empty():
		var all_rooms := LevelLayout.get_rooms(region_id)
		if not all_rooms.is_empty():
			entry_room = all_rooms[0] as Dictionary
	var entry_position := _cell_to_world(entry_room, _cell_from_array(entry["cell"]))
	var start_position := entry_position

	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		if game_state.pending_entry == region_id:
			game_state.set_checkpoint(&"entry", entry_position, entry_room.get("id", &"umbral"))
			game_state.pending_entry = &""
			start_position = entry_position
		elif game_state.current_region == region_id and _rooms_by_id.has(game_state.checkpoint_room):
			start_position = game_state.checkpoint_position
		else:
			game_state.set_checkpoint(&"entry", entry_position, entry_room.get("id", &"umbral"))
			start_position = entry_position
		game_state.current_region = region_id

	if start_position == Vector2.ZERO:
		start_position = entry_position

	_player = PLAYER_SCENE.instantiate() as Player
	_player.global_position = start_position
	_player.died.connect(_on_player_died)
	_entity_container.add_child(_player)


func _spawn_world_entities() -> void:
	for room in LevelLayout.get_rooms(region_id):
		var origin_room := room as Dictionary
		for spawn in origin_room.get("spawns", []) as Array:
			var spawn_data := spawn as Dictionary
			var spawn_type: StringName = spawn_data.get("type", &"")
			if spawn_type == &"player":
				continue
			var position := _cell_to_world(origin_room, _cell_from_array(spawn_data.get("cell", [0, 0])))
			match spawn_type:
				&"enemy":
					_spawn_enemy(spawn_data, position, false)
				&"boss":
					_spawn_enemy(spawn_data, position, true)
				&"checkpoint":
					_spawn_checkpoint(spawn_data, position, origin_room)
				&"npc":
					_spawn_npc(spawn_data, position)
				&"weapon":
					_spawn_pickup(spawn_data, position, true)
				&"armor":
					_spawn_pickup(spawn_data, position, false)
				&"material":
					_spawn_item_pickup(spawn_data, position, true)
				&"consumable":
					_spawn_item_pickup(spawn_data, position, false)
				&"shortcut":
					_spawn_shortcut(spawn_data, position)
				&"region_door":
					_spawn_region_door(spawn_data, position)
				&"inscription":
					_spawn_inscription(spawn_data, position)


func _spawn_enemy(spawn_data: Dictionary, position: Vector2, is_boss: bool) -> void:
	var enemy_id: StringName = spawn_data.get("enemy", &"peregrino")
	var data := ENEMY_DATA.get(enemy_id) as EnemyData
	if data == null:
		return

	var game_state := get_node_or_null("/root/GameState")
	if is_boss and game_state != null and game_state.is_boss_defeated(data.id):
		return

	var enemy := ENEMY_SCENE.instantiate() as EnemyBase
	enemy.data = data
	enemy.is_boss = is_boss
	enemy.global_position = position
	enemy.name = "Boss_%s" % String(data.id) if is_boss else "Enemy_%s_%d" % [String(data.id), _enemy_counter]
	_enemy_counter += 1
	_entity_container.add_child(enemy)

	if is_boss:
		_boss = enemy
		enemy.died.connect(_on_boss_died)


func _spawn_checkpoint(spawn_data: Dictionary, position: Vector2, room: Dictionary) -> void:
	var checkpoint := CHECKPOINT_SCENE.instantiate() as Checkpoint
	checkpoint.checkpoint_id = spawn_data.get("id", &"checkpoint")
	checkpoint.room_id = room["id"]
	checkpoint.global_position = position
	_entity_container.add_child(checkpoint)


func _spawn_npc(spawn_data: Dictionary, position: Vector2) -> void:
	var npc := NPC_SCENE.instantiate() as NPC
	var npc_id: StringName = spawn_data.get("npc", &"npc")
	npc.npc_id = npc_id
	npc.npc_name = NPCLibrary.display_name(npc_id)
	npc.sprite_tint = NPCLibrary.tint_for(npc_id)
	npc.global_position = position
	_entity_container.add_child(npc)


func _spawn_pickup(spawn_data: Dictionary, position: Vector2, is_weapon: bool) -> void:
	var item_id: StringName = spawn_data.get("item", &"")
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null and game_state.has_item(item_id):
		return

	var pickup := PICKUP_SCENE.instantiate() as WorldPickup
	pickup.item_id = item_id
	pickup.global_position = position
	if is_weapon:
		var weapon := WEAPONS.get(item_id) as WeaponData
		if weapon == null:
			return
		pickup.weapon = weapon
		pickup.item_name = weapon.display_name
	else:
		var armor := ARMORS.get(item_id) as ArmorData
		if armor == null:
			return
		pickup.armor = armor
		pickup.item_name = armor.display_name
	_entity_container.add_child(pickup)


func _spawn_item_pickup(spawn_data: Dictionary, position: Vector2, is_material: bool) -> void:
	var item_id: StringName = spawn_data.get("item", &"")
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null and game_state.has_item(item_id):
		return

	var pickup := PICKUP_SCENE.instantiate() as WorldPickup
	pickup.item_id = item_id
	pickup.global_position = position
	if is_material:
		var material := ItemLibrary.material(item_id)
		if material == null:
			return
		pickup.material_data = material
		pickup.item_name = material.display_name
	else:
		var consumable := ItemLibrary.consumable(item_id)
		if consumable == null:
			return
		pickup.consumable = consumable
		pickup.item_name = consumable.display_name
	_entity_container.add_child(pickup)


func _spawn_shortcut(spawn_data: Dictionary, position: Vector2) -> void:
	var gate := GATE_SCENE.instantiate() as ShortcutGate
	gate.shortcut_id = spawn_data.get("id", &"shortcut")
	gate.global_position = position
	_entity_container.add_child(gate)


func _spawn_region_door(spawn_data: Dictionary, position: Vector2) -> void:
	var door := REGION_DOOR_SCENE.instantiate() as RegionDoor
	door.target_region = spawn_data.get("target", &"hub")
	door.door_label = spawn_data.get("label", RegionLibrary.name_for(door.target_region))
	door.global_position = position
	_entity_container.add_child(door)


func _spawn_inscription(spawn_data: Dictionary, position: Vector2) -> void:
	var inscription := INSCRIPTION_SCENE.instantiate() as LoreInscription
	inscription.inscription_id = spawn_data.get("inscription", &"capilla_01")
	inscription.global_position = position
	_entity_container.add_child(inscription)


func _create_ui() -> void:
	_hud = HUD_SCENE.instantiate() as CanvasLayer
	add_child(_hud)

	var dialogue := DIALOGUE_SCENE.instantiate()
	add_child(dialogue)

	var pause := PAUSE_SCENE.instantiate()
	add_child(pause)

	var ending_ui := ENDING_UI_SCENE.instantiate()
	add_child(ending_ui)

	_death_overlay = DEATH_SCENE.instantiate() as CanvasLayer
	add_child(_death_overlay)


func _configure_camera() -> void:
	var camera := _player.get_node_or_null("Camera2D") as Camera2D
	if camera == null:
		return
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = MAP_WIDTH * TILE_SIZE
	camera.limit_bottom = MAP_HEIGHT * TILE_SIZE
	camera.limit_smoothed = true


func _on_player_died() -> void:
	if _death_in_progress:
		return
	_death_in_progress = true

	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		game_state.drop_names_on_death(_player.global_position)
		_spawn_names_mask(game_state.lost_names_position)

	_death_overlay.show_death()
	GameServices.play_sfx(self, &"death")
	await get_tree().create_timer(1.8).timeout
	_death_overlay.hide_death()

	var respawn_position := Vector2(72.0, 1024.0)
	if game_state != null:
		respawn_position = game_state.checkpoint_position
	_player.respawn(respawn_position)
	get_tree().call_group("enemy", "reset")
	_death_in_progress = false


func _spawn_names_mask(position: Vector2) -> void:
	if _names_mask != null and is_instance_valid(_names_mask):
		_names_mask.queue_free()
	_names_mask = NAMES_MASK_SCENE.instantiate() as NamesMask
	_names_mask.global_position = position
	_entity_container.add_child(_names_mask)


func _restore_lost_names_mask() -> void:
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null and game_state.has_lost_names and game_state.lost_names_region == region_id:
		_spawn_names_mask(game_state.lost_names_position)


func _on_boss_died(boss: EnemyBase) -> void:
	var boss_name := boss.data.display_name.to_upper() if boss.data != null else "JEFE"
	if boss.data != null and boss.data.id == &"sepulturero":
		if _hud != null and _hud.has_method("show_victory"):
			_hud.show_victory("EL SEPULTURERO HA CAÍDO\n\nVertical slice completada")
	elif boss.data != null and boss.data.id == &"primer_veedor":
		_spawn_ending_altar(boss.global_position)
		if _hud != null and _hud.has_method("show_victory"):
			_hud.show_victory("EL PRIMER VEEDOR HA CAÍDO\n\nLa Campana Hueca aguarda.")
	else:
		if _hud != null and _hud.has_method("show_victory"):
			_hud.show_victory("%s HA CAÍDO" % boss_name)
			await get_tree().create_timer(3.0).timeout
			if _hud != null and _hud.has_method("hide_victory"):
				_hud.hide_victory()

	var save_manager := get_node_or_null("/root/SaveManager")
	if save_manager != null:
		save_manager.save_game(1)


func _spawn_ending_altar(position: Vector2) -> void:
	if get_tree().get_first_node_in_group("ending_altar") != null:
		return
	var altar := ENDING_ALTAR_SCENE.instantiate() as EndingAltar
	altar.global_position = position
	_entity_container.add_child(altar)


func _spawn_pending_ending_altar() -> void:
	if region_id != &"santuario":
		return
	var game_state := get_node_or_null("/root/GameState")
	if game_state == null or not game_state.is_boss_defeated(&"primer_veedor"):
		return
	if str(game_state.get_world_flag(&"ending", "")) != "":
		return
	var room := _rooms_by_id.get(&"santuario_interior", {}) as Dictionary
	if not room.is_empty():
		_spawn_ending_altar(_cell_to_world(room, Vector2i(20, 19)))


func _room_origin(room: Dictionary) -> Vector2i:
	return Vector2i(int(room["col"]) * ROOM_WIDTH, int(room["row"]) * ROOM_HEIGHT)


func _cell_to_world(room: Dictionary, cell: Vector2i) -> Vector2:
	var origin := _room_origin(room)
	return Vector2(
		(origin.x + cell.x + 0.5) * TILE_SIZE,
		(origin.y + cell.y + 1) * TILE_SIZE
	)


func _cell_from_array(values: Variant) -> Vector2i:
	if values is Array and values.size() >= 2:
		return Vector2i(int(values[0]), int(values[1]))
	return Vector2i.ZERO


func _read_position(values: Variant) -> Vector2:
	if values is Array and values.size() >= 2:
		return Vector2(float(values[0]), float(values[1]))
	return Vector2.ZERO
