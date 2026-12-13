extends VBoxContainer

## Reusable settings panel. Used by the pause menu and the main-menu overlay.

const REMAPPABLE_ACTIONS: Array[StringName] = [
	&"jump",
	&"dodge",
	&"light_attack",
	&"heavy_attack",
	&"block",
	&"parry",
	&"interact",
	&"use_item",
	&"pause",
	&"inventory",
	&"map",
]

var _listening_action: StringName = &""
var _listen_started_msec: int = 0
var _binding_labels: Dictionary = {}
var _remap_buttons: Dictionary = {}
var section: String = "all"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clip_contents = true
	add_theme_constant_override("separation", 4)
	_build()


func _build() -> void:
	if section == "all" or section == "settings":
		_build_settings_section()
	if section == "all" or section == "controls":
		_build_controls_section()


func _build_settings_section() -> void:
	_add_header("Audio")
	_add_volume_row("Master", "Master")
	_add_volume_row("Música", "Music")
	_add_volume_row("Efectos", "SFX")
	_add_volume_row("Ambiente", "Ambience")

	_add_header("Pantalla")
	_add_toggle("Pantalla completa", "fullscreen")

	_add_header("Accesibilidad")
	_add_toggle("Sacudida de cámara", "screen_shake")
	_add_toggle("Destellos", "flashes")
	_add_toggle("Texto grande", "large_text")


func _build_controls_section() -> void:
	_add_header("Controles")
	for action in REMAPPABLE_ACTIONS:
		_add_remap_row(action)


func _add_header(text: String) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", Color(0.82, 0.72, 0.48, 1.0))
	add_child(label)


func _add_volume_row(label_text: String, bus_name: String) -> void:
	var settings := get_node_or_null("/root/Settings")
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var label := Label.new()
	label.text = label_text
	label.custom_minimum_size = Vector2(78, 0)
	row.add_child(label)

	var slider := HSlider.new()
	slider.min_value = 0
	slider.max_value = 100
	slider.step = 1
	slider.custom_minimum_size = Vector2(120, 0)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var current := 0.8
	if settings != null:
		current = _bus_volume(settings, bus_name)
	slider.value = current * 100.0
	row.add_child(slider)

	var value_label := Label.new()
	value_label.custom_minimum_size = Vector2(36, 0)
	value_label.text = "%d" % int(slider.value)
	row.add_child(value_label)

	slider.value_changed.connect(_on_volume_changed.bind(bus_name, value_label))
	add_child(row)


func _add_toggle(label_text: String, setting: String) -> void:
	var settings := get_node_or_null("/root/Settings")
	var check := CheckButton.new()
	check.text = label_text
	check.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if settings != null:
		check.button_pressed = bool(settings.get(setting))
	check.toggled.connect(_on_toggle_changed.bind(setting))
	add_child(check)


func _add_remap_row(action: StringName) -> void:
	var settings := get_node_or_null("/root/Settings")
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var name_label := Label.new()
	name_label.text = _action_label(action)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(name_label)

	var binding := Label.new()
	binding.custom_minimum_size = Vector2(130, 0)
	binding.text = settings.binding_text(action) if settings != null else "—"
	row.add_child(binding)

	var button := Button.new()
	button.text = "Cambiar"
	button.custom_minimum_size = Vector2(72, 0)
	button.pressed.connect(_start_listening.bind(action))
	row.add_child(button)

	_binding_labels[action] = binding
	_remap_buttons[action] = button
	add_child(row)


func _on_volume_changed(value: float, bus_name: String, value_label: Label) -> void:
	var settings := get_node_or_null("/root/Settings")
	if settings != null:
		settings.set_volume(bus_name, value / 100.0)
	value_label.text = "%d" % int(value)


func _on_toggle_changed(value: bool, setting: String) -> void:
	var settings := get_node_or_null("/root/Settings")
	if settings != null:
		settings.set_toggle(setting, value)


func _start_listening(action: StringName) -> void:
	_listening_action = action
	_listen_started_msec = Time.get_ticks_msec()
	var button := _remap_buttons.get(action) as Button
	if button != null:
		button.text = "Pulsa tecla..."


func _unhandled_input(event: InputEvent) -> void:
	if _listening_action == &"":
		return
	if Time.get_ticks_msec() - _listen_started_msec < 150:
		return

	var captured: InputEvent
	if event is InputEventKey:
		var key := event as InputEventKey
		if not key.pressed or key.echo:
			return
		if key.physical_keycode == KEY_ESCAPE:
			_cancel_listening()
			return
		captured = key
	elif event is InputEventJoypadButton:
		var button := event as InputEventJoypadButton
		if not button.pressed:
			return
		captured = button
	elif event is InputEventJoypadMotion:
		var motion := event as InputEventJoypadMotion
		if absf(motion.axis_value) < 0.5:
			return
		captured = motion
	else:
		return

	var settings := get_node_or_null("/root/Settings")
	if settings != null:
		settings.set_remap(_listening_action, captured)
	get_viewport().set_input_as_handled()
	_cancel_listening()


func _cancel_listening() -> void:
	var action := _listening_action
	_listening_action = &""
	var button := _remap_buttons.get(action) as Button
	if button != null:
		button.text = "Cambiar"
	var settings := get_node_or_null("/root/Settings")
	var binding := _binding_labels.get(action) as Label
	if binding != null and settings != null:
		binding.text = settings.binding_text(action)


func _bus_volume(settings: Node, bus_name: String) -> float:
	match bus_name:
		"Master":
			return settings.master_volume
		"Music":
			return settings.music_volume
		"SFX":
			return settings.sfx_volume
		"Ambience":
			return settings.ambience_volume
	return 1.0


func _action_label(action: StringName) -> String:
	match action:
		&"jump":
			return "Saltar"
		&"dodge":
			return "Esquivar"
		&"light_attack":
			return "Ataque ligero"
		&"heavy_attack":
			return "Ataque pesado"
		&"block":
			return "Bloquear"
		&"parry":
			return "Parry"
		&"interact":
			return "Interactuar"
		&"use_item":
			return "Usar objeto"
		&"pause":
			return "Pausa"
		&"inventory":
			return "Inventario"
		&"map":
			return "Mapa"
	return String(action)
