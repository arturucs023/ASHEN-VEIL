extends CanvasLayer

## Final choice: restore the names or complete the extinction.

var _root: Control
var _choice_box: VBoxContainer
var _ending_label: Label
var _menu_button: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 45
	add_to_group("ending_ui")
	_build()
	_root.visible = false


func open() -> void:
	_root.visible = true
	_choice_box.visible = true
	_ending_label.visible = false
	_menu_button.visible = false
	get_tree().paused = true


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.01, 0.01, 0.015, 0.82)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(shade)

	var panel := Panel.new()
	panel.offset_left = 40
	panel.offset_top = 48
	panel.offset_right = 600
	panel.offset_bottom = 312
	_root.add_child(panel)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_bottom", 14)
	panel.add_child(margin)

	var main := VBoxContainer.new()
	main.add_theme_constant_override("separation", 10)
	margin.add_child(main)

	var title := Label.new()
	title.text = "LA CAMPANA HUECA"
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color(0.85, 0.76, 0.52, 1.0))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	main.add_child(title)

	var body := Label.new()
	body.text = "El Velo espera una decisión. No hay respuesta que no cueste algo."
	body.add_theme_font_size_override("font_size", 12)
	body.add_theme_color_override("font_color", Color(0.68, 0.64, 0.58, 1.0))
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	main.add_child(body)

	_choice_box = VBoxContainer.new()
	_choice_box.add_theme_constant_override("separation", 8)
	main.add_child(_choice_box)

	var restore := Button.new()
	restore.text = "Restaurar los Nombres"
	restore.custom_minimum_size = Vector2(0, 34)
	restore.pressed.connect(_choose.bind(&"restore"))
	_choice_box.add_child(restore)

	var extinguish := Button.new()
	extinguish.text = "Completar la extinción"
	extinguish.custom_minimum_size = Vector2(0, 34)
	extinguish.pressed.connect(_choose.bind(&"extinguish"))
	_choice_box.add_child(extinguish)

	var explore := Button.new()
	explore.text = "Seguir explorando"
	explore.custom_minimum_size = Vector2(0, 30)
	explore.pressed.connect(_close)
	_choice_box.add_child(explore)

	_ending_label = Label.new()
	_ending_label.visible = false
	_ending_label.add_theme_font_size_override("font_size", 13)
	_ending_label.add_theme_color_override("font_color", Color(0.82, 0.78, 0.68, 1.0))
	_ending_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ending_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	main.add_child(_ending_label)

	_menu_button = Button.new()
	_menu_button.visible = false
	_menu_button.text = "Volver al menú principal"
	_menu_button.custom_minimum_size = Vector2(0, 32)
	_menu_button.pressed.connect(_return_to_menu)
	main.add_child(_menu_button)


func _choose(ending: StringName) -> void:
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		game_state.set_world_flag(&"ending", String(ending))

	var save_manager := get_node_or_null("/root/SaveManager")
	if save_manager != null:
		save_manager.save_game(1)

	_choice_box.visible = false
	_ending_label.visible = true
	_menu_button.visible = true

	if ending == &"restore":
		_ending_label.text = (
			"La Campana vuelve a pronunciar.\n\n"
			+ "El Velo se retira de Vharn y los nombres regresan a las cosas.\n"
			+ "Pero el Veedor recuerda lo que hizo para romperla.\n\n"
			+ "Nadie sale intacto de un nombre restaurado."
		)
	else:
		_ending_label.text = (
			"El último nombre se apaga.\n\n"
			+ "La ceniza queda en silencio y el reino deja de doler.\n"
			+ "Nadie recordará al Veedor, ni siquiera el Veedor.\n\n"
			+ "La extinción también es una forma de descanso."
		)


func _close() -> void:
	_root.visible = false
	get_tree().paused = false


func _return_to_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")


func _exit_tree() -> void:
	if _root != null and _root.visible:
		get_tree().paused = false
