extends CanvasLayer

## Functional pause menu for the slice: inventory, equipment, attributes,
## journal, map, settings and system actions.

const SETTINGS_SCENE := preload("res://scenes/ui/settings_panel.tscn")

const ATTRIBUTES := [
	{"id": &"vitality", "label": "Vitalidad"},
	{"id": &"endurance", "label": "Resistencia"},
	{"id": &"strength", "label": "Fuerza"},
	{"id": &"dexterity", "label": "Destreza"},
	{"id": &"faith", "label": "Fe"},
	{"id": &"arcane", "label": "Arcano"},
]

var _root: Control
var _content: VBoxContainer
var _status: Label
var _tab_buttons: Dictionary = {}
var _active_tab: StringName = &"inventory"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 25
	_build_ui()
	_root.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause"):
		return

	var dialogue := get_tree().get_first_node_in_group("dialogue_ui")
	if dialogue != null and dialogue.has_method("is_open") and dialogue.is_open():
		return

	if _root.visible:
		_close()
	else:
		_open()
	get_viewport().set_input_as_handled()


func _open() -> void:
	_root.visible = true
	get_tree().paused = true
	_refresh()


func _close() -> void:
	_root.visible = false
	get_tree().paused = false


func _build_ui() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.01, 0.01, 0.015, 0.72)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(shade)

	var panel := Panel.new()
	panel.offset_left = 16
	panel.offset_top = 12
	panel.offset_right = 624
	panel.offset_bottom = 348
	_root.add_child(panel)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 8)
	panel.add_child(margin)

	var main := VBoxContainer.new()
	main.add_theme_constant_override("separation", 6)
	margin.add_child(main)

	var title := Label.new()
	title.text = "PAUSA"
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(0.82, 0.76, 0.62, 1.0))
	main.add_child(title)

	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 4)
	main.add_child(tabs)

	for entry in [
		{"id": &"inventory", "label": "Inventario"},
		{"id": &"equipment", "label": "Equipo"},
		{"id": &"attributes", "label": "Atributos"},
		{"id": &"journal", "label": "Diario"},
		{"id": &"map", "label": "Mapa"},
		{"id": &"settings", "label": "Ajustes"},
		{"id": &"controls", "label": "Controles"},
		{"id": &"system", "label": "Sistema"},
	]:
		var button := Button.new()
		button.text = entry["label"]
		button.custom_minimum_size = Vector2(0, 24)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 11)
		button.pressed.connect(_set_tab.bind(entry["id"]))
		tabs.add_child(button)
		_tab_buttons[entry["id"]] = button

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.clip_contents = true
	main.add_child(scroll)

	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 4)
	scroll.add_child(_content)

	_status = Label.new()
	_status.add_theme_font_size_override("font_size", 10)
	_status.add_theme_color_override("font_color", Color(0.62, 0.58, 0.5, 1.0))
	main.add_child(_status)


func _set_tab(tab: StringName) -> void:
	_active_tab = tab
	_refresh()


func _refresh() -> void:
	if _content == null:
		return
	_clear_content()
	_status.text = ""

	for tab_id in _tab_buttons.keys():
		var button := _tab_buttons[tab_id] as Button
		button.modulate = Color(1.0, 0.85, 0.5, 1.0) if tab_id == _active_tab else Color.WHITE

	match _active_tab:
		&"inventory":
			_build_inventory()
		&"equipment":
			_build_equipment()
		&"attributes":
			_build_attributes()
		&"journal":
			_build_journal()
		&"map":
			_build_map()
		&"settings":
			_build_settings()
		&"controls":
			_build_controls()
		&"system":
			_build_system()


func _build_inventory() -> void:
	var game_state := get_node_or_null("/root/GameState")
	var player := get_tree().get_first_node_in_group("player") as Player
	if game_state == null:
		_add_label("GameState no disponible.", 12, Color(0.8, 0.3, 0.3, 1.0))
		return

	_add_label("Objetos", 14, Color(0.8, 0.74, 0.62, 1.0))
	var inventory: Dictionary = game_state.inventory
	if inventory.is_empty():
		_add_label("No hay objetos.", 11, Color(0.55, 0.52, 0.48, 1.0))
		return

	for key in inventory.keys():
		var item_id := StringName(str(key))
		var count := int(inventory[key])
		var row := HBoxContainer.new()
		var name_label := Label.new()
		name_label.text = "%s  ×%d" % [ItemLibrary.display_name(item_id), count]
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_label)

		var action := Button.new()
		if ItemLibrary.weapon(item_id) != null:
			action.text = "Equipar"
			action.pressed.connect(_equip_weapon.bind(item_id))
		elif ItemLibrary.armor(item_id) != null:
			action.text = "Equipar"
			action.pressed.connect(_equip_armor.bind(item_id))
		elif ItemLibrary.consumable(item_id) != null:
			action.text = "Usar"
			action.pressed.connect(_use_consumable.bind(item_id))
			action.disabled = player == null
		else:
			action.text = "Material"
			action.disabled = true

		row.add_child(action)
		_content.add_child(row)


