extends Node

## Audio service. Registered as an autoload named "Audio".
## SFX and music are CC0 assets from Kenney and 3D Valley/OpenGameArt.
## See assets/audio/CREDITS.md.

const SFX := {
	&"swing_light": preload("res://assets/audio/sfx/sfx_swing_light.ogg"),
	&"swing_heavy": preload("res://assets/audio/sfx/sfx_swing_heavy.ogg"),
	&"hit_flesh": preload("res://assets/audio/sfx/sfx_hit_flesh.ogg"),
	&"hit_metal": preload("res://assets/audio/sfx/sfx_hit_metal.ogg"),
	&"parry": preload("res://assets/audio/sfx/sfx_parry.ogg"),
	&"block": preload("res://assets/audio/sfx/sfx_block.ogg"),
	&"dodge": preload("res://assets/audio/sfx/sfx_dodge.ogg"),
	&"footstep": preload("res://assets/audio/sfx/sfx_footstep.ogg"),
	&"jump": preload("res://assets/audio/sfx/sfx_jump.ogg"),
	&"land": preload("res://assets/audio/sfx/sfx_land.ogg"),
	&"checkpoint": preload("res://assets/audio/sfx/sfx_checkpoint.ogg"),
	&"pickup": preload("res://assets/audio/sfx/sfx_pickup.ogg"),
	&"death": preload("res://assets/audio/sfx/sfx_death.ogg"),
	&"projectile": preload("res://assets/audio/sfx/sfx_projectile.ogg"),
	&"ui_click": preload("res://assets/audio/sfx/sfx_ui_click.ogg"),
	&"gate": preload("res://assets/audio/sfx/sfx_gate.ogg"),
}

const EXPLORATION_MUSIC := preload("res://assets/audio/music/music_exploration.ogg")
const BOSS_MUSIC := preload("res://assets/audio/music/music_boss.ogg")
const MENU_MUSIC := preload("res://assets/audio/music/music_menu.ogg")
const SFX_POOL_SIZE := 10

var _sfx_pool: Array[AudioStreamPlayer] = []
var _pool_index: int = 0
var _region_player: AudioStreamPlayer
var _music_player: AudioStreamPlayer
var _current_region_music: StringName = &""
var _current_music: StringName = &""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_bus("SFX")
	_ensure_bus("Ambience")
	_ensure_bus("Music")
	_add_reverb("SFX", 0.35, 0.16)

	for _i in range(SFX_POOL_SIZE):
		var player := AudioStreamPlayer.new()
		player.bus = "SFX"
		add_child(player)
		_sfx_pool.append(player)

	_region_player = AudioStreamPlayer.new()
	_region_player.bus = "Ambience"
	_region_player.finished.connect(_on_region_music_finished)
	add_child(_region_player)

	_music_player = AudioStreamPlayer.new()
	_music_player.bus = "Music"
	_music_player.finished.connect(_on_music_finished)
	add_child(_music_player)


func play_sfx(sfx_id: StringName, pitch_variation: float = 0.04) -> void:
	var stream := SFX.get(sfx_id) as AudioStream
	if stream == null or _sfx_pool.is_empty():
		return
	var player := _sfx_pool[_pool_index]
	_pool_index = (_pool_index + 1) % _sfx_pool.size()
	player.stream = stream
	player.pitch_scale = 1.0 + randf_range(-pitch_variation, pitch_variation)
	player.play()


func play_region_music(_region_id: StringName) -> void:
	# The menu track lives on the Music player; stop it before exploration starts.
	if _current_music == &"menu":
		_current_music = &""
		_music_player.stop()
	if _current_music == &"boss":
		return

	if _region_player.playing and _region_player.stream == EXPLORATION_MUSIC:
		_region_player.stream_paused = false
		return
	_current_region_music = &"exploration"
	_region_player.stream = EXPLORATION_MUSIC
	_region_player.stream_paused = false
	_region_player.play()


func play_boss_music() -> void:
	if _current_music == &"boss" and _music_player.playing:
		return
	if _current_music == &"menu":
		_music_player.stop()
	_current_music = &"boss"
	_music_player.stream = BOSS_MUSIC
	_music_player.play()
	_region_player.stream_paused = true


func stop_boss_music() -> void:
	if _current_music != &"boss":
		return
	_current_music = &""
	_music_player.stop()
	if _region_player.stream != null:
		_region_player.stream_paused = false


func play_menu_music() -> void:
	if _current_music == &"menu" and _music_player.playing:
		return
	_current_music = &"menu"
	_region_player.stop()
	_music_player.stream = MENU_MUSIC
	_music_player.play()


func set_bus_volume(bus_name: String, linear: float) -> void:
	var index := AudioServer.get_bus_index(bus_name)
	if index < 0:
		return
	AudioServer.set_bus_volume_db(index, linear_to_db(clampf(linear, 0.0, 1.0)))
	AudioServer.set_bus_mute(index, linear <= 0.001)


func get_bus_volume(bus_name: String) -> float:
	var index := AudioServer.get_bus_index(bus_name)
	if index < 0:
		return 1.0
	return db_to_linear(AudioServer.get_bus_volume_db(index))


func current_music_id() -> StringName:
	return _current_music


func is_music_playing() -> bool:
	return _music_player != null and _music_player.playing


func is_region_music_playing() -> bool:
	return _region_player != null and _region_player.playing and not _region_player.stream_paused


func _on_region_music_finished() -> void:
	if _current_region_music != &"" and _current_music != &"boss":
		_region_player.play()


func _on_music_finished() -> void:
	if _current_music != &"":
		_music_player.play()


func _ensure_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) >= 0:
		return
	AudioServer.add_bus()
	var index := AudioServer.bus_count - 1
	AudioServer.set_bus_name(index, bus_name)
	AudioServer.set_bus_send(index, "Master")


func _add_reverb(bus_name: String, room_size: float, wet: float) -> void:
	var index := AudioServer.get_bus_index(bus_name)
	if index < 0:
		return
	for effect_index in range(AudioServer.get_bus_effect_count(index)):
		if AudioServer.get_bus_effect(index, effect_index) is AudioEffectReverb:
			return
	var reverb := AudioEffectReverb.new()
	reverb.room_size = room_size
	reverb.damping = 0.6
	reverb.wet = wet
	reverb.dry = 1.0 - wet * 0.4
	AudioServer.add_bus_effect(index, reverb)


func _exit_tree() -> void:
	for player in _sfx_pool:
		player.stop()
		player.stream = null
	if _region_player != null:
		_region_player.stop()
		_region_player.stream = null
	if _music_player != null:
		_music_player.stop()
		_music_player.stream = null
