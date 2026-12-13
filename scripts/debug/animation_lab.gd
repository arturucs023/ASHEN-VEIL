extends Node2D

## Animation Lab: inspect every gameplay clip for the player, enemies and the
## Sepulturero. Play/pause/step, change speed, and show pivot, alignment and
## hitbox guides that follow the animation events.
## Run the scene directly:
##   godot --path . res://scenes/debug/animation_lab.tscn

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var animator: CharacterAnimator = $CharacterAnimator
@onready var pivot_marker: Node2D = $PivotMarker

var _sets: Array[AnimationSet] = []
var _requirements: Array[Array] = []
var _guides: Array[Dictionary] = []
var _current_clips: Array[StringName] = []

var _character_select: OptionButton
var _animation_select: OptionButton
var _speed_slider: HSlider
var _missing_label: Label
var _status_label: Label
var _event_label: Label
var _pivot_check: CheckBox


func _ready() -> void:
	_sets = [
		AnimClipLibrary.player(),
		AnimClipLibrary.peregrino(),
		AnimClipLibrary.cuervo(),
		AnimClipLibrary.sepulturero(),
	]
	_requirements = [
		AnimClipLibrary.REQUIRED_PLAYER,
		AnimClipLibrary.REQUIRED_ENEMY,
		AnimClipLibrary.REQUIRED_ENEMY,
		AnimClipLibrary.REQUIRED_BOSS,
	]
	_guides = [
		{"hitbox": Rect2(Vector2(22, -22), Vector2(30, 22)), "hurtbox": Rect2(Vector2(-8, -40), Vector2(16, 40))},
		{"hitbox": Rect2(Vector2(24, -22), Vector2(34, 26)), "hurtbox": Rect2(Vector2(-9, -40), Vector2(18, 40))},
		{"hitbox": Rect2(Vector2(8, -10), Vector2(24, 18)), "hurtbox": Rect2(Vector2(-8, -10), Vector2(16, 12))},
		{"hitbox": Rect2(Vector2(24, -18), Vector2(38, 30)), "hurtbox": Rect2(Vector2(-12, -44), Vector2(24, 44))},
	]
	_build_ui()
	animator.animation_started.connect(_on_animation_started)
	animator.animation_missing.connect(_on_animation_missing)
	animator.frame_changed.connect(_on_frame_changed)
	animator.animation_event.connect(_on_animation_event)
	_select_character(0)


func _build_ui() -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = 10
	add_child(canvas)

	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(root)

	var panel := Panel.new()
	panel.offset_left = 8
	panel.offset_top = 8
	panel.offset_right = 360
	panel.offset_bottom = 268
	root.add_child(panel)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	panel.add_child(margin)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 5)
	margin.add_child(box)

	var title := Label.new()
	title.text = "ANIMATION LAB"
	title.add_theme_font_size_override("font_size", 16)
	box.add_child(title)

	_character_select = OptionButton.new()
	for entry in ["Veedor (jugador)", "Peregrino sin Nombre", "Cuervo de Ceniza", "Sepulturero (jefe)"]:
		_character_select.add_item(entry)
	_character_select.item_selected.connect(_select_character)
	box.add_child(_character_select)

	_animation_select = OptionButton.new()
	_animation_select.item_selected.connect(_select_animation)
	box.add_child(_animation_select)

	var buttons := HBoxContainer.new()
	box.add_child(buttons)
	for entry in [["Play", _play], ["Pause", _pause], ["◀", _previous], ["▶", _next]]:
		var button := Button.new()
		button.text = entry[0]
		button.pressed.connect(entry[1])
		buttons.add_child(button)

	var speed_row := HBoxContainer.new()
	box.add_child(speed_row)
	var speed_label := Label.new()
	speed_label.text = "Velocidad"
	speed_row.add_child(speed_label)
	_speed_slider = HSlider.new()
	_speed_slider.min_value = 0.1
	_speed_slider.max_value = 3.0
	_speed_slider.step = 0.1
	_speed_slider.value = 1.0
	_speed_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_speed_slider.value_changed.connect(_on_speed_changed)
	speed_row.add_child(_speed_slider)

	_pivot_check = CheckBox.new()
	_pivot_check.text = "Mostrar pivote / hitbox / alineación"
	_pivot_check.button_pressed = true
	_pivot_check.toggled.connect(_on_pivot_toggled)
	box.add_child(_pivot_check)

	_missing_label = Label.new()
	_missing_label.add_theme_font_size_override("font_size", 10)
	_missing_label.add_theme_color_override("font_color", Color(0.8, 0.45, 0.35, 1.0))
	_missing_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_missing_label)

	_status_label = Label.new()
	_status_label.add_theme_font_size_override("font_size", 10)
	box.add_child(_status_label)

	_event_label = Label.new()
	_event_label.add_theme_font_size_override("font_size", 10)
	_event_label.add_theme_color_override("font_color", Color(1.0, 0.75, 0.35, 1.0))
	box.add_child(_event_label)


