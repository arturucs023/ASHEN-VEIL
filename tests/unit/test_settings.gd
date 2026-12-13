extends TestCase

const SettingsScript := preload("res://scripts/core/settings_manager.gd")


func test_key_remap_round_trip() -> void:
	var settings = SettingsScript.new()
	var event := InputEventKey.new()
	event.physical_keycode = KEY_F
	var data: Dictionary = settings._event_to_dict(event)
	var restored: InputEvent = settings._dict_to_event(data)
	assert_true(restored is InputEventKey)
	if restored is InputEventKey:
		assert_eq((restored as InputEventKey).physical_keycode, KEY_F)
	settings.free()


func test_joypad_button_remap_round_trip() -> void:
	var settings = SettingsScript.new()
	var event := InputEventJoypadButton.new()
	event.button_index = JOY_BUTTON_X
	var data: Dictionary = settings._event_to_dict(event)
	var restored: InputEvent = settings._dict_to_event(data)
	assert_true(restored is InputEventJoypadButton)
	if restored is InputEventJoypadButton:
		assert_eq((restored as InputEventJoypadButton).button_index, JOY_BUTTON_X)
	settings.free()
