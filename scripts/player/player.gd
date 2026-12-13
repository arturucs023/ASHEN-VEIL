class_name Player
extends CharacterBody2D

## Player controller for the Phase 1 combat core.
## The state machine is intentionally explicit and readable; combat data lives
## in AttackData resources so it can be tuned independently from this script.

signal died
signal respawned

enum State {
	IDLE,
	RUN,
	JUMP,
	FALL,
	LAND,
	DODGE,
	ATTACK,
	BLOCK,
	PARRY,
	HURT,
	DEAD,
}

const TEX_IDLE := preload("res://assets/art/characters/player/veedor_idle_01__placeholder.png")
const TEX_IDLE_ALT := preload("res://assets/art/characters/player/veedor_idle_02__placeholder.png")
const TEX_HERO := preload("res://assets/art/characters/player/veedor_hero__static.png")
const TEX_RUN := [
	preload("res://assets/art/characters/player/veedor_run_01__placeholder.png"),
	preload("res://assets/art/characters/player/veedor_run_02__placeholder.png"),
	preload("res://assets/art/characters/player/veedor_run_03__placeholder.png"),
	preload("res://assets/art/characters/player/veedor_run_04__placeholder.png"),
]
const TEX_JUMP := preload("res://assets/art/characters/player/veedor_jump__placeholder.png")
const TEX_FALL := preload("res://assets/art/characters/player/veedor_fall__placeholder.png")
const TEX_LAND := preload("res://assets/art/characters/player/veedor_land__placeholder.png")
const TEX_DODGE := preload("res://assets/art/characters/player/veedor_dodge__placeholder.png")
const TEX_BLOCK := preload("res://assets/art/characters/player/veedor_block__placeholder.png")
const TEX_PARRY := preload("res://assets/art/characters/player/veedor_parry__placeholder.png")
const TEX_HURT := preload("res://assets/art/characters/player/veedor_hurt__placeholder.png")
const TEX_ATTACK_LIGHT := [
	preload("res://assets/art/characters/player/veedor_attack_light_01__placeholder.png"),
	preload("res://assets/art/characters/player/veedor_attack_light_02__placeholder.png"),
	preload("res://assets/art/characters/player/veedor_attack_light_03__placeholder.png"),
	preload("res://assets/art/characters/player/veedor_attack_light_04__placeholder.png"),
	preload("res://assets/art/characters/player/veedor_attack_light_05__placeholder.png"),
]
const TEX_ATTACK_HEAVY := [
	preload("res://assets/art/characters/player/veedor_attack_heavy_01__placeholder.png"),
	preload("res://assets/art/characters/player/veedor_attack_heavy_02__placeholder.png"),
	preload("res://assets/art/characters/player/veedor_attack_heavy_03__placeholder.png"),
	preload("res://assets/art/characters/player/veedor_attack_heavy_04__placeholder.png"),
	preload("res://assets/art/characters/player/veedor_attack_heavy_05__placeholder.png"),
]
const TEX_DEATH := [
	preload("res://assets/art/characters/player/veedor_death_01__placeholder.png"),
	preload("res://assets/art/characters/player/veedor_death_02__placeholder.png"),
]
const TEX_SLASH_LIGHT := preload("res://assets/art/vfx/slash_light__placeholder.png")
const TEX_SLASH_HEAVY := preload("res://assets/art/vfx/slash_heavy__placeholder.png")
const TEX_WEAPON_SWORD := preload("res://assets/art/environment/weapon_sword__placeholder.png")
const TEX_WEAPON_SPEAR := preload("res://assets/art/environment/weapon_spear__placeholder.png")

@export_group("Movement")
@export var move_speed: float = 112.0
@export var acceleration: float = 1400.0
@export var friction: float = 1800.0
@export var gravity: float = 920.0
@export var jump_velocity: float = -330.0
@export var coyote_time: float = 0.12
@export var jump_buffer_time: float = 0.12
@export var action_buffer_time: float = 0.15

