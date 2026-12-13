class_name InputBuffer
extends RefCounted

## Small time-window input buffer used for jump, dodge, attack and combo inputs.

var _windows: Dictionary = {}


func press(action: StringName, window: float) -> void:
	_windows[action] = maxf(float(_windows.get(action, 0.0)), window)


func update(delta: float) -> void:
	for action in _windows.keys():
		_windows[action] = maxf(float(_windows[action]) - delta, 0.0)


func is_buffered(action: StringName) -> bool:
	return float(_windows.get(action, 0.0)) > 0.0


func consume(action: StringName) -> bool:
	if not is_buffered(action):
		return false
	_windows[action] = 0.0
	return true


func clear() -> void:
	_windows.clear()
