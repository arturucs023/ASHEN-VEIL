class_name AnimationSet
extends Resource

## Collection of animation clips for one character or boss.

@export var clips: Array[AnimationClip] = []


func get_clip(clip_id: StringName) -> AnimationClip:
	for clip in clips:
		if clip != null and clip.id == clip_id:
			return clip
	return null


func has_clip(clip_id: StringName) -> bool:
	return get_clip(clip_id) != null


func add_clip(clip: AnimationClip) -> void:
	if clip == null:
		return
	for index in range(clips.size()):
		if clips[index] != null and clips[index].id == clip.id:
			clips[index] = clip
			return
	clips.append(clip)


func missing(required: Array[StringName]) -> Array[StringName]:
	var result: Array[StringName] = []
	for clip_id in required:
		if not has_clip(clip_id):
			result.append(clip_id)
	return result
