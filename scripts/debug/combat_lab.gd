extends Node2D

## Playable Combat Lab used to tune movement, frame data, stamina, block,
## parry, hitstop and enemy telegraphs.

@onready var player: Player = $Player
@onready var dummy: TrainingDummy = $Dummy
@onready var attack_dummy: TrainingDummy = $AttackDummy
@onready var debug_draw: Node2D = $DebugDraw
@onready var state_label: Label = $UI/DebugPanel/VBox/StateLabel
@onready var attack_label: Label = $UI/DebugPanel/VBox/AttackLabel
@onready var health_bar: ProgressBar = $UI/HealthBar
@onready var stamina_bar: ProgressBar = $UI/StaminaBar
@onready var death_label: Label = $UI/DeathLabel
@onready var hint_label: Label = $UI/HintLabel

var _slow_motion: bool = false


func _ready() -> void:
	player.died.connect(_on_player_died)
	dummy.died.connect(_on_dummy_died)
	attack_dummy.died.connect(_on_dummy_died)
	hint_label.text = "F1 hitboxes  ·  F2 slow motion  ·  R reset  ·  Esc salir"


func _process(_delta: float) -> void:
	var info := player.get_debug_info()

	state_label.text = "State: %s   t=%.2f\nPos: %.0f, %.0f   Vel: %.0f, %.0f" % [
		info["state"], info["state_time"],
		player.global_position.x, player.global_position.y,
		player.velocity.x, player.velocity.y,
	]
	attack_label.text = "Attack: %s   frame=%d   phase=%s\nHP: %d   Stamina: %.0f   i-frames: %s   parry: %s" % [
		info["attack_id"], info["attack_frame"], info["attack_phase"],
		info["health"], info["stamina"], info["invulnerable"], info["parry_active"],
	]

	health_bar.value = player.health.current_health
	stamina_bar.value = player.stamina.current_stamina
	death_label.visible = player.state == Player.State.DEAD


func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return

	match key_event.keycode:
		KEY_F1:
			debug_draw.enabled = not debug_draw.enabled
		KEY_F2:
			_toggle_slow_motion()
		KEY_R:
			_reset_lab()
		KEY_ESCAPE:
			get_tree().quit()


func _toggle_slow_motion() -> void:
	_slow_motion = not _slow_motion
	Engine.time_scale = 0.25 if _slow_motion else 1.0


func _reset_lab() -> void:
	player.respawn(Vector2(120.0, 240.0))
	dummy.reset()
	attack_dummy.reset()
	death_label.visible = false


func _on_player_died() -> void:
	print("Combat Lab: player died")
	await get_tree().create_timer(1.2).timeout
	if is_instance_valid(player):
		player.respawn(Vector2(120.0, 240.0))


func _on_dummy_died() -> void:
	print("Combat Lab: dummy died")


func _exit_tree() -> void:
	Engine.time_scale = 1.0