@export_group("Defense")
@export var dodge_speed: float = 200.0
@export var dodge_duration: float = 0.28
@export var dodge_iframes_start: float = 0.04
@export var dodge_iframes_end: float = 0.20
@export var dodge_stamina_cost: float = 20.0
@export var parry_window_start: float = 0.06
@export var parry_window_end: float = 0.18
@export var parry_duration: float = 0.36
@export var parry_stamina_cost: float = 8.0
@export var hurt_duration: float = 0.28

@export_group("Attacks")
@export var light_attack: AttackData
@export var heavy_attack: AttackData

@onready var sprite: AnimatedSprite2D = $Sprite2D
@onready var animator: CharacterAnimator = $CharacterAnimator
@onready var weapon_pivot: Node2D = $WeaponPivot
@onready var weapon_sprite: Sprite2D = $WeaponPivot/WeaponSprite
@onready var slash_sprite: Sprite2D = $WeaponPivot/SlashSprite
@onready var hitbox: Hitbox = $Hitbox
@onready var hitbox_shape: CollisionShape2D = $Hitbox/CollisionShape2D
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var health: HealthComponent = $HealthComponent
@onready var stamina: StaminaComponent = $StaminaComponent
@onready var interaction_sensor: Area2D = $InteractionSensor
@onready var camera: Camera2D = $Camera2D

var state: State = State.IDLE
var state_time: float = 0.0
var facing: int = 1

var _coyote_timer: float = 0.0
var _jump_buffer := InputBuffer.new()
var _action_buffer := InputBuffer.new()
var _current_attack: AttackData
var _attack_time: float = 0.0
var _attack_frame: int = -1
var _attack_hit_active: bool = false
var _combo_queued: bool = false
var _invulnerable: bool = false
var _parry_active: bool = false
var _run_anim_time: float = 0.0
var _run_frame: int = 0
var _weapon_damage_bonus: int = 0
var _defense: int = 0
var _weapon_name: String = "Voz Quebrada"
var _armor_name: String = "Manto del Veedor"
var _weapon_data: WeaponData
var _armor_data: ArmorData
var _weapon_texture: Texture2D = TEX_WEAPON_SWORD
var _anim_time: float = 0.0
var _footstep_timer: float = 0.0
var _shake_time: float = 0.0
var _shake_strength: float = 0.0


func _ready() -> void:
	add_to_group("player")
	hitbox.hit_landed.connect(_on_hit_landed)
	health.died.connect(_on_health_died)
	hitbox_shape.shape = hitbox_shape.shape.duplicate()
	hitbox.deactivate()
	slash_sprite.visible = false
	animator.set_animation_set(AnimClipLibrary.player())
	animator.animation_event.connect(_on_animation_event)
	animator.play_state(&"idle")
	_load_equipment()

	var game_state := get_node_or_null("/root/GameState")
	if game_state != null and game_state.has_signal("stats_changed"):
		game_state.stats_changed.connect(_apply_stats)
	if game_state != null and game_state.has_signal("equipment_changed"):
		game_state.equipment_changed.connect(_load_equipment)


func _physics_process(delta: float) -> void:
	_jump_buffer.update(delta)
	_action_buffer.update(delta)
	_read_buffered_input()

	if is_on_floor():
		_coyote_timer = coyote_time
	else:
		_coyote_timer = maxf(_coyote_timer - delta, 0.0)

	state_time += delta
	_invulnerable = false
	_parry_active = false

	match state:
		State.IDLE:
			_state_idle(delta)
		State.RUN:
			_state_run(delta)
		State.JUMP:
			_state_jump(delta)
		State.FALL:
			_state_fall(delta)
		State.LAND:
			_state_land(delta)
		State.DODGE:
			_state_dodge(delta)
		State.ATTACK:
			_state_attack(delta)
		State.BLOCK:
			_state_block(delta)
		State.PARRY:
			_state_parry(delta)
		State.HURT:
			_state_hurt(delta)
		State.DEAD:
			_state_dead(delta)

	move_and_slide()
	_update_visuals(delta)
	_update_camera_shake()


