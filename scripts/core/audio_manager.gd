extends Node

## Audio service. Registered as an autoload named "Audio".
## Original procedural WAV placeholders live in assets/audio and are replaced
## by final audio later without changing call sites.

const SFX := {
	&"swing_light": preload("res://assets/audio/sfx/sfx_swing_light.wav"),
	&"swing_heavy": preload("res://assets/audio/sfx/sfx_swing_heavy.wav"),
	&"hit_flesh": preload("res://assets/audio/sfx/sfx_hit_flesh.wav"),
	&"hit_metal": preload("res://assets/audio/sfx/sfx_hit_metal.wav"),
	&"parry": preload("res://assets/audio/sfx/sfx_parry.wav"),
	&"block": preload("res://assets/audio/sfx/sfx_block.wav"),
	&"dodge": preload("res://assets/audio/sfx/sfx_dodge.wav"),
	&"footstep": preload("res://assets/audio/sfx/sfx_footstep.wav"),
	&"jump": preload("res://assets/audio/sfx/sfx_jump.wav"),
	&"land": preload("res://assets/audio/sfx/sfx_land.wav"),
	&"checkpoint": preload("res://assets/audio/sfx/sfx_checkpoint.wav"),
	&"pickup": preload("res://assets/audio/sfx/sfx_pickup.wav"),
	&"death": preload("res://assets/audio/sfx/sfx_death.wav"),
	&"projectile": preload("res://assets/audio/sfx/sfx_projectile.wav"),
	&"ui_click": preload("res://assets/audio/sfx/sfx_ui_click.wav"),
}

const AMBIENCE := {
	&"hub": preload("res://assets/audio/ambience/amb_hub.wav"),
	&"marchitas": preload("res://assets/audio/ambience/amb_marchitas.wav"),
	&"catedral": preload("res://assets/audio/ambience/amb_catedral.wav"),
	&"catacumbas": preload("res://assets/audio/ambience/amb_catacumbas.wav"),
	&"bosque": preload("res://assets/audio/ambience/amb_bosque.wav"),
	&"fortaleza": preload("res://assets/audio/ambience/amb_fortaleza.wav"),
	&"reino_sumergido": preload("res://assets/audio/ambience/amb_reino.wav"),
	&"santuario": preload("res://assets/audio/ambience/amb_santuario.wav"),
}

const BOSS_MUSIC := preload("res://assets/audio/music/mus_boss.wav")
const SFX_POOL_SIZE := 10

var _sfx_pool: Array[AudioStreamPlayer] = []
var _pool_index: int = 0
var _ambience_player: AudioStreamPlayer
var _music_player: AudioStreamPlayer
var _current_ambience: StringName = &""
var _current_music: StringName = &""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_bus("SFX")
	_ensure_bus("Ambience")
	_ensure_bus("Music")
	_add_reverb("SFX", 0.45, 0.22)
	_add_reverb("Ambience", 0.65, 0.35)
	_add_reverb("Music", 0.55, 0.25)

	for _i in range(SFX_POOL_SIZE):
		var player := AudioStreamPlayer.new()
		player.bus = "SFX"
		add_child(player)
		_sfx_pool.append(player)

	_ambience_player = AudioStreamPlayer.new()
	_ambience_player.bus = "Ambience"
	_ambience_player.finished.connect(_on_ambience_finished)
	add_child(_ambience_player)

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


func play_ambience(region_id: StringName) -> void:
	if _current_ambience == region_id and _ambience_player.playing:
		return
	var stream := AMBIENCE.get(region_id, AMBIENCE[&"marchitas"]) as AudioStream
	if stream == null:
		return
	_current_ambience = region_id
	_ambience_player.stream = stream
	_ambience_player.play()


func play_boss_music() -> void:
	if _current_music == &"boss" and _music_player.playing:
		return
	_current_music = &"boss"
	_music_player.stream = BOSS_MUSIC
	_music_player.play()


func stop_boss_music() -> void:
	if _current_music == &"":
		return
	_current_music = &""
	_music_player.stop()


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


func _on_ambience_finished() -> void:
	if _current_ambience != &"":
		_ambience_player.play()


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
	if _ambience_player != null:
		_ambience_player.stop()
		_ambience_player.stream = null
	if _music_player != null:
		_music_player.stop()
		_music_player.stream = null
