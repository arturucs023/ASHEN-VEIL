class_name EnemyBase
extends CharacterBody2D

## Reusable melee/flying enemy with a readable FSM.
## Bosses reuse this class with is_boss = true and a second attack.

signal died(enemy: EnemyBase)
signal boss_phase_changed(phase: int)

enum State { PATROL, CHASE, WINDUP, ACTIVE, RECOVER, STAGGER, DEAD }

const GRAVITY := 920.0

@export var data: EnemyData
@export var is_boss: bool = false

@onready var sprite: AnimatedSprite2D = $Sprite2D
@onready var animator: CharacterAnimator = $CharacterAnimator
@onready var hitbox: Hitbox = $Hitbox
@onready var hitbox_shape: CollisionShape2D = $Hitbox/CollisionShape2D
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var health: HealthComponent = $HealthComponent
@onready var sight: RayCast2D = $Sight
@onready var weapon_pivot: Node2D = $WeaponPivot
@onready var slash_sprite: Sprite2D = $WeaponPivot/SlashSprite

var state: State = State.PATROL
var state_time: float = 0.0
var facing: int = -1

var _spawn_position: Vector2
var _patrol_origin_x: float
var _player: Player
var _current_attack: AttackData
var _attack_cooldown: float = 0.0
var _hitbox_active: bool = false
var _poise_damage: int = 0
var _phase: int = 1
var _defeated: bool = false
var _base_collision_layer: int = 0
var _base_collision_mask: int = 0
var _base_sprite_scale: Vector2 = Vector2.ONE
var _visual_time: float = 0.0


func _ready() -> void:
	add_to_group("enemy")
	if is_boss:
		add_to_group("boss")

	_spawn_position = global_position
	_patrol_origin_x = global_position.x
	_base_collision_layer = collision_layer
	_base_collision_mask = collision_mask
	_player = get_tree().get_first_node_in_group("player") as Player

	if data != null:
		health.configure(data.max_health)
		if sprite != null:
			sprite.scale = data.sprite_scale
			sprite.modulate = data.tint
			_base_sprite_scale = data.sprite_scale
		if data.attack_data != null:
			_current_attack = data.attack_data

	animator.set_animation_set(AnimClipLibrary.for_enemy_id(data.id if data != null else &"peregrino"))
	animator.animation_event.connect(_on_animation_event)
	animator.play_state(&"idle")

	hitbox.deactivate()
	hitbox_shape.shape = hitbox_shape.shape.duplicate()
	health.damaged.connect(_on_health_damaged)
	health.died.connect(_on_health_died)


func _physics_process(delta: float) -> void:
	if state == State.DEAD:
		return

	_attack_cooldown = maxf(_attack_cooldown - delta, 0.0)
	state_time += delta

	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Player

	match state:
		State.PATROL:
			_state_patrol(delta)
		State.CHASE:
			_state_chase(delta)
		State.WINDUP:
			_state_windup(delta)
		State.ACTIVE:
			_state_active(delta)
		State.RECOVER:
			_state_recover(delta)
		State.STAGGER:
			_state_stagger(delta)

	if data != null and not data.is_flying:
		if not is_on_floor():
			velocity.y += GRAVITY * delta
	else:
		velocity.y = move_toward(velocity.y, 0.0, 900.0 * delta)

	move_and_slide()
	_update_sprite()


func _state_patrol(delta: float) -> void:
	if data == null:
		return

	if _can_see_player():
		_change_state(State.CHASE)
		return

	if data.is_flying:
		var target_y := _spawn_position.y + sin(Time.get_ticks_msec() / 1000.0 * 2.0) * 8.0
		global_position.y = move_toward(global_position.y, target_y, 30.0 * delta)
		velocity.x = move_toward(velocity.x, facing * data.move_speed, 300.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, facing * data.move_speed, 500.0 * delta)

	if global_position.x < _patrol_origin_x - data.patrol_distance:
		facing = 1
	elif global_position.x > _patrol_origin_x + data.patrol_distance:
		facing = -1
	if is_on_wall():
		facing *= -1


func _state_chase(delta: float) -> void:
	if data == null or _player == null:
		_change_state(State.PATROL)
		return

	var dx := _player.global_position.x - global_position.x
	var dy := absf(_player.global_position.y - global_position.y)
	facing = 1 if dx > 0.0 else -1

	if not _can_see_player() and absf(dx) > data.detection_range * 1.4:
		_change_state(State.PATROL)
		return

	var distance := absf(dx)
	if distance > data.attack_range * 0.85:
		if data.is_flying:
			var direction := (_player.global_position - global_position).normalized()
			velocity = direction * data.chase_speed
		else:
			velocity.x = move_toward(velocity.x, facing * data.chase_speed, 800.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)

	if distance <= data.attack_range and dy < 70.0 and _attack_cooldown <= 0.0:
		_start_attack(_choose_attack(distance))


