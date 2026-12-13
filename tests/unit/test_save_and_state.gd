extends TestCase

## Round-trip and corruption tests for the save codec and GameState payload.

const GameStateScript := preload("res://scripts/core/game_state.gd")


func test_save_codec_round_trip() -> void:
	var payload := {
		"player_names": 120,
		"checkpoint": "capilla",
		"nested": {"value": 3, "name": "Veedor"},
	}
	var encoded := SaveCodec.encode(payload)
	var decoded := SaveCodec.decode(encoded)

	assert_true(bool(decoded.get("ok", false)), "El guardado válido debe decodificar.")
	if bool(decoded.get("ok", false)):
		var data := decoded.get("data", {}) as Dictionary
		assert_eq(int(data.get("player_names", 0)), 120)
		assert_eq(str(data.get("checkpoint", "")), "capilla")


func test_save_codec_rejects_corruption() -> void:
	var encoded := SaveCodec.encode({"player_names": 10})
	var corrupted := encoded.replace("10", "99")
	var decoded := SaveCodec.decode(corrupted)
	assert_false(bool(decoded.get("ok", true)), "Un payload alterado debe rechazarse.")
	assert_true(str(decoded.get("error", "")).contains("Checksum"), "El error debe indicar checksum.")


func test_save_codec_rejects_invalid_json() -> void:
	var decoded := SaveCodec.decode("esto no es json")
	assert_false(bool(decoded.get("ok", true)))


func test_game_state_round_trip() -> void:
	var state = GameStateScript.new()
	state.player_names = 75
	state.checkpoint_id = &"capilla"
	state.checkpoint_position = Vector2(320.0, 180.0)
	state.checkpoint_room = &"umbral"
	state.defeated_bosses.append(&"sepulturero")
	state.opened_shortcuts.append(&"atajo_capilla")
	state.acquired_items.append(&"weapon_badajo")
	state.equipped_weapon = &"badajo"
	state.set_npc_state(&"monja", &"met")
	state.set_world_flag(&"puerta_capilla", true)
	state.stats.vitality = 15
	state.inventory["name_wax"] = 5
	state.weapon_levels["badajo"] = 2
	state.visited_rooms.append(&"capilla")
	state.set_quest_stage(&"campana_rota", 2)

	var data := state.to_dict()
	var restored = GameStateScript.new()
	restored.from_dict(data)

	assert_eq(restored.player_names, 75)
	assert_eq(restored.checkpoint_id, &"capilla")
	assert_eq(restored.checkpoint_position, Vector2(320.0, 180.0))
	assert_true(restored.defeated_bosses.has(&"sepulturero"))
	assert_true(restored.opened_shortcuts.has(&"atajo_capilla"))
	assert_true(restored.acquired_items.has(&"weapon_badajo"))
	assert_eq(restored.equipped_weapon, &"badajo")
	assert_eq(restored.get_npc_state(&"monja"), &"met")
	assert_eq(restored.get_world_flag(&"puerta_capilla"), true)
	assert_eq(restored.stats.vitality, 15)
	assert_eq(restored.item_count(&"name_wax"), 5)
	assert_eq(restored.weapon_level(&"badajo"), 2)
	assert_true(restored.visited_rooms.has(&"capilla"))
	assert_eq(restored.quest_stage(&"campana_rota"), 2)

	state.free()
	restored.free()


func test_attribute_upgrade_spends_names_and_raises_level() -> void:
	var state = GameStateScript.new()
	state.player_names = 1000
	var cost: int = state.stats.level_cost()
	var vitality_before: int = state.stats.vitality
	var level_before: int = state.stats.level

	assert_true(state.upgrade_attribute(&"vitality"), "La mejora con Nombres suficientes debe funcionar.")
	assert_eq(state.stats.vitality, vitality_before + 1)
	assert_eq(state.stats.level, level_before + 1)
	assert_eq(state.player_names, 1000 - cost)

	state.player_names = 0
	assert_false(state.upgrade_attribute(&"strength"), "Sin Nombres no se puede mejorar.")
	state.free()


func test_inventory_add_remove() -> void:
	var state = GameStateScript.new()
	state.inventory.clear()
	state.add_item(&"name_shard", 2)
	assert_eq(state.item_count(&"name_shard"), 2)
	assert_true(state.remove_item(&"name_shard", 1))
	assert_eq(state.item_count(&"name_shard"), 1)
	assert_false(state.remove_item(&"name_shard", 2))
	state.free()


func test_npc_quest_progression() -> void:
	var state = GameStateScript.new()
	state.inventory.clear()

	NPCLibrary.talk(&"cartografo", state)
	assert_eq(state.quest_stage(&"campana_rota"), 0, "El Cartógrafo debe iniciar la misión.")

	state.acquire_item(&"badajo")
	NPCLibrary.talk(&"cartografo", state)
	assert_eq(state.quest_stage(&"campana_rota"), 1, "El Badajo debe avanzar la misión.")
	assert_true(state.item_count(&"name_shard") >= 1, "La misión debe dar un Fragmento de Nombre.")

	state.mark_boss_defeated(&"sepulturero")
	NPCLibrary.talk(&"cartografo", state)
	assert_eq(state.quest_stage(&"campana_rota"), 2, "El jefe derrotado debe avanzar la misión.")
	state.free()