func _read_buffered_input() -> void:
	if Input.is_action_just_pressed("jump"):
		_jump_buffer.press(&"jump", jump_buffer_time)
	if Input.is_action_just_pressed("dodge"):
		_action_buffer.press(&"dodge", action_buffer_time)
	if Input.is_action_just_pressed("light_attack"):
		_action_buffer.press(&"light_attack", action_buffer_time)
	if Input.is_action_just_pressed("heavy_attack"):
		_action_buffer.press(&"heavy_attack", action_buffer_time)
	if Input.is_action_just_pressed("parry"):
		_action_buffer.press(&"parry", action_buffer_time)
	if Input.is_action_just_pressed("interact"):
		_try_interact()
	if Input.is_action_just_pressed("use_item"):
		_use_consumable()

	var move_axis := Input.get_axis("move_left", "move_right")
	if absf(move_axis) > 0.1 and state not in [State.ATTACK, State.BLOCK, State.PARRY, State.HURT, State.DEAD]:
		facing = 1 if move_axis > 0.0 else -1


func _state_idle(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, friction * delta)
	velocity.y = 0.0 if is_on_floor() else velocity.y + gravity * delta

	if not is_on_floor():
		_change_state(State.FALL)
		return
	if _try_start_action():
		return
	if absf(Input.get_axis("move_left", "move_right")) > 0.1:
		_change_state(State.RUN)


func _state_run(delta: float) -> void:
	var axis := Input.get_axis("move_left", "move_right")
	velocity.x = move_toward(velocity.x, axis * move_speed, acceleration * delta)
	velocity.y = 0.0 if is_on_floor() else velocity.y + gravity * delta

	if not is_on_floor():
		_change_state(State.FALL)
		return
	if _try_start_action():
		return
	if absf(axis) <= 0.1:
		_change_state(State.IDLE)


func _state_jump(delta: float) -> void:
	var axis := Input.get_axis("move_left", "move_right")
	velocity.x = move_toward(velocity.x, axis * move_speed, acceleration * 0.7 * delta)
	velocity.y += gravity * delta

	if _try_start_action():
		return
	if velocity.y >= 0.0:
		_change_state(State.FALL)


func _state_fall(delta: float) -> void:
	var axis := Input.get_axis("move_left", "move_right")
	velocity.x = move_toward(velocity.x, axis * move_speed, acceleration * 0.7 * delta)
	velocity.y += gravity * delta

	if is_on_floor():
		GameServices.play_sfx(self, &"land")
		_change_state(State.LAND)
		return
	if _action_buffer.consume(&"light_attack"):
		_start_attack(light_attack)


func _state_land(_delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, friction)
	if state_time >= 0.08:
		_change_state(State.RUN if absf(Input.get_axis("move_left", "move_right")) > 0.1 else State.IDLE)


func _state_dodge(delta: float) -> void:
	var load_ratio := _equip_load_ratio()
	var speed_factor := 1.0
	var iframe_factor := 1.0
	if load_ratio > 1.0:
		speed_factor = 0.72
		iframe_factor = 0.85
	elif load_ratio > 0.7:
		speed_factor = 0.86
		iframe_factor = 0.92

	var t := clampf(state_time / dodge_duration, 0.0, 1.0)
	velocity.x = facing * dodge_speed * speed_factor * (1.0 - t * 0.65)
	velocity.y = 0.0 if is_on_floor() else velocity.y + gravity * delta
	_invulnerable = state_time >= dodge_iframes_start and state_time <= dodge_iframes_end * iframe_factor

	if state_time >= dodge_duration:
		_change_state(State.FALL if not is_on_floor() else State.IDLE)


func _state_attack(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, friction * 1.4 * delta)
	velocity.y = 0.0 if is_on_floor() else velocity.y + gravity * delta

	_attack_time += delta
	var frame := int(_attack_time * 60.0)
	if frame != _attack_frame:
		_attack_frame = frame
		_update_attack_frame()

	if _current_attack != null and _attack_frame >= _current_attack.total_frames():
		_change_state(State.FALL if not is_on_floor() else State.IDLE)


func _state_block(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, friction * delta)
	velocity.y = 0.0 if is_on_floor() else velocity.y + gravity * delta

	if _action_buffer.consume(&"parry"):
		if stamina.spend(parry_stamina_cost):
			_start_parry()
		return
	if not Input.is_action_pressed("block"):
		_change_state(State.IDLE)


