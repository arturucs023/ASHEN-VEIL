extends CanvasLayer

## Minimal pixel-friendly dialogue box. Pauses the game while open.
## Add this node to the "dialogue_ui" group; NPCs call start().

@onready var panel: Panel = $Panel
@onready var name_label: Label = $Panel/Margin/VBox/NameLabel
@onready var text_label: Label = $Panel/Margin/VBox/TextLabel
@onready var prompt_label: Label = $Panel/Margin/VBox/PromptLabel

var _lines: Array[String] = []
var _index: int = 0
var _opened_at_msec: int = 0
var _closed_at_msec: int = 0


func _ready() -> void:
	add_to_group("dialogue_ui")
	panel.visible = false
	_apply_text_scale()
	var settings := get_node_or_null("/root/Settings")
	if settings != null and settings.has_signal("changed"):
		settings.changed.connect(_apply_text_scale)


func can_interact() -> bool:
	return not panel.visible and Time.get_ticks_msec() >= _closed_at_msec + 250


func _apply_text_scale() -> void:
	var settings := get_node_or_null("/root/Settings")
	var large: bool = settings != null and bool(settings.large_text)
	text_label.add_theme_font_size_override("font_size", 16 if large else 13)


func is_open() -> bool:
	return panel.visible


func start(speaker: String, lines: Array[String]) -> void:
	if lines.is_empty():
		return
	_lines = lines
	_index = 0
	_opened_at_msec = Time.get_ticks_msec()
	name_label.text = speaker
	text_label.text = _lines[0]
	prompt_label.text = "E / A continuar"
	panel.visible = true
	get_tree().paused = true


func _unhandled_input(event: InputEvent) -> void:
	if not panel.visible:
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("jump"):
		if Time.get_ticks_msec() - _opened_at_msec < 120:
			return
		get_viewport().set_input_as_handled()
		_advance()


func _advance() -> void:
	_index += 1
	if _index >= _lines.size():
		_close()
	else:
		text_label.text = _lines[_index]


func _close() -> void:
	panel.visible = false
	_closed_at_msec = Time.get_ticks_msec()
	_lines.clear()
	get_tree().paused = false


func _exit_tree() -> void:
	if panel != null and panel.visible:
		get_tree().paused = false
