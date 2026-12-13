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

	state.free()
	restored.free()