func _state_parry(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, friction * 1.5 * delta)
	velocity.y = 0.0 if is_on_floor() else velocity.y + gravity * delta
	_parry_active = state_time >= parry_window_start and state_time <= parry_window_end

	if state_time >= parry_duration:
		_change_state(State.IDLE)


func _state_hurt(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, friction * 0.7 * delta)
	velocity.y = 0.0 if is_on_floor() else velocity.y + gravity * delta

	if state_time >= hurt_duration:
		_change_state(State.IDLE)


func _state_dead(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, friction * delta)
	velocity.y = 0.0 if is_on_floor() else velocity.y + gravity * delta


func _try_start_action() -> bool:
	if _action_buffer.consume(&"dodge") and stamina.spend(dodge_stamina_cost):
		_start_dodge()
		return true
	if _action_buffer.consume(&"light_attack"):
		_start_attack(light_attack)
		return true
	if _action_buffer.consume(&"heavy_attack"):
		_start_attack(heavy_attack)
		return true
	if _action_buffer.consume(&"parry") and stamina.spend(parry_stamina_cost):
		_start_parry()
		return true
	if Input.is_action_pressed("block"):
		_change_state(State.BLOCK)
		return true
	if _jump_buffer.consume(&"jump") and _coyote_timer > 0.0:
		velocity.y = jump_velocity
		_change_state(State.JUMP)
		GameServices.play_sfx(self, &"jump")
		return true
	return false


func _start_dodge() -> void:
	_change_state(State.DODGE)
	velocity.x = facing * dodge_speed
	GameServices.play_sfx(self, &"dodge")


func _start_parry() -> void:
	_change_state(State.PARRY)


func _start_attack(attack: AttackData) -> void:
	if attack == null:
		return
	if not stamina.spend(attack.stamina_cost):
		return

	hitbox.deactivate()
	_current_attack = attack
	_attack_time = 0.0
	_attack_frame = -1
	_attack_hit_active = false
	_combo_queued = false
	_change_state(State.ATTACK)
	GameServices.play_sfx(self, &"swing_heavy" if attack.tags.has(&"heavy") else &"swing_light")


func _update_attack_frame() -> void:
	if _current_attack == null:
		return

	var frame := _attack_frame
	if _current_attack.is_active_at(frame):
		if not _attack_hit_active:
			_attack_hit_active = true
			hitbox.position = Vector2(facing * _current_attack.hitbox_offset.x, _current_attack.hitbox_offset.y)
			var shape := hitbox_shape.shape as RectangleShape2D
			if shape != null:
				shape.size = _current_attack.hitbox_size
			var packet := CombatResolver.build_packet(_current_attack, self, facing)
			packet.damage += _weapon_damage_bonus
			hitbox.activate(packet)
	else:
		if _attack_hit_active:
			_attack_hit_active = false
			hitbox.deactivate()

	if _current_attack.is_in_combo_window(frame) and _action_buffer.is_buffered(&"light_attack"):
		_combo_queued = true

	if _combo_queued and _current_attack.combo_next != null and _current_attack.is_in_combo_window(frame):
		_action_buffer.consume(&"light_attack")
		_start_attack(_current_attack.combo_next)


func _change_state(new_state: State) -> void:
	state = new_state
	state_time = 0.0
	_invulnerable = false
	_parry_active = false
	if new_state != State.ATTACK:
		hitbox.deactivate()
		_attack_hit_active = false
		_current_attack = null