func _state_windup(_delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, 1000.0)
	if _current_attack == null:
		_change_state(State.CHASE)
		return
	if state_time >= float(_current_attack.startup_frames) / 60.0:
		_change_state(State.ACTIVE)


func _state_active(_delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, 1000.0)
	if _current_attack == null:
		_change_state(State.RECOVER)
		return

	if not _hitbox_active:
		_hitbox_active = true
		if _current_attack.projectile_scene != null:
			_spawn_projectile()
		else:
			hitbox.position = Vector2(facing * _current_attack.hitbox_offset.x, _current_attack.hitbox_offset.y)
			var shape := hitbox_shape.shape as RectangleShape2D
			if shape != null:
				shape.size = _current_attack.hitbox_size
			hitbox.activate(CombatResolver.build_packet(_current_attack, self, facing))

	if state_time >= float(_current_attack.active_frames) / 60.0:
		_change_state(State.RECOVER)


func _state_recover(_delta: float) -> void:
	hitbox.deactivate()
	_hitbox_active = false
	velocity.x = move_toward(velocity.x, 0.0, 900.0)
	if _current_attack == null or state_time >= float(_current_attack.recovery_frames) / 60.0:
		_attack_cooldown = data.attack_cooldown if data != null else 1.0
		_change_state(State.CHASE)


func _state_stagger(_delta: float) -> void:
	hitbox.deactivate()
	_hitbox_active = false
	velocity.x = move_toward(velocity.x, 0.0, 700.0)
	var duration := data.stagger_time if data != null else 0.35
	if state_time >= duration:
		_change_state(State.CHASE)


func _start_attack(attack: AttackData) -> void:
	if attack == null:
		return
	_current_attack = attack
	_hitbox_active = false
	_change_state(State.WINDUP)
	GameServices.play_sfx(self, &"swing_heavy", 0.12)


func _spawn_projectile() -> void:
	if _current_attack == null or _current_attack.projectile_scene == null:
		return
	var projectile := _current_attack.projectile_scene.instantiate() as Projectile
	if projectile == null:
		return
	get_parent().add_child(projectile)
	projectile.global_position = global_position + Vector2(facing * 22.0, -20.0)
	projectile.speed = _current_attack.projectile_speed
	projectile.setup(
		self,
		Vector2(facing, 0.0),
		_current_attack.damage,
		_current_attack.knockback,
		_current_attack.hitstop_frames
	)
	GameServices.play_sfx(self, &"projectile")


func _choose_attack(distance: float) -> AttackData:
	if data == null:
		return null
	if _phase >= 3 and data.third_attack != null and randf() < 0.6:
		return data.third_attack
	if _phase >= 2 and data.second_attack != null:
		if data.second_attack.projectile_scene != null and distance > 110.0:
			return data.second_attack
		if randf() < 0.55:
			return data.second_attack
	return data.attack_data


func _change_state(new_state: State) -> void:
	state = new_state
	state_time = 0.0
	if new_state != State.ACTIVE:
		hitbox.deactivate()
		_hitbox_active = false


func _can_see_player() -> bool:
	if _player == null or data == null:
		return false

	var distance := global_position.distance_to(_player.global_position)
	if distance > data.detection_range:
		return false

	if sight != null:
		sight.target_position = sight.to_local(_player.global_position + Vector2(0.0, -20.0))
		sight.force_raycast_update()
		if sight.is_colliding():
			return false

	return true


func receive_hit(packet: DamagePacket) -> bool:
	if state == State.DEAD:
		return false

	health.apply_damage(packet.damage)
	_poise_damage += packet.poise_damage
	velocity += packet.knockback * 0.25
	_flash()
	animator.play_state(&"hurt")
	GameServices.play_sfx(self, &"hit_flesh", 0.14)
	CombatFeedback.spawn(self, global_position + Vector2(0.0, -24.0), packet.damage, Color(0.85, 0.65, 0.5, 1.0))

	if _poise_damage >= (data.poise if data != null else 20):
		_poise_damage = 0
		_change_state(State.STAGGER)

	return true


func on_parried() -> void:
	_change_state(State.STAGGER)


func _flash() -> void:
	if not GameServices.effect_enabled(self, "flashes"):
		return
	sprite.modulate = Color(1.8, 1.3, 1.3)
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", data.tint if data != null else Color.WHITE, 0.18)


