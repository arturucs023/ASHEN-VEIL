class_name GameServices
extends RefCounted

## Access to optional global services without compile-time autoload coupling.
## This keeps gameplay scripts runnable in headless test contexts where
## autoloads may not be initialized.


static func request_hitstop(context: Node, frames: int) -> void:
	if context == null:
		return
	var hitstop := context.get_node_or_null("/root/Hitstop")
	if hitstop != null and hitstop.has_method("request"):
		hitstop.request(frames)


static func play_sfx(context: Node, sfx_id: StringName, pitch_variation: float = 0.08) -> void:
	if context == null:
		return
	var audio := context.get_node_or_null("/root/Audio")
	if audio != null and audio.has_method("play_sfx"):
		audio.play_sfx(sfx_id, pitch_variation)


static func play_region_music(context: Node, region_id: StringName) -> void:
	if context == null:
		return
	var audio := context.get_node_or_null("/root/Audio")
	if audio != null and audio.has_method("play_region_music"):
		audio.play_region_music(region_id)


static func play_menu_music(context: Node) -> void:
	if context == null:
		return
	var audio := context.get_node_or_null("/root/Audio")
	if audio != null and audio.has_method("play_menu_music"):
		audio.play_menu_music()


static func play_boss_music(context: Node) -> void:
	if context == null:
		return
	var audio := context.get_node_or_null("/root/Audio")
	if audio != null and audio.has_method("play_boss_music"):
		audio.play_boss_music()


static func stop_boss_music(context: Node) -> void:
	if context == null:
		return
	var audio := context.get_node_or_null("/root/Audio")
	if audio != null and audio.has_method("stop_boss_music"):
		audio.stop_boss_music()


static func effect_enabled(context: Node, setting: String) -> bool:
	if context == null:
		return true
	var settings := context.get_node_or_null("/root/Settings")
	if settings == null:
		return true
	return bool(settings.get(setting))
