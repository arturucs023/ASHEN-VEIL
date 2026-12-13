class_name CharacterAnimator
extends Node

## Frame-based character animation built on AnimatedSprite2D/SpriteFrames.
## Priority prevents hurt/death from being interrupted by idle/attack states.
## Missing clips are reported explicitly instead of faking frames.

signal animation_started(animation_id: StringName)
signal animation_finished(animation_id: StringName)
signal animation_event(animation_id: StringName, event_name: StringName, frame: int)
signal frame_changed(animation_id: StringName, frame: int)
signal animation_missing(animation_id: StringName)

@export var animated_sprite_path: NodePath = NodePath("..")
@export var animation_set: AnimationSet

@onready var animated_sprite: AnimatedSprite2D = get_node(animated_sprite_path) as AnimatedSprite2D

var _clips: Dictionary = {}
var _current_id: StringName = &""
var _current_clip: AnimationClip
var _speed_scale: float = 1.0
var _paused: bool = false
var _locked: bool = false


func _ready() -> void:
	if animated_sprite == null:
		push_error("CharacterAnimator: AnimatedSprite2D no encontrado.")
		return
	animated_sprite.frame_changed.connect(_on_sprite_frame_changed)
	animated_sprite.animation_finished.connect(_on_sprite_animation_finished)
	_build_sprite_frames()


func set_animation_set(new_set: AnimationSet) -> void:
	animation_set = new_set
	_build_sprite_frames()


func play(animation_id: StringName, force: bool = false) -> bool:
	var clip := _clips.get(animation_id) as AnimationClip
	if clip == null:
		animation_missing.emit(animation_id)
		return false
	if _current_clip != null and not force and clip.priority < _current_clip.priority:
		return false

	if force:
		_locked = false
	_current_id = animation_id
	_current_clip = clip
	_locked = clip.priority >= 20
	_paused = false
	animated_sprite.speed_scale = _speed_scale
	animated_sprite.play(String(animation_id))
	animation_started.emit(animation_id)
	return true


## Gameplay entry point. Locomotion states may replace each other freely, but
## a locked reaction (hurt/stagger/death, priority >= 20) cannot be cut by a
## lower-priority idle/run until its clip finishes.
func play_state(animation_id: StringName) -> bool:
	var clip := _clips.get(animation_id) as AnimationClip
	if clip == null:
		animation_missing.emit(animation_id)
		return false
	if _locked and _current_clip != null and clip.priority < _current_clip.priority:
		return false
	return play(animation_id, true)


func is_locked() -> bool:
	return _locked


func play_or_hold(animation_id: StringName, force: bool = false) -> bool:
	if play(animation_id, force):
		return true
	if _current_id != &"":
		return false
	play(&"idle", true)
	return false


func current_id() -> StringName:
	return _current_id


func current_clip() -> AnimationClip:
	return _current_clip


func is_provisional() -> bool:
	return _current_clip != null and _current_clip.provisional


func available_ids() -> Array[StringName]:
	var result: Array[StringName] = []
	for key in _clips.keys():
		result.append(StringName(str(key)))
	return result


func missing_ids(required: Array[StringName]) -> Array[StringName]:
	var result: Array[StringName] = []
	for clip_id in required:
		if not _clips.has(clip_id):
			result.append(clip_id)
	return result


func set_speed_scale(value: float) -> void:
	_speed_scale = maxf(value, 0.05)
	if animated_sprite != null:
		animated_sprite.speed_scale = _speed_scale


func pause() -> void:
	_paused = true
	if animated_sprite != null:
		animated_sprite.pause()


func resume() -> void:
	_paused = false
	if animated_sprite != null:
		animated_sprite.play()


func step_forward() -> void:
	if animated_sprite == null or _current_clip == null:
		return
	animated_sprite.pause()
	var next_frame := animated_sprite.frame + 1
	if next_frame >= _current_clip.frame_count():
		next_frame = 0 if _current_clip.loop else _current_clip.frame_count() - 1
	animated_sprite.frame = next_frame


func step_backward() -> void:
	if animated_sprite == null or _current_clip == null:
		return
	animated_sprite.pause()
	animated_sprite.frame = maxi(0, animated_sprite.frame - 1)


func _build_sprite_frames() -> void:
	if animated_sprite == null:
		return
	_clips.clear()

	var sprite_frames := SpriteFrames.new()
	if sprite_frames.has_animation("default"):
		sprite_frames.remove_animation("default")

	if animation_set != null:
		for clip in animation_set.clips:
			if clip == null or not clip.is_valid():
				continue
			_clips[clip.id] = clip
			var animation_name := String(clip.id)
			sprite_frames.add_animation(animation_name)
			sprite_frames.set_animation_speed(animation_name, clip.fps)
			sprite_frames.set_animation_loop(animation_name, clip.loop)
			for texture in clip.frames:
				sprite_frames.add_frame(animation_name, texture)

	animated_sprite.sprite_frames = sprite_frames


func _on_sprite_frame_changed() -> void:
	if animated_sprite == null:
		return
	var frame := animated_sprite.frame
	frame_changed.emit(_current_id, frame)
	if _current_clip == null:
		return
	var event_name := _current_clip.event_at(frame)
	if event_name != &"":
		animation_event.emit(_current_id, event_name, frame)


func _on_sprite_animation_finished() -> void:
	if _current_clip != null and _current_clip.priority < 100:
		_locked = false
	animation_finished.emit(_current_id)
