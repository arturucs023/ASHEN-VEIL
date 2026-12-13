class_name TrainingDummy
extends CharacterBody2D

## Aggressive training dummy for the Combat Lab.
## It is deliberately simple and readable: idle, windup, active, recovery and
## stagger. It exists to validate the player's block/parry/dodge windows.

signal died

enum State { IDLE, WINDUP, ACTIVE, RECOVER, STAGGER, DEAD }

@export var attack_enabled: bool = true
@export var attack_data: AttackData
@export var idle_time: float = 1.6
@export var stagger_time: float = 1.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var hitbox: Hitbox = $Hitbox
@onready var hitbox_shape: CollisionShape2D = $Hitbox/CollisionShape2D
@onready var health: HealthComponent = $HealthComponent
@onready var hurtbox: Hurtbox = $Hurtbox

var state: State = State.IDLE
var state_time: float = 0.0
var facing: int = -1
var _dead_timer: float = 0.0


func _ready() -> void:
	add_to_group("training_dummy")
	health.died.connect(_on_died)
	hitbox.deactivate()
	hitbox_shape.shape = hitbox_shape.shape.duplicate()


func _physics_process(delta: float) -> void:
	state_time += delta

	match state:
		State.IDLE:
			hitbox.deactivate()
			if attack_enabled and state_time >= idle_time:
				_change_state(State.WINDUP)
		State.WINDUP:
			if attack_data != null and state_time >= float(attack_data.startup_frames) / 60.0:
				_change_state(State.ACTIVE)
		State.ACTIVE:
			if not hitbox.active and attack_data != null:
				hitbox.position = Vector2(facing * attack_data.hitbox_offset.x, attack_data.hitbox_offset.y)
				var shape := hitbox_shape.shape as RectangleShape2D
				if shape != null:
					shape.size = attack_data.hitbox_size
				hitbox.activate(CombatResolver.build_packet(attack_data, self, facing))
			if attack_data != null and state_time >= float(attack_data.active_frames) / 60.0:
				hitbox.deactivate()
				_change_state(State.RECOVER)
		State.RECOVER:
			hitbox.deactivate()
			if attack_data != null and state_time >= float(attack_data.recovery_frames) / 60.0:
				_change_state(State.IDLE)
		State.STAGGER:
			hitbox.deactivate()
			if state_time >= stagger_time:
				_change_state(State.IDLE)
		State.DEAD:
			hitbox.deactivate()
			_dead_timer += delta
			if _dead_timer >= 1.5:
				_dead_timer = 0.0
				health.reset()
				_change_state(State.IDLE)


func _change_state(new_state: State) -> void:
	state = new_state
	state_time = 0.0


func receive_hit(packet: DamagePacket) -> bool:
	if state == State.DEAD:
		return false

	health.apply_damage(packet.damage)
	GameServices.request_hitstop(self, packet.hitstop_frames)
	_flash()
	return true


func on_parried() -> void:
	_change_state(State.STAGGER)


func _flash() -> void:
	if not GameServices.effect_enabled(self, "flashes"):
		return
	sprite.modulate = Color(1.6, 1.2, 1.2)
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.16)


func _on_died() -> void:
	_change_state(State.DEAD)
	died.emit()


func reset() -> void:
	health.reset()
	hitbox.deactivate()
	_change_state(State.IDLE)
