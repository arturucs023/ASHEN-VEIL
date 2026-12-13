class_name RegionLibrary
extends RefCounted

## Scene and entry-point registry for every region.

const DEFAULT_REGION := &"marchitas"

const REGIONS := {
	&"hub": {
		"name": "El Campanario Roto",
		"scene": "res://scenes/world/regions/region_hub.tscn",
		"entry_room": &"hub_campanario",
		"entry_cell": [20, 19],
	},
	&"marchitas": {
		"name": "Las Tierras Marchitas",
		"scene": "res://scenes/world/level_01.tscn",
		"entry_room": &"umbral",
		"entry_cell": [4, 19],
	},
	&"catedral": {
		"name": "La Catedral del Silencio",
		"scene": "res://scenes/world/regions/region_catedral.tscn",
		"entry_room": &"atrio_catedral",
		"entry_cell": [4, 19],
	},
	&"catacumbas": {
		"name": "Las Catacumbas del Olvido",
		"scene": "res://scenes/world/regions/region_catacumbas.tscn",
		"entry_room": &"entrada_catacumbas",
		"entry_cell": [4, 19],
	},
	&"bosque": {
		"name": "El Bosque de las Cenizas",
		"scene": "res://scenes/world/regions/region_bosque.tscn",
		"entry_room": &"linde_bosque",
		"entry_cell": [4, 19],
	},
	&"fortaleza": {
		"name": "La Fortaleza Desmoronada",
		"scene": "res://scenes/world/regions/region_fortaleza.tscn",
		"entry_room": &"puerta_fortaleza",
		"entry_cell": [4, 19],
	},
	&"reino_sumergido": {
		"name": "El Reino Sumergido",
		"scene": "res://scenes/world/regions/region_reino.tscn",
		"entry_room": &"orilla_ahogada",
		"entry_cell": [4, 19],
	},
	&"santuario": {
		"name": "El Santuario Final",
		"scene": "res://scenes/world/regions/region_santuario.tscn",
		"entry_room": &"umbral_santuario",
		"entry_cell": [4, 19],
	},
}


const REGION_TINTS := {
	&"hub": Color(0.82, 0.74, 0.58, 1.0),
	&"marchitas": Color(0.78, 0.72, 0.64, 1.0),
	&"catedral": Color(0.68, 0.62, 0.84, 1.0),
	&"catacumbas": Color(0.62, 0.68, 0.55, 1.0),
	&"bosque": Color(0.58, 0.68, 0.52, 1.0),
	&"fortaleza": Color(0.70, 0.64, 0.60, 1.0),
	&"reino_sumergido": Color(0.52, 0.68, 0.68, 1.0),
	&"santuario": Color(0.88, 0.82, 0.66, 1.0),
}


static func get_region(region_id: StringName) -> Dictionary:
	return REGIONS.get(region_id, {}) as Dictionary


static func scene_for(region_id: StringName) -> String:
	var region := get_region(region_id)
	return str(region.get("scene", REGIONS[DEFAULT_REGION]["scene"]))


static func entry_for(region_id: StringName) -> Dictionary:
	var region := get_region(region_id)
	if region.is_empty():
		region = REGIONS[DEFAULT_REGION]
	return {
		"room": region.get("entry_room", &"umbral"),
		"cell": region.get("entry_cell", [4, 19]),
	}


static func name_for(region_id: StringName) -> String:
	return str(get_region(region_id).get("name", String(region_id)))


static func all_ids() -> Array:
	return REGIONS.keys()


static func tint_for(region_id: StringName) -> Color:
	var tint: Color = REGION_TINTS.get(region_id, Color.WHITE)
	return tint