func _build_equipment() -> void:
	var game_state := get_node_or_null("/root/GameState")
	var player := get_tree().get_first_node_in_group("player") as Player
	if game_state == null or player == null:
		_add_label("Jugador o estado no disponible.", 12, Color(0.8, 0.3, 0.3, 1.0))
		return

	_add_label("Equipamiento actual", 14, Color(0.8, 0.74, 0.62, 1.0))
	_add_label("Arma: %s" % player.get_weapon_name())
	_add_label("Armadura: %s" % player.get_armor_name())
	_add_label("Carga: %.1f / %.1f  (%.0f%%)" % [
		player.get_equipment_weight(),
		player.get_max_equip_load(),
		player.get_equip_load_ratio() * 100.0,
	])

	var weapon_id := player.get_weapon_id()
	_add_label("Refuerzo del arma: +%d" % game_state.weapon_level(weapon_id))
	var upgrade := _add_button("Reforzar arma (1 Fragmento de Nombre)", _upgrade_weapon)
	upgrade.disabled = game_state.item_count(&"name_shard") <= 0 or weapon_id.is_empty()

	_add_label("")
	_add_label("Armas poseídas", 13, Color(0.8, 0.74, 0.62, 1.0))
	for id in ItemLibrary.WEAPONS.keys():
		if not game_state.has_item(id) and game_state.equipped_weapon != id:
			continue
		var weapon := ItemLibrary.weapon(id)
		if weapon == null:
			continue
		var row := HBoxContainer.new()
		var label := Label.new()
		label.text = weapon.display_name
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(label)
		var button := Button.new()
		button.text = "Equipado" if id == weapon_id else "Equipar"
		button.disabled = id == weapon_id
		button.pressed.connect(_equip_weapon.bind(id))
		row.add_child(button)
		_content.add_child(row)

	_add_label("")
	_add_label("Armaduras poseídas", 13, Color(0.8, 0.74, 0.62, 1.0))
	for id in ItemLibrary.ARMORS.keys():
		if not game_state.has_item(id) and game_state.equipped_armor != id:
			continue
		var armor := ItemLibrary.armor(id)
		if armor == null:
			continue
		var row := HBoxContainer.new()
		var label := Label.new()
		label.text = armor.display_name
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(label)
		var button := Button.new()
		button.text = "Equipada" if id == player.get_armor_id() else "Equipar"
		button.disabled = id == player.get_armor_id()
		button.pressed.connect(_equip_armor.bind(id))
		row.add_child(button)
		_content.add_child(row)


func _build_attributes() -> void:
	var game_state := get_node_or_null("/root/GameState")
	var player := get_tree().get_first_node_in_group("player") as Player
	if game_state == null:
		_add_label("GameState no disponible.", 12, Color(0.8, 0.3, 0.3, 1.0))
		return

	var stats := game_state.stats as CharacterStats
	_add_label("Nivel %d     Nombres %d" % [stats.level, game_state.player_names], 14, Color(0.8, 0.74, 0.62, 1.0))
	_add_label("Coste del siguiente nivel: %d Nombres" % stats.level_cost())

	var near_checkpoint := _near_checkpoint()
	if not near_checkpoint:
		_add_label("Descansa en una Campana de Descanso para subir de nivel.", 10, Color(0.7, 0.45, 0.35, 1.0))

	for attribute in ATTRIBUTES:
		var row := HBoxContainer.new()
		var label := Label.new()
		label.text = "%s   %d" % [attribute["label"], stats.attribute_value(attribute["id"])]
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(label)
		var button := Button.new()
		button.text = "+"
		button.custom_minimum_size = Vector2(36, 22)
		button.disabled = not near_checkpoint or game_state.player_names < stats.level_cost()
		button.pressed.connect(_upgrade_attribute.bind(attribute["id"]))
		row.add_child(button)
		_content.add_child(row)

	_add_label("")
	_add_label("Vida %d  ·  Resistencia %.0f  ·  Carga %.1f" % [
		stats.max_health(), stats.max_stamina(), stats.max_equip_load()
	], 11, Color(0.65, 0.62, 0.56, 1.0))
	if player != null:
		_add_label("Carga actual: %.0f%%" % (player.get_equip_load_ratio() * 100.0), 11, Color(0.65, 0.62, 0.56, 1.0))


