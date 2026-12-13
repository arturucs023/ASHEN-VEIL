class_name AnimationClip
extends Resource

## One named animation: an ordered set of frames plus timing, priority and
## optional per-frame events.

@export var id: StringName = &"idle"
@export var frames: Array[Texture2D] = []
@export var fps: float = 12.0
@export var loop: bool = false
@export var priority: int = 0
@export var provisional: bool = false
@export var events: Dictionary = {}


static func create(
	clip_id: StringName,
	clip_frames: Array[Texture2D],
	clip_fps: float = 12.0,
	clip_loop: bool = false,
	clip_priority: int = 0,
	clip_provisional: bool = false
) -> AnimationClip:
	var clip := AnimationClip.new()
	clip.id = clip_id
	clip.frames = clip_frames
	clip.fps = clip_fps
	clip.loop = clip_loop
	clip.priority = clip_priority
	clip.provisional = clip_provisional
	return clip


func frame_count() -> int:
	return frames.size()


func is_valid() -> bool:
	return not frames.is_empty()


func event_at(frame: int) -> StringName:
	if events.has(frame):
		return StringName(str(events[frame]))
	if events.has(str(frame)):
		return StringName(str(events[str(frame)]))
	return &""