func _update_sprite() -> void:
	_visual_time += get_physics_process_delta_time()
	# FSM state -> animation clip. Frame playback is owned by CharacterAnimator;
	# physics, hitboxes and attack timing stay deterministic in the FSM.
	match state:
		State.PATROL, State.CHASE:
			animator.play_state(&"walk")
		State.WINDUP, State.ACTIVE:
			if is_boss:
				var heavy := _current_attack != null and _current_attack.tags.has(&"heavy")
				animator.play_state(&"attack_2" if heavy else &"attack_1")
			else:
				animator.play_state(&"attack")
		State.STAGGER:
			animator.play_state(&"stagger")
		State.DEAD:
			animator.play_state(&"death")
	sprite.flip_h = facing < 0
	weapon_pivot.scale.x = facing
	slash_sprite.visible = state == State.ACTIVE
	if slash_sprite.visible and _current_attack != null:
		var active_seconds := maxf(float(_current_attack.active_frames) / 60.0, 0.01)
		slash_sprite.rotation = lerpf(-0.7, 0.7, clampf(state_time / active_seconds, 0.0, 1.0))
	sprite.position = Vector2(0.0, -28.0)
	sprite.rotation = 0.0
	sprite.scale = _base_sprite_scale

	match state:
		State.PATROL, State.CHASE:
			var speed_scale := 1.0 if data == null or not data.is_flying else 1.6
			var bob := sin(_visual_time * 9.0 * speed_scale) * 1.5
			var squash := 1.0 + sin(_visual_time * 9.0 * speed_scale) * 0.035
			sprite.position.y += bob
			sprite.scale = _base_sprite_scale * Vector2(1.0 / squash, squash)
		State.WINDUP:
			sprite.rotation = -0.10 * facing
			sprite.scale = _base_sprite_scale * Vector2(1.06, 0.95)
		State.ACTIVE:
			sprite.position.x = facing * 4.0
			sprite.rotation = 0.14 * facing
			sprite.scale = _base_sprite_scale * Vector2(1.10, 0.92)
		State.RECOVER:
			sprite.scale = _base_sprite_scale * Vector2(0.97, 1.02)
		State.STAGGER:
			sprite.rotation = sin(_visual_time * 28.0) * 0.12
			sprite.position.x = sin(_visual_time * 22.0) * 2.0


func _on_animation_event(_animation_id: StringName, event_name: StringName, _frame: int) -> void:
	match event_name:
		&"footstep":
			GameServices.play_sfx(self, &"footstep", 0.1)
		&"windup":
			GameServices.play_sfx(self, &"swing_heavy", 0.08)


func _on_health_damaged(_amount: int, remaining: int) -> void:
	if not is_boss or data == null:
		return
	if _phase == 1 and remaining <= health.max_health / 2:
		_phase = 2
		_attack_cooldown = 0.4
		animator.play_state(&"phase_transition")
		boss_phase_changed.emit(_phase)
	elif _phase == 2 and data.third_attack != null and remaining <= health.max_health / 4:
		_phase = 3
		_attack_cooldown = 0.25
		animator.play_state(&"phase_transition")
		boss_phase_changed.emit(_phase)


func _on_health_died() -> void:
	_defeated = true
	_change_state(State.DEAD)
	hitbox.deactivate()
	hurtbox.set_deferred("monitorable", false)
	collision_layer = 0
	collision_mask = 0
	sprite.visible = false

	if is_boss:
		GameServices.play_sfx(self, &"death", 0.1)

	if data != null:
		var game_state := get_node_or_null("/root/GameState")
		if game_state != null and game_state.has_method("add_names"):
			game_state.add_names(data.currency_drop)
		if is_boss and game_state != null and game_state.has_method("mark_boss_defeated"):
			game_state.mark_boss_defeated(data.id)

	died.emit(self)


func reset() -> void:
	if is_boss and _defeated:
		return

	var game_state := get_node_or_null("/root/GameState")
	if is_boss and game_state != null and game_state.has_method("is_boss_defeated"):
		if game_state.is_boss_defeated(data.id):
			_defeated = true
			return

	global_position = _spawn_position
	velocity = Vector2.ZERO
	health.reset()
	_poise_damage = 0
	_phase = 1
	_attack_cooldown = 0.0
	_defeated = false
	hurtbox.set_deferred("monitorable", true)
	collision_layer = _base_collision_layer
	collision_mask = _base_collision_mask
	sprite.visible = true
	sprite.modulate = data.tint if data != null else Color.WHITE
	_change_state(State.PATROL)

