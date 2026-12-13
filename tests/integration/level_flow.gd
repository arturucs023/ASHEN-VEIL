extends Node

## Scene-based integration test for the vertical slice.
## Run with:
##   godot --headless --path . res://tests/integration/level_flow.tscn

var _failures: Array[String] = []
var _level: Node2D
var _player: Player
var _game_state: Node
var _save_manager: Node


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	_game_state = get_node("/root/GameState")
	_save_manager = get_node("/root/SaveManager")
	_save_manager.delete_save(1)
	_game_state.reset_new_game()

	var packed := load("res://scenes/world/level_01.tscn") as PackedScene
	_check(packed != null, "No se pudo cargar level_01.tscn.")
	if packed == null:
		_finish()
		return

	_level = packed.instantiate() as Node2D
	add_child(_level)
	await get_tree().process_frame
	await get_tree().physics_frame

	_player = get_tree().get_first_node_in_group("player") as Player
	_check(_player != null, "El nivel no instanció al jugador.")

	if _player != null:
		await _test_entities()
		await _test_boss_phase()
		await _test_enemy_ai()
		await _test_ranged_enemy()
		await _test_checkpoint_and_save()
		await _test_pickups()
		await _test_shortcut()
		await _test_pause_menu_and_progression()
		await _test_narrative()
		await _test_audio_transitions()
		await _test_death_loop()

	_save_manager.delete_save(1)
	_game_state.reset_new_game()
	_level.queue_free()
	await get_tree().process_frame
	_finish()


func _test_entities() -> void:
	_check(get_tree().get_first_node_in_group("hud") != null, "Falta el HUD.")
	_check(get_tree().get_first_node_in_group("checkpoint") != null, "Falta la Campana de Descanso.")
	_check(get_tree().get_first_node_in_group("npc") != null, "Falta el NPC.")
	_check(get_tree().get_first_node_in_group("shortcut_gate") != null, "Falta el atajo.")
	_check(get_tree().get_first_node_in_group("boss") != null, "Falta el miniboss.")

	var enemies := get_tree().get_nodes_in_group("enemy")
	_check(enemies.size() >= 6, "Se esperaban al menos 6 enemigos, hay %d." % enemies.size())

	var pickups := get_tree().get_nodes_in_group("pickup")
	_check(pickups.size() >= 2, "Se esperaban arma y armadura, hay %d pickups." % pickups.size())


func _test_boss_phase() -> void:
	var boss := get_tree().get_first_node_in_group("boss") as EnemyBase
	_check(boss != null, "No se encontró ningún jefe.")
	if boss == null:
		return

	var packet := DamagePacket.new()
	packet.damage = int(boss.health.max_health * 0.55)
	boss.receive_hit(packet)
	_check(boss._phase >= 2, "El jefe no cambió de fase al bajar del 50% de vida.")
	boss.reset()


func _test_enemy_ai() -> void:
	var target: EnemyBase
	for node in get_tree().get_nodes_in_group("enemy"):
		var enemy := node as EnemyBase
		if enemy != null and not enemy.is_boss and enemy.data != null and not enemy.data.is_flying:
			target = enemy
			break

	_check(target != null, "No se encontró un enemigo terrestre para probar la IA.")
	if target == null:
		return

	_player.global_position = target.global_position + Vector2(-80.0, 0.0)
	for _i in range(90):
		await get_tree().physics_frame

	_check(target.state != EnemyBase.State.PATROL, "El enemigo no detectó al jugador (estado %d)." % target.state)
	get_tree().call_group("enemy", "reset")


func _test_ranged_enemy() -> void:
	var coro: EnemyBase
	for node in get_tree().get_nodes_in_group("enemy"):
		var enemy := node as EnemyBase
		if enemy != null and enemy.data != null and enemy.data.id == &"coro_mudo":
			coro = enemy
			break

	_check(coro != null, "No se encontró el Coro Mudo.")
	if coro == null:
		return

	get_tree().call_group("enemy", "reset")
	_player.heal_full()
	_player.global_position = coro.global_position + Vector2(100.0, 0.0)
	var health_before := _player.health.current_health

	for _i in range(240):
		await get_tree().physics_frame

	_check(_player.health.current_health < health_before, "El proyectil del Coro Mudo no dañó al jugador.")
	get_tree().call_group("enemy", "reset")
	_player.heal_full()