func receive_hit(packet: DamagePacket) -> bool:
	if _invulnerable or state == State.DEAD:
		return false

	var incoming := maxi(1, packet.damage - _defense)

	if _parry_active:
		GameServices.request_hitstop(self, 8)
		GameServices.play_sfx(self, &"parry")
		_shake_camera(2.0, 0.12)
		stamina.spend(parry_stamina_cost * 0.5)
		if packet.source != null and packet.source.has_method("on_parried"):
			packet.source.on_parried()
		_change_state(State.IDLE)
		return true

	if state == State.BLOCK:
		var attacker_direction := -int(signf(packet.knockback.x))
		if attacker_direction == 0:
			attacker_direction = -facing
		if facing == attacker_direction:
			stamina.drain(packet.stamina_damage)
			var guard_broken := stamina.current_stamina <= 0.0
			var applied := incoming if guard_broken else CombatResolver.blocked_damage(incoming, stamina.current_stamina)
			health.apply_damage(applied)
			GameServices.request_hitstop(self, maxi(packet.hitstop_frames, 3))
			GameServices.play_sfx(self, &"block")
			_shake_camera(1.5, 0.08)
			CombatFeedback.spawn(self, global_position + Vector2(0.0, -24.0), applied, Color(0.55, 0.7, 0.9, 1.0))
			if guard_broken:
				_change_state(State.HURT)
			return true

	health.apply_damage(incoming)
	velocity = packet.knockback
	GameServices.request_hitstop(self, packet.hitstop_frames)
	GameServices.play_sfx(self, &"hit_flesh")
	_shake_camera(2.5, 0.15)
	CombatFeedback.spawn(self, global_position + Vector2(0.0, -24.0), incoming, Color(0.85, 0.3, 0.28, 1.0))
	_change_state(State.HURT)
	return true


func on_parried() -> void:
	velocity.x = -facing * 80.0
	_change_state(State.HURT)


func _on_hit_landed(hurtbox: Hurtbox, packet: DamagePacket) -> void:
	GameServices.request_hitstop(self, packet.hitstop_frames)
	GameServices.play_sfx(self, &"hit_flesh")
	_shake_camera(1.5, 0.08)
	CombatFeedback.spawn(self, hurtbox.global_position, packet.damage, Color(0.85, 0.75, 0.55, 1.0))


func _on_health_died() -> void:
	_change_state(State.DEAD)
	died.emit()


func respawn(at: Vector2) -> void:
	global_position = at
	velocity = Vector2.ZERO
	health.reset()
	stamina.reset()
	_change_state(State.IDLE)
	hurtbox.set_deferred("monitorable", true)
	respawned.emit()


func get_debug_info() -> Dictionary:
	var info := {
		"state": String(State.find_key(state)),
		"state_time": state_time,
		"attack_id": "",
		"attack_frame": -1,
		"attack_phase": "",
		"stamina": stamina.current_stamina,
		"health": health.current_health,
		"invulnerable": _invulnerable,
		"parry_active": _parry_active,
	}
	if _current_attack != null:
		info["attack_id"] = String(_current_attack.id)
		info["attack_frame"] = _attack_frame
		info["attack_phase"] = String(_current_attack.phase_at(_attack_frame))
	return info


func _try_interact() -> void:
	var dialogue := get_tree().get_first_node_in_group("dialogue_ui")
	if dialogue != null and dialogue.has_method("can_interact") and not dialogue.can_interact():
		return
	var target := _get_interactable()
	if target != null:
		target.interact(self)


func _get_interactable() -> Interactable:
	if interaction_sensor == null:
		return null
	for area in interaction_sensor.get_overlapping_areas():
		if area is Interactable and not area.is_queued_for_deletion():
			return area as Interactable
	return null


func get_interaction_prompt() -> String:
	var target := _get_interactable()
	return target.prompt_text if target != null else ""


func equip_weapon(weapon: WeaponData) -> void:
	if weapon == null:
		return
	_weapon_data = weapon
	if weapon.light_attack != null:
		light_attack = weapon.light_attack
	if weapon.heavy_attack != null:
		heavy_attack = weapon.heavy_attack
	_weapon_name = weapon.display_name
	_weapon_texture = TEX_WEAPON_SPEAR if weapon.id == &"badajo" else TEX_WEAPON_SWORD
	_apply_stats()


func equip_armor(armor: ArmorData) -> void:
	if armor == null:
		return
	_armor_data = armor
	_armor_name = armor.display_name
	_apply_stats()


func heal_full() -> void:
	health.reset()
	stamina.reset()
	_change_state(State.IDLE)


func get_weapon_name() -> String:
	return _weapon_name


func get_armor_name() -> String:
	return _armor_name


func get_weapon_id() -> StringName:
	return _weapon_data.id if _weapon_data != null else &""


