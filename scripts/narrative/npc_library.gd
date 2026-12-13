class_name NPCLibrary
extends RefCounted

## Data-driven NPC conversations. Talking can advance quests and grant rewards;
## this keeps individual NPC scenes free of duplicated progression logic.

static func display_name(npc_id: StringName) -> String:
	match npc_id:
		&"cartografo":
			return "El Cartógrafo Ciego"
		&"monja":
			return "La Monja sin Boca"
		&"herrero":
			return "El Herrero de Nombres"
		&"eco":
			return "Eco de los Veedores"
	return String(npc_id)


static func tint_for(npc_id: StringName) -> Color:
	match npc_id:
		&"monja":
			return Color(0.85, 0.78, 0.92, 1.0)
		&"herrero":
			return Color(0.95, 0.72, 0.48, 1.0)
		&"eco":
			return Color(0.78, 0.88, 0.95, 1.0)
	return Color.WHITE


static func talk(npc_id: StringName, game_state: Node) -> Dictionary:
	match npc_id:
		&"cartografo":
			return _cartografo(game_state)
		&"monja":
			return _monja(game_state)
		&"herrero":
			return _herrero(game_state)
		&"eco":
			return _eco(game_state)
	return {}


static func _entry(speaker: String, lines: Array[String]) -> Dictionary:
	return {"speaker": speaker, "lines": lines}


static func _cartografo(game_state: Node) -> Dictionary:
	if game_state == null:
		return _entry("El Cartógrafo Ciego", ["El Velo no borra las cosas. Borra el nombre que las sostenía."])

	var stage: int = game_state.quest_stage(&"campana_rota")
	if stage < 0:
		game_state.start_quest(&"campana_rota")
		return _entry("El Cartógrafo Ciego", [
			"El Velo no borra las cosas. Borra el nombre que las sostenía.",
			"Busca el Badajo de la Campana en la Cripta del Badajo. Si aún suena, aún recuerda.",
		])

	if stage == 0 and game_state.has_item(&"badajo"):
		game_state.set_quest_stage(&"campana_rota", 1)
		game_state.add_item(&"name_shard", 1)
		return _entry("El Cartógrafo Ciego", [
			"Ese Badajo... lo reconozco. Golpea el aire como si aún esperara una campana.",
			"Toma este Fragmento de Nombre. En una Campana podrás reforzar tu arma con él.",
		])

	if stage == 1 and game_state.is_boss_defeated(&"sepulturero"):
		game_state.set_quest_stage(&"campana_rota", 2)
		game_state.add_names(50)
		return _entry("El Cartógrafo Ciego", [
			"El Sepulturero ha caído. Su pala ya no cava más nombres.",
			"Toma estos Nombres. No son míos; llevan demasiado tiempo esperando dueño.",
		])

	if stage == 2 and game_state.is_boss_defeated(&"primer_veedor"):
		game_state.set_quest_stage(&"campana_rota", 3)
		return _entry("El Cartógrafo Ciego", [
			"Has llegado al final del mapa. Yo no puedo dibujar lo que viene ahora.",
			"Decide tú: devolver los nombres o dejar que la ceniza termine su trabajo.",
		])

	return _entry("El Cartógrafo Ciego", [
		"Los mapas no mienten. Los nombres sí.",
		"La Campana Hueca sigue en el Santuario. Si la tocas, escucha antes lo que tiene que decir.",
	])


static func _monja(game_state: Node) -> Dictionary:
	if game_state == null:
		return _entry("La Monja sin Boca", ["..."])
	var stage: int = game_state.quest_stage(&"nombre_perdido")
	if stage < 0:
		game_state.start_quest(&"nombre_perdido")
		return _entry("La Monja sin Boca", [
			"No tengo boca para rezar, pero aún puedo escuchar.",
			"La Abadesa guarda un nombre que debería estar muerto. Si la derrotas, tráelo de vuelta.",
		])
	if stage == 0 and game_state.is_boss_defeated(&"abadesa"):
		game_state.set_quest_stage(&"nombre_perdido", 1)
		game_state.add_item(&"name_wax", 2)
		return _entry("La Monja sin Boca", [
			"La Abadesa ha callado. El nombre que guardaba ya no duele.",
			"Toma esta Cera de Nombre. Úsala cuando tu vida sea solo una palabra a punto de borrarse.",
		])
	return _entry("La Monja sin Boca", ["Reza sin boca. Yo escucho sin nombre."])


static func _herrero(game_state: Node) -> Dictionary:
	if game_state == null:
		return _entry("El Herrero de Nombres", ["El hierro recuerda. Los nombres olvidan."])
	if not bool(game_state.get_world_flag(&"herrero_gift", false)):
		game_state.set_world_flag(&"herrero_gift", true)
		game_state.add_item(&"name_shard", 1)
		return _entry("El Herrero de Nombres", [
			"Un arma no se rompe cuando se dobla. Se rompe cuando olvida para qué fue forjada.",
			"Toma un Fragmento de Nombre. En una Campana podrás devolverle parte de su memoria.",
		])
	return _entry("El Herrero de Nombres", ["El fuego no purifica. Solo hace visible lo que ya estaba ahí."])


static func _eco(game_state: Node) -> Dictionary:
	if game_state == null:
		return _entry("Eco de los Veedores", ["..."])
	var stage: int = game_state.quest_stage(&"ultimo_eco")
	if stage < 0:
		game_state.start_quest(&"ultimo_eco")
		return _entry("Eco de los Veedores", [
			"El Primer Veedor aún guarda la Campana Hueca.",
			"Cuando caiga, el Velo pedirá una decisión. No hay respuesta que no cueste algo.",
		])
	if stage == 0 and game_state.is_boss_defeated(&"primer_veedor"):
		game_state.set_quest_stage(&"ultimo_eco", 1)
		return _entry("Eco de los Veedores", [
			"Lo has hecho. La Campana está muda y despierta a la vez.",
			"Contempla el altar. Elige qué nombre merece seguir existiendo.",
		])
	return _entry("Eco de los Veedores", ["Los ecos no son recuerdos. Son lo que queda cuando el recuerdo se cansa."])