func _select_character(index: int) -> void:
	_character_select.select(index)
	animator.set_animation_set(_sets[index])
	_current_clips = animator.available_ids()

	_animation_select.clear()
	for clip_id in _current_clips:
		_animation_select.add_item(String(clip_id))

	var missing: Array[StringName] = animator.missing_ids(_requirements[index])
	_missing_label.text = "Faltan frames: " + (", ".join(missing.map(func(value): return String(value))) if not missing.is_empty() else "ninguno")
	var guide: Dictionary = _guides[index]
	if pivot_marker.has_method("configure"):
		pivot_marker.call("configure", guide["hitbox"], guide["hurtbox"])
	if not _current_clips.is_empty():
		_animation_select.select(0)
		animator.play(_current_clips[0], true)


func _select_animation(index: int) -> void:
	if index < 0 or index >= _current_clips.size():
		return
	animator.play(_current_clips[index], true)
	_event_label.text = ""


func _play() -> void:
	animator.resume()


func _pause() -> void:
	animator.pause()


func _previous() -> void:
	animator.step_backward()


func _next() -> void:
	animator.step_forward()


func _on_speed_changed(value: float) -> void:
	animator.set_speed_scale(value)


func _on_pivot_toggled(value: bool) -> void:
	pivot_marker.visible = value


func _on_animation_started(animation_id: StringName) -> void:
	_update_status(animation_id)


func _on_animation_missing(animation_id: StringName) -> void:
	_status_label.text = "FALTAN FRAMES: %s" % animation_id


func _on_animation_event(animation_id: StringName, event_name: StringName, frame: int) -> void:
	_event_label.text = "evento en frame %d: %s" % [frame, event_name]
	if event_name == &"hitbox_on":
		if pivot_marker.has_method("set_hitbox_active"):
			pivot_marker.call("set_hitbox_active", true)
	elif event_name == &"hitbox_off":
		if pivot_marker.has_method("set_hitbox_active"):
			pivot_marker.call("set_hitbox_active", false)


func _on_frame_changed(animation_id: StringName, frame: int) -> void:
	_update_status(animation_id, frame)


func _update_status(animation_id: StringName, frame: int = -1) -> void:
	var clip := animator.current_clip()
	if clip == null:
		return
	var current_frame := frame if frame >= 0 else animated_sprite.frame
	_status_label.text = "%s  ·  frame %d/%d  ·  %.1f fps%s" % [
		animation_id,
		current_frame + 1,
		clip.frame_count(),
		clip.fps,
		"  ·  PROVISIONAL" if clip.provisional else "",
	]
	var event_name := clip.event_at(current_frame)
	if event_name == &"":
		_event_label.text = "evento: —"
	else:
		_event_label.text = "evento en frame %d: %s" % [current_frame, event_name]
