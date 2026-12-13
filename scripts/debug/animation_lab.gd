extends Node2D

## Animation Lab: inspect available clips for the player and the Sepulturero,
## step frame by frame, change speed, and show pivot/hitbox guides.
## Run the scene directly:
##   godot --path . res://scenes/debug/animation_lab.tscn

const BOSS_IDLE := preload("res://assets/art/characters/bosses/sepulturero_hero__static.png")

const PLAYER_REQUIRED: Array[StringName] = [
	&"idle", &"run", &"jump", &"fall", &"dodge",
	&"light_attack", &"heavy_attack", &"block", &"parry",
	&"hurt", &"stagger", &"death",
]

const BOSS_REQUIRED: Array[StringName] = [
	&"idle", &"walk", &"attack_1", &"attack_2", &"heavy_attack",
	&"hurt", &"stagger", &"death", &"phase_transition",
]

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var animator: CharacterAnimator = $CharacterAnimator
@onready var pivot_marker: Node2D = $PivotMarker

var _sets: Array[AnimationSet] = []
var _requirements: Array[Array] = []
var _current_clips: Array[StringName] = []

var _character_select: OptionButton
var _animation_select: OptionButton
var _speed_slider: HSlider
var _missing_label: Label
var _status_label: Label
var _pivot_check: CheckBox


func _ready() -> void:
	_sets = [_build_player_set(), _build_boss_set()]
	_requirements = [PLAYER_REQUIRED, BOSS_REQUIRED]
	_build_ui()
	animator.animation_started.connect(_on_animation_started)
	animator.animation_missing.connect(_on_animation_missing)
	animator.frame_changed.connect(_on_frame_changed)
	_select_character(0)


func _build_player_set() -> AnimationSet:
	var set := AnimationSet.new()
	set.add_clip(AnimationClip.create(&"idle", _frames([Player.TEX_HERO]), 2.0, true, 0, true))
	set.add_clip(AnimationClip.create(&"run", _frames(Player.TEX_RUN), 10.0, true, 1, true))
	set.add_clip(AnimationClip.create(&"jump", _frames([Player.TEX_JUMP]), 12.0, false, 2, true))
	set.add_clip(AnimationClip.create(&"fall", _frames([Player.TEX_FALL]), 12.0, false, 2, true))
	set.add_clip(AnimationClip.create(&"land", _frames([Player.TEX_LAND]), 12.0, false, 3, true))
	set.add_clip(AnimationClip.create(&"dodge", _frames([Player.TEX_DODGE]), 12.0, false, 15, true))
	set.add_clip(AnimationClip.create(&"block", _frames([Player.TEX_BLOCK]), 8.0, true, 5, true))
	set.add_clip(AnimationClip.create(&"parry", _frames([Player.TEX_PARRY]), 12.0, false, 15, true))
	set.add_clip(AnimationClip.create(&"hurt", _frames([Player.TEX_HURT]), 10.0, false, 20, true))
	set.add_clip(AnimationClip.create(&"death", _frames(Player.TEX_DEATH), 6.0, false, 100, true))
	return set


func _frames(textures: Array) -> Array[Texture2D]:
	var result: Array[Texture2D] = []
	for texture in textures:
		result.append(texture as Texture2D)
	return result


func _build_boss_set() -> AnimationSet:
	var set := AnimationSet.new()
	set.add_clip(AnimationClip.create(&"idle", [BOSS_IDLE], 6.0, true, 0, true))
	return set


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
	panel.offset_right = 340
	panel.offset_bottom = 220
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
	_character_select.add_item("Veedor (jugador)")
	_character_select.add_item("Sepulturero (jefe)")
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
	_pivot_check.text = "Mostrar pivote / hitbox"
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


func _select_character(index: int) -> void:
	_character_select.select(index)
	animator.set_animation_set(_sets[index])
	_current_clips = animator.available_ids()

	_animation_select.clear()
	for clip_id in _current_clips:
		_animation_select.add_item(String(clip_id))

	var missing: Array[StringName] = animator.missing_ids(_requirements[index])
	_missing_label.text = "Faltan frames: " + (", ".join(missing.map(func(value): return String(value))) if not missing.is_empty() else "ninguno")
	if not _current_clips.is_empty():
		_animation_select.select(0)
		animator.play(_current_clips[0], true)


func _select_animation(index: int) -> void:
	if index < 0 or index >= _current_clips.size():
		return
	animator.play(_current_clips[index], true)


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