func _test_checkpoint_and_save() -> void:
	var checkpoint := get_tree().get_first_node_in_group("checkpoint") as Checkpoint
	_check(checkpoint != null, "No se encontró el checkpoint.")
	if checkpoint == null:
		return

	_player.global_position = checkpoint.global_position
	checkpoint.interact(_player)

	_check(_game_state.checkpoint_id == checkpoint.checkpoint_id, "El checkpoint no se actualizó en GameState.")
	_check(_save_manager.has_save(1), "El checkpoint no generó un guardado.")

	_game_state.player_names = 77
	_check(_save_manager.save_game(1), "No se pudo guardar la partida.")
	_game_state.player_names = 0
	_check(_save_manager.load_game(1), "No se pudo cargar la partida.")
	_check(_game_state.player_names == 77, "El guardado no restauró los Nombres (valor %d)." % _game_state.player_names)


func _test_pickups() -> void:
	var weapon_pickup: WorldPickup
	var armor_pickup: WorldPickup
	for node in get_tree().get_nodes_in_group("pickup"):
		var pickup := node as WorldPickup
		if pickup == null:
			continue
		if pickup.weapon != null and weapon_pickup == null:
			weapon_pickup = pickup
		elif pickup.armor != null and armor_pickup == null:
			armor_pickup = pickup

	_check(weapon_pickup != null, "No se encontró el pickup de arma.")
	if weapon_pickup != null:
		var expected_name := weapon_pickup.weapon.display_name
		weapon_pickup.interact(_player)
		_check(_player.get_weapon_name() == expected_name, "El arma no se equipó correctamente.")

	_check(armor_pickup != null, "No se encontró el pickup de armadura.")
	if armor_pickup != null:
		armor_pickup.interact(_player)
		_check(_player.health.max_health >= 125, "La armadura no aumentó la vida máxima.")


func _test_shortcut() -> void:
	var gate := get_tree().get_first_node_in_group("shortcut_gate") as ShortcutGate
	_check(gate != null, "No se encontró el atajo.")
	if gate == null:
		return
	gate.interact(_player)
	_check(_game_state.is_shortcut_open(gate.shortcut_id), "El atajo no se registró en GameState.")
	_check(gate.barrier.collision_layer == 0, "La barrera del atajo sigue activa.")


func _test_pause_menu_and_progression() -> void:
	var pause_menu := _level.get_node_or_null("PauseMenu")
	_check(pause_menu != null, "No se encontró el menú de pausa.")
	if pause_menu != null:
		pause_menu._open()
		await get_tree().process_frame
		for tab in [&"inventory", &"equipment", &"attributes", &"journal", &"map", &"settings", &"controls", &"system"]:
			pause_menu._set_tab(tab)
			await get_tree().process_frame
			var scroll := pause_menu._content.get_parent() as ScrollContainer
			for child in pause_menu._content.get_children():
				_check_horizontal_bounds(child, scroll.get_global_rect(), String(tab))
		for button in pause_menu._tab_buttons.values():
			var tab_button := button as Button
			var tab_parent := tab_button.get_parent() as Control
			_check(
				tab_button.position.x + tab_button.size.x <= tab_parent.size.x + 1.0,
				"La pestaña %s se sale de la barra." % tab_button.text
			)
		pause_menu._close()

	var health_before := _player.health.max_health
	_game_state.player_names = 1000
	_check(_game_state.upgrade_attribute(&"vitality"), "No se pudo subir Vitalidad con Nombres.")
	_check(_player.health.max_health > health_before, "La subida de nivel no se aplicó al jugador.")


