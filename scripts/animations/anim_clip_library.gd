class_name AnimClipLibrary
extends RefCounted

## Single source of truth for every gameplay animation clip.
##
## Every clip is built from SVG-authored, rasterized frames. Frames are distinct
## rig poses (limbs, weapon, cloak), never duplicated images. `events` are
## frame-indexed and aligned with the AttackData hitbox windows:
##   hitbox_on  -> first frame of the active window
##   hitbox_off -> first frame of the recovery window
## The FSM remains the deterministic hitbox authority; events mirror those
## windows and drive feedback (footsteps, swing and impact cues) plus the
## debug overlays.

const REQUIRED_PLAYER: Array[StringName] = [
	&"idle", &"run", &"jump", &"fall", &"land", &"dodge",
	&"light_attack", &"heavy_attack", &"block", &"parry",
	&"hurt", &"stagger", &"death",
]
const REQUIRED_ENEMY: Array[StringName] = [
	&"idle", &"walk", &"attack", &"hurt", &"stagger", &"death",
]
const REQUIRED_BOSS: Array[StringName] = [
	&"idle", &"walk", &"attack_1", &"attack_2", &"hurt", &"stagger", &"death", &"phase_transition",
]

const PEREGRINO_IDLE := [
	preload("res://assets/art/characters/enemies/peregrino_idle_01__placeholder.png"),
	preload("res://assets/art/characters/enemies/peregrino_idle_02__placeholder.png"),
]
const PEREGRINO_RUN := [
	preload("res://assets/art/characters/enemies/peregrino_run_01__placeholder.png"),
	preload("res://assets/art/characters/enemies/peregrino_run_02__placeholder.png"),
	preload("res://assets/art/characters/enemies/peregrino_run_03__placeholder.png"),
	preload("res://assets/art/characters/enemies/peregrino_run_04__placeholder.png"),
]
const PEREGRINO_ATTACK := [
	preload("res://assets/art/characters/enemies/peregrino_attack_windup__placeholder.png"),
	preload("res://assets/art/characters/enemies/peregrino_attack_active__placeholder.png"),
	preload("res://assets/art/characters/enemies/peregrino_attack_recover__placeholder.png"),
]
const PEREGRINO_HURT := preload("res://assets/art/characters/enemies/peregrino_hurt__placeholder.png")
const PEREGRINO_DEATH := [
	preload("res://assets/art/characters/enemies/peregrino_death_01__placeholder.png"),
	preload("res://assets/art/characters/enemies/peregrino_death_02__placeholder.png"),
]

const CUERVO_IDLE := [
	preload("res://assets/art/characters/enemies/cuervo_idle_01__placeholder.png"),
	preload("res://assets/art/characters/enemies/cuervo_idle_02__placeholder.png"),
]
const CUERVO_FLY := [
	preload("res://assets/art/characters/enemies/cuervo_fly_01__placeholder.png"),
	preload("res://assets/art/characters/enemies/cuervo_fly_02__placeholder.png"),
]
const CUERVO_ATTACK := [
	preload("res://assets/art/characters/enemies/cuervo_attack__placeholder.png"),
	preload("res://assets/art/characters/enemies/cuervo_attack_recover__placeholder.png"),
]
const CUERVO_HURT := preload("res://assets/art/characters/enemies/cuervo_hurt__placeholder.png")
const CUERVO_DEATH := preload("res://assets/art/characters/enemies/cuervo_death__placeholder.png")

const SEPULTURERO_IDLE := [
	preload("res://assets/art/characters/bosses/sepulturero_idle_01__placeholder.png"),
	preload("res://assets/art/characters/bosses/sepulturero_idle_02__placeholder.png"),
]
const SEPULTURERO_WALK := [
	preload("res://assets/art/characters/bosses/sepulturero_walk_01__placeholder.png"),
	preload("res://assets/art/characters/bosses/sepulturero_walk_02__placeholder.png"),
	preload("res://assets/art/characters/bosses/sepulturero_walk_03__placeholder.png"),
	preload("res://assets/art/characters/bosses/sepulturero_walk_04__placeholder.png"),
]
const SEPULTURERO_SLAM := [
	preload("res://assets/art/characters/bosses/sepulturero_attack_windup__placeholder.png"),
	preload("res://assets/art/characters/bosses/sepulturero_attack_active__placeholder.png"),
	preload("res://assets/art/characters/bosses/sepulturero_attack_recover__placeholder.png"),
]
const SEPULTURERO_SWEEP := [
	preload("res://assets/art/characters/bosses/sepulturero_sweep_windup__placeholder.png"),
	preload("res://assets/art/characters/bosses/sepulturero_sweep_active__placeholder.png"),
	preload("res://assets/art/characters/bosses/sepulturero_attack_recover__placeholder.png"),
]
const SEPULTURERO_HURT := preload("res://assets/art/characters/bosses/sepulturero_hurt__placeholder.png")
const SEPULTURERO_STAGGER := preload("res://assets/art/characters/bosses/sepulturero_stagger__placeholder.png")
const SEPULTURERO_PHASE := preload("res://assets/art/characters/bosses/sepulturero_phase__placeholder.png")
const SEPULTURERO_DEATH := [
	preload("res://assets/art/characters/bosses/sepulturero_death_01__placeholder.png"),
	preload("res://assets/art/characters/bosses/sepulturero_death_02__placeholder.png"),
]