func get_armor_id() -> StringName:
	return _armor_data.id if _armor_data != null else &""


func get_equipment_weight() -> float:
	var weight := 0.0
	if _weapon_data != null:
		weight += _weapon_data.weight
	if _armor_data != null:
		weight += _armor_data.weight
	return weight


func get_max_equip_load() -> float:
	return _get_stats().max_equip_load()


func get_equip_load_ratio() -> float:
	return _equip_load_ratio()


func _load_equipment() -> void:
	var weapon_id: StringName = &"sword_broken_voice"
	var armor_id: StringName = &"mantle_veedor"
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		weapon_id = game_state.equipped_weapon
		armor_id = game_state.equipped_armor

	var weapon := ItemLibrary.weapon(weapon_id)
	if weapon == null:
		weapon = ItemLibrary.weapon(&"sword_broken_voice")
	var armor := ItemLibrary.armor(armor_id)
	if armor == null:
		armor = ItemLibrary.armor(&"mantle_veedor")
	equip_weapon(weapon)
	equip_armor(armor)


func _apply_stats() -> void:
	var stats := _get_stats()
	var armor_health := _armor_data.health_bonus if _armor_data != null else 0
	health.configure(stats.max_health() + armor_health)
	stamina.max_stamina = stats.max_stamina()
	stamina.reset()
	_defense = _armor_data.defense if _armor_data != null else 0

	var weapon_level := 0
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null and _weapon_data != null:
		weapon_level = game_state.weapon_level(_weapon_data.id)

	_weapon_damage_bonus = (
		(_weapon_data.damage_bonus if _weapon_data != null else 0)
		+ stats.weapon_attack_bonus(_weapon_data)
		+ weapon_level * 2
	)


func _get_stats() -> CharacterStats:
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		var stats := game_state.stats as CharacterStats
		if stats != null:
			return stats
	return CharacterStats.new()


func _equip_load_ratio() -> float:
	var stats := _get_stats()
	var weight := 0.0
	if _weapon_data != null:
		weight += _weapon_data.weight
	if _armor_data != null:
		weight += _armor_data.weight
	return weight / maxf(stats.max_equip_load(), 1.0)


func _use_consumable() -> void:
	var game_state := get_node_or_null("/root/GameState")
	if game_state == null or game_state.item_count(&"name_wax") <= 0:
		return
	if health.current_health >= health.max_health:
		return
	if game_state.remove_item(&"name_wax", 1):
		health.heal(35)


func _update_camera_shake() -> void:
	if _shake_time > 0.0:
		var delta := get_physics_process_delta_time()
		_shake_time = maxf(_shake_time - delta, 0.0)
		_shake_strength = move_toward(_shake_strength, 0.0, 18.0 * delta)
		camera.offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _shake_strength
	else:
		camera.offset = Vector2.ZERO


func _shake_camera(strength: float, duration: float) -> void:
	if not GameServices.effect_enabled(self, "screen_shake"):
		return
	_shake_strength = maxf(_shake_strength, strength)
	_shake_time = maxf(_shake_time, duration)


func _update_weapon_visual() -> void:
	if weapon_sprite == null:
		return

	weapon_sprite.visible = state != State.DODGE and state != State.DEAD
	weapon_sprite.texture = _weapon_texture
	weapon_sprite.position = Vector2(2.0, -2.0)
	if _weapon_texture != null:
		weapon_sprite.offset = Vector2(_weapon_texture.get_width() * 0.5, 0.0)

	match state:
		State.ATTACK:
			if _current_attack == null:
				weapon_sprite.rotation = 0.85
				return
			var frame := maxi(_attack_frame, 0)
			var phase := _current_attack.phase_at(frame)
			if phase == &"startup":
				var t := clampf(float(frame) / maxf(float(_current_attack.startup_frames), 1.0), 0.0, 1.0)
				weapon_sprite.rotation = lerpf(0.85, -1.25, t)
			elif phase == &"active":
				var t := clampf(float(frame - _current_attack.startup_frames) / maxf(float(_current_attack.active_frames), 1.0), 0.0, 1.0)
				weapon_sprite.rotation = lerpf(-1.25, 0.9, t)
			else:
				weapon_sprite.rotation = 0.85
		State.BLOCK:
			weapon_sprite.rotation = -0.05
		State.PARRY:
			weapon_sprite.rotation = -0.45
		State.HURT:
			weapon_sprite.rotation = 1.25
		_:
			weapon_sprite.rotation = 0.85