func _check_horizontal_bounds(node: Node, bounds: Rect2, context: String) -> void:
	if node is Control:
		var control := node as Control
		if control.visible:
			var rect := control.get_global_rect()
			_check(rect.position.x >= bounds.position.x - 1.0, "UI fuera por la izquierda en %s: %s" % [context, control.name])
			_check(rect.end.x <= bounds.end.x + 1.0, "UI fuera por la derecha en %s: %s" % [context, control.name])
	for child in node.get_children():
		_check_horizontal_bounds(child, bounds, context)


func _test_narrative() -> void:
	var npc := get_tree().get_first_node_in_group("npc") as NPC
	_check(npc != null, "No se encontró ningún NPC.")
	if npc != null:
		npc.interact(_player)
		var dialogue := get_tree().get_first_node_in_group("dialogue_ui")
		_check(dialogue != null and dialogue.is_open(), "El diálogo del NPC no se abrió.")
		_check(_game_state.quest_stage(&"campana_rota") >= 0, "El NPC no inició su misión.")
		if dialogue != null:
			dialogue._close()
			_check(not dialogue.can_interact(), "El diálogo debe bloquear la interacción inmediata al cerrarse.")
			await get_tree().create_timer(0.3).timeout
			_check(dialogue.can_interact(), "El diálogo debe permitir interactuar de nuevo tras el cooldown.")

	var inscription := get_tree().get_first_node_in_group("inscription") as LoreInscription
	_check(inscription != null, "No se encontró ninguna inscripción.")
	if inscription != null:
		inscription.interact(_player)
		var dialogue := get_tree().get_first_node_in_group("dialogue_ui")
		_check(dialogue != null and dialogue.is_open(), "La inscripción no abrió su texto.")
		if dialogue != null:
			dialogue._close()

	var ending_ui := get_tree().get_first_node_in_group("ending_ui")
	_check(ending_ui != null, "No se encontró la UI de finales.")
	if ending_ui != null:
		ending_ui.open()
		ending_ui._choose(&"restore")
		_check(str(_game_state.get_world_flag(&"ending", "")) == "restore", "La elección final no se registró.")
		ending_ui._close()


func _test_audio_transitions() -> void:
	var audio = get_node("/root/Audio")
	audio.play_menu_music()
	await get_tree().process_frame
	_check(audio.current_music_id() == &"menu", "La música de menú no arrancó.")

	audio.play_region_music(&"marchitas")
	await get_tree().process_frame
	_check(audio.current_music_id() == &"", "La música de menú debe detenerse al entrar al juego.")
	_check(not audio.is_music_playing(), "El reproductor de música de menú sigue sonando.")
	_check(audio.is_region_music_playing(), "La música de exploración no arrancó.")

	audio.play_boss_music()
	await get_tree().process_frame
	_check(audio.current_music_id() == &"boss", "La música de jefe no arrancó.")

	audio.stop_boss_music()
	_check(audio.current_music_id() == &"", "La música de jefe no se detuvo.")
	_check(audio.is_region_music_playing(), "La exploración no se reanudó tras el jefe.")


func _test_death_loop() -> void:
	_player.global_position = _game_state.checkpoint_position
	_game_state.player_names = 50
	_player.health.apply_damage(9999)

	for _i in range(170):
		await get_tree().physics_frame

	_check(_player.state != Player.State.DEAD, "El jugador no reapareció tras morir.")
	_check(_game_state.has_lost_names, "La muerte no dejó Nombres perdidos.")

	var mask := get_tree().get_first_node_in_group("names_mask") as NamesMask
	_check(mask != null, "No se creó la Máscara de Ceniza.")
	if mask != null:
		_player.global_position = mask.global_position
		mask.interact(_player)
		_check(_game_state.player_names == 50, "No se recuperaron los Nombres perdidos.")


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)
		printerr("  FAIL  " + message)


func _finish() -> void:
	if _failures.is_empty():
		print("  PASS  level_flow (entities, boss phase, AI, ranged AI, checkpoint/save, pickups, shortcut, pause/progression, narrative, audio transitions, death)")
		print("Integration tests: 11 passed | 0 failed")
		get_tree().quit(0)
	else:
		print("Integration tests: 0 passed | %d failed" % _failures.size())
		get_tree().quit(1)