func _build_journal() -> void:
	var game_state := get_node_or_null("/root/GameState")
	if game_state == null:
		_add_label("GameState no disponible.", 12, Color(0.8, 0.3, 0.3, 1.0))
		return

	_add_label("Diario de Nombres", 14, Color(0.8, 0.74, 0.62, 1.0))
	var has_entries := false
	for quest_id in QuestLibrary.QUESTS.keys():
		var stage: int = game_state.quest_stage(quest_id)
		if stage < 0:
			continue
		has_entries = true
		_add_label(QuestLibrary.title(quest_id), 13, Color(0.82, 0.72, 0.45, 1.0))
		_add_label(QuestLibrary.stage_text(quest_id, stage), 11, Color(0.7, 0.67, 0.6, 1.0))
		_add_label("")

	if not has_entries:
		_add_label("No hay encargos activos. Habla con los NPCs.", 11, Color(0.55, 0.52, 0.48, 1.0))

	if game_state.has_lost_names:
		_add_label("Nombres perdidos: %d" % game_state.lost_names, 11, Color(0.7, 0.3, 0.25, 1.0))
		_add_label("Recupera la Máscara de Ceniza donde moriste.", 10, Color(0.55, 0.45, 0.4, 1.0))


func _build_map() -> void:
	var map := MapView.new()
	map.custom_minimum_size = Vector2(560, 210)
	_content.add_child(map)
	var game_state := get_node_or_null("/root/GameState")
	var current: StringName = game_state.current_room if game_state != null else &""
	var region_id: StringName = game_state.current_region if game_state != null else RegionLibrary.DEFAULT_REGION
	var room := LevelLayout.get_room(region_id, current)
	if not room.is_empty():
		_add_label("Sala actual: %s" % room["name"], 11, Color(0.7, 0.66, 0.58, 1.0))


func _build_settings() -> void:
	var panel := SETTINGS_SCENE.instantiate()
	panel.section = "settings"
	_content.add_child(panel)


func _build_controls() -> void:
	var panel := SETTINGS_SCENE.instantiate()
	panel.section = "controls"
	_content.add_child(panel)


func _build_system() -> void:
	_add_button("Guardar partida", _save_game)
	_add_button("Volver al menú principal", _return_to_menu)
	_add_button("Cerrar", _close)


func _equip_weapon(item_id: StringName) -> void:
	var player := get_tree().get_first_node_in_group("player") as Player
	var game_state := get_node_or_null("/root/GameState")
	var weapon := ItemLibrary.weapon(item_id)
	if player == null or game_state == null or weapon == null:
		return
	player.equip_weapon(weapon)
	game_state.set_equipped_weapon(item_id)
	_set_status("Equipaste %s." % weapon.display_name)
	_refresh()


func _equip_armor(item_id: StringName) -> void:
	var player := get_tree().get_first_node_in_group("player") as Player
	var game_state := get_node_or_null("/root/GameState")
	var armor := ItemLibrary.armor(item_id)
	if player == null or game_state == null or armor == null:
		return
	player.equip_armor(armor)
	game_state.set_equipped_armor(item_id)
	_set_status("Equipaste %s." % armor.display_name)
	_refresh()


func _use_consumable(item_id: StringName) -> void:
	var player := get_tree().get_first_node_in_group("player") as Player
	var game_state := get_node_or_null("/root/GameState")
	var consumable := ItemLibrary.consumable(item_id)
	if player == null or game_state == null or consumable == null:
		return
	if player.health.current_health >= player.health.max_health:
		_set_status("La vida ya está al máximo.")
		return
	if game_state.remove_item(item_id, 1):
		player.health.heal(consumable.heal_amount)
		_set_status("Usaste %s." % consumable.display_name)
		_refresh()


func _upgrade_weapon() -> void:
	var player := get_tree().get_first_node_in_group("player") as Player
	var game_state := get_node_or_null("/root/GameState")
	if player == null or game_state == null:
		return
	var weapon_id := player.get_weapon_id()
	if game_state.upgrade_weapon(weapon_id):
		_set_status("Arma reforzada.")
		_refresh()
	else:
		_set_status("No tienes Fragmentos de Nombre.")


func _upgrade_attribute(attribute: StringName) -> void:
	var game_state := get_node_or_null("/root/GameState")
	if game_state == null:
		return
	if game_state.upgrade_attribute(attribute):
		_set_status("Atributo mejorado.")
		_refresh()
	else:
		_set_status("No tienes Nombres suficientes.")


func _save_game() -> void:
	var save_manager := get_node_or_null("/root/SaveManager")
	if save_manager != null and save_manager.save_game(1):
		_set_status("Partida guardada.")
	else:
		_set_status("No se pudo guardar.")


func _return_to_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")


func _near_checkpoint() -> bool:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return false
	for checkpoint in get_tree().get_nodes_in_group("checkpoint"):
		var checkpoint_2d := checkpoint as Node2D
		if checkpoint_2d != null and checkpoint_2d.global_position.distance_to(player.global_position) < 96.0:
			return true
	return false


func _clear_content() -> void:
	for child in _content.get_children():
		_content.remove_child(child)
		child.queue_free()


func _add_label(text: String, font_size: int = 12, color: Color = Color(0.78, 0.74, 0.66, 1.0)) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	_content.add_child(label)
	return label


func _add_button(text: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.pressed.connect(callback)
	_content.add_child(button)
	return button


func _set_status(text: String) -> void:
	_status.text = text


func _exit_tree() -> void:
	if _root != null and _root.visible:
		get_tree().paused = false
