extends Node

## Persistent user settings. Registered as an autoload named "Settings".
## Audio volumes, display mode, accessibility toggles and input remaps are
## stored outside save slots in user://settings.cfg.

signal changed

const SETTINGS_PATH := "user://settings.cfg"

var master_volume: float = 0.7
var music_volume: float = 0.5
var sfx_volume: float = 0.55
var ambience_volume: float = 0.4
var screen_shake: bool = true
var flashes: bool = true
var fullscreen: bool = false
var large_text: bool = false
var remaps: Dictionary = {}


func _ready() -> void:
	load_settings()
	apply_all()


func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return

	master_volume = float(config.get_value("audio", "master", master_volume))
	music_volume = float(config.get_value("audio", "music", music_volume))
	sfx_volume = float(config.get_value("audio", "sfx", sfx_volume))
	ambience_volume = float(config.get_value("audio", "ambience", ambience_volume))
	screen_shake = bool(config.get_value("accessibility", "screen_shake", screen_shake))
	flashes = bool(config.get_value("accessibility", "flashes", flashes))
	large_text = bool(config.get_value("accessibility", "large_text", large_text))
	fullscreen = bool(config.get_value("display", "fullscreen", fullscreen))
	remaps = config.get_value("input", "remaps", {}) as Dictionary


func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "master", master_volume)
	config.set_value("audio", "music", music_volume)
	config.set_value("audio", "sfx", sfx_volume)
	config.set_value("audio", "ambience", ambience_volume)
	config.set_value("accessibility", "screen_shake", screen_shake)
	config.set_value("accessibility", "flashes", flashes)
	config.set_value("accessibility", "large_text", large_text)
	config.set_value("display", "fullscreen", fullscreen)
	config.set_value("input", "remaps", remaps)
	config.save(SETTINGS_PATH)


func apply_all() -> void:
	apply_audio()
	apply_display()
	apply_remaps()


func apply_audio() -> void:
	var audio := get_node_or_null("/root/Audio")
	if audio == null:
		return
	audio.set_bus_volume("Master", master_volume)
	audio.set_bus_volume("Music", music_volume)
	audio.set_bus_volume("SFX", sfx_volume)
	audio.set_bus_volume("Ambience", ambience_volume)


func apply_display() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var window := get_window()
	if window == null:
		return
	window.mode = Window.MODE_FULLSCREEN if fullscreen else Window.MODE_WINDOWED


func apply_remaps() -> void:
	for action_key in remaps.keys():
		var action := StringName(str(action_key))
		var event_data := remaps[action_key] as Dictionary
		var event := _dict_to_event(event_data)
		if event == null or not InputMap.has_action(action):
			continue
		_remove_events_of_type(action, event)
		InputMap.action_add_event(action, event)


func set_volume(bus_name: String, value: float) -> void:
	match bus_name:
		"Master":
			master_volume = value
		"Music":
			music_volume = value
		"SFX":
			sfx_volume = value
		"Ambience":
			ambience_volume = value
	apply_audio()
	save_settings()
	changed.emit()


func set_toggle(setting: String, value: bool) -> void:
	match setting:
		"screen_shake":
			screen_shake = value
		"flashes":
			flashes = value
		"large_text":
			large_text = value
		"fullscreen":
			fullscreen = value
	apply_all()
	save_settings()
	changed.emit()


func set_remap(action: StringName, event: InputEvent) -> void:
	if event == null or not InputMap.has_action(action):
		return
	_remove_events_of_type(action, event)
	InputMap.action_add_event(action, event)
	remaps[String(action)] = _event_to_dict(event)
	save_settings()
	changed.emit()


func binding_text(action: StringName) -> String:
	var events := InputMap.action_get_events(action)
	if events.is_empty():
		return "—"
	var parts: Array[String] = []
	for event in events:
		parts.append(_event_text(event))
	return " / ".join(parts)


func _remove_events_of_type(action: StringName, new_event: InputEvent) -> void:
	for event in InputMap.action_get_events(action):
		if _same_device_type(event, new_event):
			InputMap.action_erase_event(action, event)


func _same_device_type(a: InputEvent, b: InputEvent) -> bool:
	if a is InputEventKey and b is InputEventKey:
		return true
	if a is InputEventJoypadButton and b is InputEventJoypadButton:
		return true
	if a is InputEventJoypadMotion and b is InputEventJoypadMotion:
		return (a as InputEventJoypadMotion).axis == (b as InputEventJoypadMotion).axis
	return false


func _event_to_dict(event: InputEvent) -> Dictionary:
	if event is InputEventKey:
		return {"type": "key", "code": (event as InputEventKey).physical_keycode}
	if event is InputEventJoypadButton:
		return {"type": "joy_button", "index": (event as InputEventJoypadButton).button_index}
	if event is InputEventJoypadMotion:
		var motion := event as InputEventJoypadMotion
		return {"type": "joy_motion", "axis": motion.axis, "value": signf(motion.axis_value)}
	return {}


func _dict_to_event(data: Dictionary) -> InputEvent:
	match str(data.get("type", "")):
		"key":
			var key := InputEventKey.new()
			key.physical_keycode = int(data.get("code", 0))
			return key
		"joy_button":
			var button := InputEventJoypadButton.new()
			button.button_index = int(data.get("index", 0))
			return button
		"joy_motion":
			var motion := InputEventJoypadMotion.new()
			motion.axis = int(data.get("axis", 0))
			motion.axis_value = float(data.get("value", 1.0))
			return motion
	return null


func _event_text(event: InputEvent) -> String:
	if event is InputEventKey:
		return OS.get_keycode_string((event as InputEventKey).physical_keycode)
	if event is InputEventJoypadButton:
		return "Btn %d" % (event as InputEventJoypadButton).button_index
	if event is InputEventJoypadMotion:
		return "Eje %d" % (event as InputEventJoypadMotion).axis
	return "?"
