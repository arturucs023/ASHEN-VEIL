extends SceneTree

## Development-only utility.
## Generates the initial keyboard + Xbox controller input map in project.godot.
## Run with:
##   godot --headless --path . --script res://tools/configure_input_map.gd

const DEADZONE := 0.25


func _initialize() -> void:
	_configure()
	ProjectSettings.save()
	print("Input map written to project.godot")
	quit(0)


func _configure() -> void:
	_action("move_left", [
		_key(KEY_A), _key(KEY_LEFT),
		_joy_button(JOY_BUTTON_DPAD_LEFT), _joy_axis(JOY_AXIS_LEFT_X, -1.0),
	])
	_action("move_right", [
		_key(KEY_D), _key(KEY_RIGHT),
		_joy_button(JOY_BUTTON_DPAD_RIGHT), _joy_axis(JOY_AXIS_LEFT_X, 1.0),
	])
	_action("move_up", [
		_key(KEY_W), _key(KEY_UP),
		_joy_button(JOY_BUTTON_DPAD_UP), _joy_axis(JOY_AXIS_LEFT_Y, -1.0),
	])
	_action("move_down", [
		_key(KEY_S), _key(KEY_DOWN),
		_joy_button(JOY_BUTTON_DPAD_DOWN), _joy_axis(JOY_AXIS_LEFT_Y, 1.0),
	])
	_action("jump", [
		_key(KEY_SPACE), _joy_button(JOY_BUTTON_A),
	])
	_action("dodge", [
		_key(KEY_SHIFT), _joy_button(JOY_BUTTON_B),
	])
	_action("light_attack", [
		_key(KEY_J), _mouse_button(MOUSE_BUTTON_LEFT), _joy_button(JOY_BUTTON_RIGHT_SHOULDER),
	])
	_action("heavy_attack", [
		_key(KEY_K), _mouse_button(MOUSE_BUTTON_RIGHT), _joy_axis(JOY_AXIS_TRIGGER_RIGHT, 1.0),
	])
	_action("block", [
		_key(KEY_L), _joy_button(JOY_BUTTON_LEFT_SHOULDER),
	])
	_action("parry", [
		_key(KEY_I), _joy_axis(JOY_AXIS_TRIGGER_LEFT, 1.0),
	])
	_action("interact", [
		_key(KEY_E), _joy_button(JOY_BUTTON_X),
	])
	_action("use_item", [
		_key(KEY_Q), _joy_button(JOY_BUTTON_Y),
	])
	_action("pause", [
		_key(KEY_ESCAPE), _joy_button(JOY_BUTTON_START),
	])
	_action("inventory", [
		_key(KEY_TAB), _joy_button(JOY_BUTTON_BACK),
	])
	_action("map", [
		_key(KEY_M), _joy_button(JOY_BUTTON_LEFT_STICK),
	])


func _action(action_name: StringName, events: Array[InputEvent]) -> void:
	ProjectSettings.set_setting("input/" + String(action_name), {
		"deadzone": DEADZONE,
		"events": events,
	})


func _key(physical_keycode: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = physical_keycode
	return event


func _mouse_button(button_index: MouseButton) -> InputEventMouseButton:
	var event := InputEventMouseButton.new()
	event.button_index = button_index
	return event


func _joy_button(button_index: JoyButton) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.button_index = button_index
	return event


func _joy_axis(axis: JoyAxis, axis_value: float) -> InputEventJoypadMotion:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = axis_value
	return event
