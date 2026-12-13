class_name QuestLibrary
extends RefCounted

## Lightweight narrative quests. A quest is a list of stage descriptions; the
## actual progression is stored in GameState.quest_stages.

const QUESTS := {
	&"campana_rota": {
		"title": "La Campana Rota",
		"stages": [
			"El Cartógrafo Ciego busca el Badajo de la Campana. Debe estar en la Cripta del Badajo.",
			"Lleva el Badajo al Cartógrafo.",
			"El Cartógrafo ha reconocido el nombre del arma.",
			"Has derrotado al Sepulturero. Vuelve a hablar con el Cartógrafo.",
		],
	},
	&"nombre_perdido": {
		"title": "El Nombre Perdido",
		"stages": [
			"La Monja sin Boca custodia un nombre que no puede pronunciar. Derrota a la Abadesa del Velo.",
			"La Abadesa ha caído. Vuelve con la Monja.",
		],
	},
	&"ultimo_eco": {
		"title": "El Último Eco",
		"stages": [
			"Escucha a los Veedores en el Santuario antes de tocar la Campana Hueca.",
			"El Primer Veedor ha caído. Contempla la Campana Hueca.",
		],
	},
}


static func get_quest(quest_id: StringName) -> Dictionary:
	return QUESTS.get(quest_id, {}) as Dictionary


static func title(quest_id: StringName) -> String:
	return str(get_quest(quest_id).get("title", String(quest_id)))


static func stage_text(quest_id: StringName, stage: int) -> String:
	var stages := get_quest(quest_id).get("stages", []) as Array
	if stage < 0 or stage >= stages.size():
		return ""
	return str(stages[stage])


static func stage_count(quest_id: StringName) -> int:
	return (get_quest(quest_id).get("stages", []) as Array).size()
