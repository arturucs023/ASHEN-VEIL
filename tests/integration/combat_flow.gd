extends SceneTree

## Integration tests for the Phase 1 combat loop.
## Run with:
##   godot --headless --path . --script res://tests/integration/combat_flow.gd

var _failures: Array[String] = []
var _lab: Node2D
var _player: Player
var _dummy: TrainingDummy
var _attack_dummy: TrainingDummy


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var lab_scene := load("res://scenes/combat/combat_lab.tscn") as PackedScene
	if lab_scene == null:
		_fail("No se pudo cargar Combat Lab.")
		_finish()
		return

	_lab = lab_scene.instantiate() as Node2D
	root.add_child(_lab)
	await process_frame
	await physics_frame

	_player = _lab.get_node("Player") as Player
	_dummy = _lab.get_node("Dummy") as TrainingDummy
	_attack_dummy = _lab.get_node("AttackDummy") as TrainingDummy
	_dummy.attack_enabled = false

	await _test_light_attack()
	await _test_jump_height()
	await _test_collisions()
	await _test_block()
	await _test_parry()

	_lab.queue_free()
	await process_frame
	_finish()


func _test_light_attack() -> void:
	_reset_actors(Vector2(280.0, 240.0), 1)
	_dummy.attack_enabled = false

	var health_before := _dummy.health.current_health
	var stamina_before := _player.stamina.current_stamina

	Input.action_press("light_attack")
	await physics_frame
	await physics_frame
	Input.action_release("light_attack")

	for _i in range(30):
		await physics_frame

	var health_after := _dummy.health.current_health
	var stamina_after := _player.stamina.current_stamina

	if health_after >= health_before:
		_fail("El ataque ligero no dañó al dummy (%d -> %d)." % [health_before, health_after])
	if stamina_after >= stamina_before:
		_fail("El ataque ligero no consumió stamina (%.1f -> %.1f)." % [stamina_before, stamina_after])


func _test_jump_height() -> void:
	_reset_actors(Vector2(200.0, 240.0), 1)
	await physics_frame

	var start_y := _player.global_position.y
	Input.action_press("jump")
	await physics_frame
	await physics_frame
	Input.action_release("jump")

	var max_height := 0.0
	for _i in range(60):
		await physics_frame
		max_height = maxf(max_height, start_y - _player.global_position.y)

	if max_height < 56.0:
		_fail("El salto alcanza solo %.1f px; se esperaban al menos 56 px (3.5 tiles)." % max_height)


func _test_block() -> void:
	_reset_actors(Vector2(460.0, 240.0), 1)
	_attack_dummy.attack_enabled = true
	_attack_dummy.idle_time = 0.1

	Input.action_press("block")
	await physics_frame

	var hit := false
	for _i in range(120):
		await physics_frame
		if _player.health.current_health < _player.health.max_health:
			hit = true
			break

	Input.action_release("block")

	if not hit:
		_fail("El dummy agresivo no llegó a conectar un ataque durante el test de bloqueo.")
	else:
		var health := _player.health.current_health
		if health <= 90:
			_fail("El bloqueo recibió daño completo (vida %d); se esperaba daño reducido." % health)
		if _player.stamina.current_stamina >= _player.stamina.max_stamina:
			_fail("El bloqueo no consumió stamina.")

	_attack_dummy.attack_enabled = false
	_attack_dummy.reset()


func _test_parry() -> void:
	_reset_actors(Vector2(460.0, 240.0), 1)
	_attack_dummy.attack_enabled = true
	_attack_dummy.idle_time = 0.2

	var windup_seen := false
	for _i in range(120):
		await physics_frame
		if _attack_dummy.state == TrainingDummy.State.WINDUP and _attack_dummy.state_time >= 0.30:
			windup_seen = true
			break

	if not windup_seen:
		_fail("No se observó el windup del dummy agresivo para probar el parry.")
		_attack_dummy.attack_enabled = false
		_attack_dummy.reset()
		return

	Input.action_press("parry")
	await physics_frame
	await physics_frame
	Input.action_release("parry")

	var staggered := false
	for _i in range(60):
		await physics_frame
		if _attack_dummy.state == TrainingDummy.State.STAGGER:
			staggered = true
			break

	if not staggered:
		_fail("El parry no dejó al dummy en estado STAGGER.")
	if _player.health.current_health < _player.health.max_health:
		_fail("El parry no evitó el daño (vida %d)." % _player.health.current_health)

	_attack_dummy.attack_enabled = false
	_attack_dummy.reset()


func _test_collisions() -> void:
	_reset_actors(Vector2(200.0, 240.0), 1)
	for _i in range(30):
		await physics_frame

	if not _player.is_on_floor():
		_fail("El jugador no colisiona con el suelo.")

	_player.global_position = Vector2(-250.0, 240.0)
	await physics_frame
	Input.action_press("move_left")
	for _i in range(60):
		await physics_frame
	Input.action_release("move_left")

	if _player.global_position.x < -265.0:
		_fail("El jugador atravesó la pared izquierda (x=%.1f)." % _player.global_position.x)
	if (_player.collision_mask & 4) == 0:
		_fail("El jugador no colisiona con la capa de enemigos.")
	if (_dummy.collision_mask & 2) == 0:
		_fail("El dummy no colisiona con la capa del jugador.")


func _reset_actors(player_position: Vector2, facing_direction: int) -> void:
	Input.action_release("block")
	Input.action_release("parry")
	Input.action_release("light_attack")
	Input.action_release("heavy_attack")
	_player.respawn(player_position)
	_player.facing = facing_direction
	_dummy.reset()
	_attack_dummy.reset()
	_attack_dummy.idle_time = 1.4


func _fail(message: String) -> void:
	_failures.append(message)
	printerr("  FAIL  " + message)


func _finish() -> void:
	if _failures.is_empty():
		print("  PASS  combat_flow (attack, jump height, collisions, block, parry)")
		print("Integration tests: 5 passed | 0 failed")
		quit(0)
	else:
		print("Integration tests: 0 passed | %d failed" % _failures.size())
		quit(1)