func _update_visuals(delta: float) -> void:
	_anim_time += delta
	sprite.flip_h = facing < 0
	sprite.position = Vector2(0.0, -28.0)
	sprite.rotation = 0.0
	weapon_pivot.scale.x = facing
	slash_sprite.visible = false
	_update_weapon_visual()

	var target_scale := Vector2.ONE
	match state:
		State.IDLE:
			target_scale = Vector2(1.0, 1.0 + sin(_anim_time * 3.0) * 0.015)
		State.RUN:
			target_scale = Vector2(1.0, 1.0 + sin(_anim_time * 12.0) * 0.03)
			sprite.position.y -= absf(sin(_anim_time * 12.0)) * 1.5
		State.JUMP:
			target_scale = Vector2(0.94, 1.06)
		State.FALL:
			target_scale = Vector2(1.04, 0.96)
		State.LAND:
			target_scale = Vector2(1.08, 0.92)
		State.DODGE:
			target_scale = Vector2(1.1, 0.9)
		State.HURT:
			sprite.rotation = -0.15 * facing
		State.ATTACK:
			if _current_attack != null:
				var phase := _current_attack.phase_at(maxi(_attack_frame, 0))
				if phase == &"startup":
					sprite.rotation = -0.05 * facing
					target_scale = Vector2(0.96, 1.04)
				elif phase == &"active":
					sprite.rotation = 0.08 * facing
					sprite.position.x = facing * 3.0
					target_scale = Vector2(1.06, 0.94)
	sprite.scale = sprite.scale.lerp(target_scale, 0.35)

	sprite.modulate = Color.WHITE

	# The FSM owns physics and hitbox timing; the animator owns frame playback.
	# play_state() keeps reactions (hurt/death) from being cut by locomotion.
	match state:
		State.IDLE:
			animator.play_state(&"idle")
		State.RUN:
			animator.play_state(&"run")
		State.JUMP:
			animator.play_state(&"jump")
		State.FALL:
			animator.play_state(&"fall")
		State.LAND:
			animator.play_state(&"land")
		State.DODGE:
			animator.play_state(&"dodge")
			sprite.modulate = Color(0.9, 0.95, 1.1, 1.0)
		State.BLOCK:
			animator.play_state(&"block")
			sprite.modulate = Color(0.82, 0.88, 1.0, 1.0)
		State.PARRY:
			animator.play_state(&"parry")
			sprite.modulate = Color(1.4, 1.2, 0.7, 1.0)
		State.HURT:
			animator.play_state(&"hurt")
			sprite.modulate = Color(1.5, 0.7, 0.7, 1.0)
		State.DEAD:
			animator.play_state(&"death")
			var alpha := clampf(1.0 - state_time * 0.35, 0.15, 1.0)
			sprite.modulate = Color(0.7, 0.7, 0.7, alpha)
		State.ATTACK:
			var heavy := _current_attack != null and _current_attack.tags.has(&"heavy")
			animator.play_state(&"heavy_attack" if heavy else &"light_attack")
			if _current_attack != null and _attack_hit_active:
				slash_sprite.texture = TEX_SLASH_HEAVY if _current_attack.tags.has(&"heavy") else TEX_SLASH_LIGHT
				slash_sprite.visible = true
				var progress := clampf(_attack_time * 6.0, 0.0, 1.0)
				slash_sprite.rotation = lerpf(-0.9, 0.5, progress)
				slash_sprite.position = Vector2(20.0, -24.0)


func _on_animation_event(_animation_id: StringName, event_name: StringName, _frame: int) -> void:
	match event_name:
		&"footstep":
			GameServices.play_sfx(self, &"footstep", 0.12)
		&"windup":
			GameServices.play_sfx(self, &"swing_light", 0.08)