static func player() -> AnimationSet:
	var set := AnimationSet.new()
	set.add_clip(_clip(&"idle", [Player.TEX_IDLE, Player.TEX_IDLE_ALT], 3.0, true, 0))
	set.add_clip(_clip(&"run", Player.TEX_RUN, 10.0, true, 0, {0: &"footstep", 2: &"footstep"}))
	set.add_clip(_clip(&"jump", [Player.TEX_JUMP], 12.0, false, 2))
	set.add_clip(_clip(&"fall", [Player.TEX_FALL], 12.0, false, 2))
	set.add_clip(_clip(&"land", [Player.TEX_LAND], 12.0, false, 3))
	set.add_clip(_clip(&"dodge", [Player.TEX_DODGE], 14.0, false, 15))
	set.add_clip(_clip(&"light_attack", Player.TEX_ATTACK_LIGHT, 18.0, false, 10, {
		0: &"windup", 2: &"hitbox_on", 4: &"hitbox_off",
	}))
	set.add_clip(_clip(&"heavy_attack", Player.TEX_ATTACK_HEAVY, 12.0, false, 10, {
		0: &"windup", 2: &"hitbox_on", 4: &"hitbox_off",
	}))
	set.add_clip(_clip(&"block", [Player.TEX_BLOCK], 8.0, true, 5))
	set.add_clip(_clip(&"parry", [Player.TEX_PARRY], 14.0, false, 15))
	set.add_clip(_clip(&"hurt", [Player.TEX_HURT], 10.0, false, 20))
	set.add_clip(_clip(&"stagger", [Player.TEX_HURT], 10.0, false, 20, {}, true))
	set.add_clip(_clip(&"death", Player.TEX_DEATH, 6.0, false, 100))
	return set


static func peregrino() -> AnimationSet:
	var set := AnimationSet.new()
	set.add_clip(_clip(&"idle", PEREGRINO_IDLE, 3.0, true, 0))
	set.add_clip(_clip(&"walk", PEREGRINO_RUN, 10.0, true, 0, {0: &"footstep", 2: &"footstep"}))
	set.add_clip(_clip(&"attack", PEREGRINO_ATTACK, 16.0, false, 10, {
		0: &"windup", 1: &"hitbox_on", 2: &"hitbox_off",
	}))
	set.add_clip(_clip(&"hurt", [PEREGRINO_HURT], 10.0, false, 20))
	set.add_clip(_clip(&"stagger", [PEREGRINO_HURT], 10.0, false, 20, {}, true))
	set.add_clip(_clip(&"death", PEREGRINO_DEATH, 6.0, false, 100))
	return set


static func cuervo() -> AnimationSet:
	var set := AnimationSet.new()
	set.add_clip(_clip(&"idle", CUERVO_IDLE, 6.0, true, 0))
	set.add_clip(_clip(&"walk", CUERVO_FLY, 10.0, true, 0))
	set.add_clip(_clip(&"attack", CUERVO_ATTACK, 16.0, false, 10, {
		0: &"hitbox_on", 1: &"hitbox_off",
	}))
	set.add_clip(_clip(&"hurt", [CUERVO_HURT], 10.0, false, 20))
	set.add_clip(_clip(&"stagger", [CUERVO_HURT], 10.0, false, 20, {}, true))
	set.add_clip(_clip(&"death", [CUERVO_DEATH], 6.0, false, 100))
	return set


static func sepulturero() -> AnimationSet:
	var set := AnimationSet.new()
	set.add_clip(_clip(&"idle", SEPULTURERO_IDLE, 3.0, true, 0))
	set.add_clip(_clip(&"walk", SEPULTURERO_WALK, 8.0, true, 0, {0: &"footstep", 2: &"footstep"}))
	set.add_clip(_clip(&"attack_1", SEPULTURERO_SLAM, 12.0, false, 10, {
		0: &"windup", 1: &"hitbox_on", 2: &"hitbox_off",
	}))
	set.add_clip(_clip(&"attack_2", SEPULTURERO_SWEEP, 14.0, false, 10, {
		0: &"windup", 1: &"hitbox_on", 2: &"hitbox_off",
	}))
	set.add_clip(_clip(&"hurt", [SEPULTURERO_HURT], 10.0, false, 20))
	set.add_clip(_clip(&"stagger", [SEPULTURERO_STAGGER], 10.0, false, 20))
	set.add_clip(_clip(&"death", SEPULTURERO_DEATH, 5.0, false, 100))
	set.add_clip(_clip(&"phase_transition", [SEPULTURERO_PHASE], 12.0, false, 25, {0: &"phase"}))
	return set


static func for_enemy_id(enemy_id: StringName) -> AnimationSet:
	match enemy_id:
		&"peregrino", &"primer_veedor":
			return peregrino()
		&"cuervo":
			return cuervo()
		&"sepulturero":
			return sepulturero()
		_:
			return peregrino()


static func _clip(
	clip_id: StringName,
	frames: Array,
	fps: float,
	loop: bool,
	priority: int,
	events: Dictionary = {},
	provisional: bool = false
) -> AnimationClip:
	var textures: Array[Texture2D] = []
	for frame in frames:
		textures.append(frame as Texture2D)
	var clip := AnimationClip.create(clip_id, textures, fps, loop, priority, provisional)
	clip.events = events
	return clip

