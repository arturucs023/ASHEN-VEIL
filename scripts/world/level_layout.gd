class_name LevelLayout
extends RefCounted

## Room graphs for every region. Rooms live on a shared 5x3 grid of 40x22-tile
## screens. Only listed connections are carved, so adjacency alone never creates
## an unintended door.

const ROOM_WIDTH := 40
const ROOM_HEIGHT := 22
const GRID_COLS := 5
const GRID_ROWS := 3

const REGION_NAMES := {
	&"hub": "El Campanario Roto",
	&"marchitas": "Las Tierras Marchitas",
	&"catedral": "La Catedral del Silencio",
	&"catacumbas": "Las Catacumbas del Olvido",
	&"bosque": "El Bosque de las Cenizas",
	&"fortaleza": "La Fortaleza Desmoronada",
	&"reino_sumergido": "El Reino Sumergido",
	&"santuario": "El Santuario Final",
}

# ---------------------------------------------------------------------------
# Hub
# ---------------------------------------------------------------------------

const ROOMS_HUB := [
	{
		"id": &"hub_campanario", "name": "El Campanario Roto", "template": &"entry", "col": 2, "row": 1,
		"spawns": [
			{"type": &"checkpoint", "id": &"hub", "cell": [12, 19]},
			{"type": &"region_door", "target": &"marchitas", "label": "Las Tierras Marchitas", "cell": [4, 19]},
			{"type": &"region_door", "target": &"catedral", "label": "La Catedral del Silencio", "cell": [8, 19]},
			{"type": &"region_door", "target": &"catacumbas", "label": "Las Catacumbas del Olvido", "cell": [16, 19]},
			{"type": &"region_door", "target": &"bosque", "label": "El Bosque de las Cenizas", "cell": [20, 19]},
			{"type": &"region_door", "target": &"fortaleza", "label": "La Fortaleza Desmoronada", "cell": [24, 19]},
			{"type": &"region_door", "target": &"reino_sumergido", "label": "El Reino Sumergido", "cell": [28, 19]},
			{"type": &"region_door", "target": &"santuario", "label": "El Santuario Final", "cell": [32, 19]},
			{"type": &"npc", "npc": &"cartografo", "cell": [36, 19]},
			{"type": &"npc", "npc": &"herrero", "cell": [34, 19]},
		],
	},
]

# ---------------------------------------------------------------------------
# Las Tierras Marchitas (vertical slice)
# ---------------------------------------------------------------------------

const ROOMS_MARCHITAS := [
	{
		"id": &"umbral", "name": "El Umbral", "template": &"entry", "col": 0, "row": 2,
		"spawns": [{"type": &"player", "cell": [4, 19]}],
	},
	{
		"id": &"claustro", "name": "Claustro de Ceniza", "template": &"corridor", "col": 1, "row": 2,
		"spawns": [{"type": &"enemy", "enemy": &"peregrino", "cell": [24, 19]}],
	},
	{
		"id": &"galeria", "name": "Galería de los Sin Nombre", "template": &"gallery", "col": 2, "row": 2,
		"spawns": [
			{"type": &"enemy", "enemy": &"peregrino", "cell": [12, 19]},
			{"type": &"enemy", "enemy": &"cuervo", "cell": [20, 10]},
		],
	},
	{
		"id": &"capilla", "name": "Capilla de la Campana", "template": &"chapel", "col": 3, "row": 2,
		"spawns": [
			{"type": &"checkpoint", "id": &"capilla", "cell": [20, 17]},
			{"type": &"region_door", "target": &"hub", "label": "El Campanario Roto", "cell": [8, 19]},
			{"type": &"inscription", "inscription": &"capilla_01", "cell": [30, 19]},
		],
	},
	{
		"id": &"puente", "name": "Puente de Hueso", "template": &"bridge", "col": 4, "row": 2,
		"spawns": [
			{"type": &"enemy", "enemy": &"cuervo", "cell": [14, 10]},
			{"type": &"enemy", "enemy": &"cuervo", "cell": [26, 10]},
		],
	},
	{
		"id": &"torre", "name": "Torre Inclinada", "template": &"shaft", "col": 4, "row": 1,
		"spawns": [{"type": &"enemy", "enemy": &"peregrino", "cell": [20, 19]}],
	},
	{
		"id": &"cruce", "name": "Cruce de Ecos", "template": &"corridor", "col": 3, "row": 1,
		"spawns": [
			{"type": &"enemy", "enemy": &"peregrino", "cell": [30, 19]},
			{"type": &"enemy", "enemy": &"cuervo", "cell": [12, 12]},
		],
	},
	{
		"id": &"cripta", "name": "Cripta del Badajo", "template": &"crypt", "col": 2, "row": 1,
		"spawns": [
			{"type": &"enemy", "enemy": &"cuervo", "cell": [14, 12]},
			{"type": &"enemy", "enemy": &"cuervo", "cell": [26, 12]},
			{"type": &"weapon", "item": &"badajo", "cell": [20, 10]},
		],
	},
	{
		"id": &"refugio", "name": "Refugio del Cartógrafo", "template": &"refuge", "col": 1, "row": 1,
		"spawns": [
			{"type": &"npc", "npc": &"cartografo", "cell": [20, 19]},
			{"type": &"consumable", "item": &"name_wax", "cell": [12, 19]},
		],
	},
	{
		"id": &"sala_sellada", "name": "Sala Sellada", "template": &"corridor", "col": 0, "row": 1,
		"spawns": [{"type": &"shortcut", "id": &"atajo_umbral", "cell": [20, 19]}],
	},
	{
		"id": &"coro", "name": "Coro Vacío", "template": &"gallery", "col": 4, "row": 0,
		"spawns": [
			{"type": &"enemy", "enemy": &"peregrino", "cell": [12, 19]},
			{"type": &"enemy", "enemy": &"cuervo", "cell": [20, 10]},
			{"type": &"enemy", "enemy": &"coro_mudo", "cell": [28, 19]},
		],
	},
	{
		"id": &"nave", "name": "Nave de los Legados", "template": &"library", "col": 3, "row": 0,
		"spawns": [
			{"type": &"enemy", "enemy": &"peregrino", "cell": [20, 19]},
			{"type": &"enemy", "enemy": &"cuervo", "cell": [10, 12]},
			{"type": &"enemy", "enemy": &"cuervo", "cell": [30, 12]},
			{"type": &"enemy", "enemy": &"coro_mudo", "cell": [30, 19]},
		],
	},
	{
		"id": &"campanario", "name": "Campanario Menor", "template": &"shaft", "col": 2, "row": 0,
		"spawns": [
			{"type": &"enemy", "enemy": &"cuervo", "cell": [20, 10]},
			{"type": &"enemy", "enemy": &"peregrino", "cell": [20, 19]},
		],
	},
	{
		"id": &"balcon", "name": "Balcón de Ceniza", "template": &"balcony", "col": 1, "row": 0,
		"spawns": [
			{"type": &"armor", "item": &"ashen_mantle", "cell": [32, 8]},
			{"type": &"material", "item": &"name_shard", "cell": [20, 19]},
		],
	},
	{
		"id": &"arena", "name": "Arena del Sepulturero", "template": &"boss_arena", "col": 0, "row": 0,
		"spawns": [{"type": &"boss", "enemy": &"sepulturero", "cell": [20, 19]}],
	},
]

const CONNECTIONS_MARCHITAS := [
	{"a": &"umbral", "b": &"claustro"},
	{"a": &"claustro", "b": &"galeria"},
	{"a": &"galeria", "b": &"capilla"},
	{"a": &"capilla", "b": &"puente"},
	{"a": &"puente", "b": &"torre"},
	{"a": &"torre", "b": &"cruce"},
	{"a": &"cruce", "b": &"cripta"},
	{"a": &"cripta", "b": &"refugio"},
	{"a": &"refugio", "b": &"sala_sellada"},
	{"a": &"sala_sellada", "b": &"umbral", "shortcut": &"atajo_umbral"},
	{"a": &"torre", "b": &"coro"},
	{"a": &"coro", "b": &"nave"},
	{"a": &"nave", "b": &"campanario"},
	{"a": &"campanario", "b": &"balcon"},
	{"a": &"balcon", "b": &"arena"},
]

# ---------------------------------------------------------------------------
# La Catedral del Silencio
# ---------------------------------------------------------------------------

const ROOMS_CATEDRAL := [
	{
		"id": &"atrio_catedral", "name": "Atrio de la Catedral", "template": &"entry", "col": 0, "row": 2,
		"spawns": [
			{"type": &"region_door", "target": &"hub", "label": "El Campanario Roto", "cell": [4, 19]},
			{"type": &"checkpoint", "id": &"catedral", "cell": [20, 19]},
			{"type": &"npc", "npc": &"monja", "cell": [12, 19]},
			{"type": &"inscription", "inscription": &"catedral_01", "cell": [30, 19]},
		],
	},
	{
		"id": &"nave_catedral", "name": "Nave de los Vitrales", "template": &"gallery", "col": 1, "row": 2,
		"spawns": [
			{"type": &"enemy", "enemy": &"peregrino", "cell": [12, 19]},
			{"type": &"enemy", "enemy": &"coro_mudo", "cell": [28, 19]},
		],
	},
	{
		"id": &"coro_alto", "name": "Coro Alto", "template": &"shaft", "col": 2, "row": 2,
		"spawns": [{"type": &"enemy", "enemy": &"cuervo", "cell": [20, 10]}],
	},
	{
		"id": &"capilla_abadesa", "name": "Capilla del Velo", "template": &"boss_arena", "col": 3, "row": 2,
		"spawns": [{"type": &"boss", "enemy": &"abadesa", "cell": [20, 19]}],
	},
	{
		"id": &"cripta_vitral", "name": "Cripta de los Vitrales", "template": &"crypt", "col": 1, "row": 1,
		"spawns": [
			{"type": &"material", "item": &"name_shard", "cell": [20, 19]},
			{"type": &"consumable", "item": &"name_wax", "cell": [12, 19]},
		],
	},
]

const CONNECTIONS_CATEDRAL := [
	{"a": &"atrio_catedral", "b": &"nave_catedral"},
	{"a": &"nave_catedral", "b": &"coro_alto"},
	{"a": &"coro_alto", "b": &"capilla_abadesa"},
	{"a": &"nave_catedral", "b": &"cripta_vitral"},
]

# ---------------------------------------------------------------------------
# Las Catacumbas del Olvido
# ---------------------------------------------------------------------------

const ROOMS_CATACUMBAS := [
	{
		"id": &"entrada_catacumbas", "name": "Entrada de las Catacumbas", "template": &"corridor", "col": 0, "row": 2,
		"spawns": [
			{"type": &"region_door", "target": &"hub", "label": "El Campanario Roto", "cell": [4, 19]},
			{"type": &"checkpoint", "id": &"catacumbas", "cell": [20, 19]},
			{"type": &"inscription", "inscription": &"catacumbas_01", "cell": [30, 19]},
		],
	},
	{
		"id": &"galeria_huesos", "name": "Galería de Huesos", "template": &"crypt", "col": 1, "row": 2,
		"spawns": [
			{"type": &"enemy", "enemy": &"peregrino", "cell": [12, 19]},
			{"type": &"enemy", "enemy": &"cuervo", "cell": [26, 10]},
		],
	},
	{
		"id": &"pozo_olvido", "name": "Pozo del Olvido", "template": &"shaft", "col": 2, "row": 2,
		"spawns": [{"type": &"enemy", "enemy": &"coro_mudo", "cell": [20, 19]}],
	},
	{
		"id": &"sala_custodio", "name": "Sala del Custodio", "template": &"boss_arena", "col": 3, "row": 2,
		"spawns": [{"type": &"boss", "enemy": &"custodio", "cell": [20, 19]}],
	},
	{
		"id": &"camara_secreta", "name": "Cámara Secreta", "template": &"crypt", "col": 1, "row": 1,
		"spawns": [
			{"type": &"material", "item": &"name_shard", "cell": [20, 19]},
			{"type": &"consumable", "item": &"name_wax", "cell": [12, 19]},
		],
	},
]

const CONNECTIONS_CATACUMBAS := [
	{"a": &"entrada_catacumbas", "b": &"galeria_huesos"},
	{"a": &"galeria_huesos", "b": &"pozo_olvido"},
	{"a": &"pozo_olvido", "b": &"sala_custodio"},
	{"a": &"galeria_huesos", "b": &"camara_secreta"},
]

# ---------------------------------------------------------------------------
# El Bosque de las Cenizas
# ---------------------------------------------------------------------------

const ROOMS_BOSQUE := [
	{
		"id": &"linde_bosque", "name": "Linde del Bosque", "template": &"entry", "col": 0, "row": 2,
		"spawns": [
			{"type": &"region_door", "target": &"hub", "label": "El Campanario Roto", "cell": [4, 19]},
			{"type": &"checkpoint", "id": &"bosque", "cell": [20, 19]},
		],
	},
	{
		"id": &"sendero_ceniza", "name": "Sendero de Ceniza", "template": &"gallery", "col": 1, "row": 2,
		"spawns": [
			{"type": &"enemy", "enemy": &"cuervo", "cell": [12, 10]},
			{"type": &"enemy", "enemy": &"cuervo", "cell": [28, 10]},
		],
	},
	{
		"id": &"claro_corrupto", "name": "Claro Corrupto", "template": &"bridge", "col": 2, "row": 2,
		"spawns": [
			{"type": &"enemy", "enemy": &"peregrino", "cell": [16, 19]},
			{"type": &"enemy", "enemy": &"coro_mudo", "cell": [24, 19]},
		],
	},
	{
		"id": &"madre_hueca", "name": "Cámara de la Madre Hueca", "template": &"boss_arena", "col": 3, "row": 2,
		"spawns": [{"type": &"boss", "enemy": &"madre_hueca", "cell": [20, 19]}],
	},
	{
		"id": &"santuario_arbol", "name": "Santuario del Árbol", "template": &"refuge", "col": 1, "row": 1,
		"spawns": [
			{"type": &"material", "item": &"name_shard", "cell": [12, 19]},
			{"type": &"consumable", "item": &"name_wax", "cell": [34, 19]},
		],
	},
]

const CONNECTIONS_BOSQUE := [
	{"a": &"linde_bosque", "b": &"sendero_ceniza"},
	{"a": &"sendero_ceniza", "b": &"claro_corrupto"},
	{"a": &"claro_corrupto", "b": &"madre_hueca"},
	{"a": &"sendero_ceniza", "b": &"santuario_arbol"},
]

# ---------------------------------------------------------------------------
# La Fortaleza Desmoronada
# ---------------------------------------------------------------------------

const ROOMS_FORTALEZA := [
	{
		"id": &"puerta_fortaleza", "name": "Puerta de la Fortaleza", "template": &"corridor", "col": 0, "row": 2,
		"spawns": [
			{"type": &"region_door", "target": &"hub", "label": "El Campanario Roto", "cell": [4, 19]},
			{"type": &"checkpoint", "id": &"fortaleza", "cell": [20, 19]},
		],
	},
	{
		"id": &"patio_asedio", "name": "Patio de Asedio", "template": &"bridge", "col": 1, "row": 2,
		"spawns": [
			{"type": &"enemy", "enemy": &"peregrino", "cell": [14, 19]},
			{"type": &"enemy", "enemy": &"cuervo", "cell": [26, 10]},
		],
	},
	{
		"id": &"torre_ballesta", "name": "Torre de la Ballesta", "template": &"shaft", "col": 2, "row": 2,
		"spawns": [{"type": &"enemy", "enemy": &"coro_mudo", "cell": [20, 19]}],
	},
	{
		"id": &"sala_alcaide", "name": "Sala del Alcaide", "template": &"boss_arena", "col": 3, "row": 2,
		"spawns": [{"type": &"boss", "enemy": &"alcaide", "cell": [20, 19]}],
	},
	{
		"id": &"armeria", "name": "Armería", "template": &"library", "col": 2, "row": 1,
		"spawns": [
			{"type": &"material", "item": &"name_shard", "cell": [20, 19]},
			{"type": &"consumable", "item": &"name_wax", "cell": [16, 19]},
		],
	},
]

const CONNECTIONS_FORTALEZA := [
	{"a": &"puerta_fortaleza", "b": &"patio_asedio"},
	{"a": &"patio_asedio", "b": &"torre_ballesta"},
	{"a": &"torre_ballesta", "b": &"sala_alcaide"},
	{"a": &"torre_ballesta", "b": &"armeria"},
]

# ---------------------------------------------------------------------------
# El Reino Sumergido
# ---------------------------------------------------------------------------

const ROOMS_REINO := [
	{
		"id": &"orilla_ahogada", "name": "Orilla Ahogada", "template": &"entry", "col": 0, "row": 2,
		"spawns": [
			{"type": &"region_door", "target": &"hub", "label": "El Campanario Roto", "cell": [4, 19]},
			{"type": &"checkpoint", "id": &"reino", "cell": [20, 19]},
		],
	},
	{
		"id": &"galeria_acuatica", "name": "Galería Acuática", "template": &"gallery", "col": 1, "row": 2,
		"spawns": [
			{"type": &"enemy", "enemy": &"cuervo", "cell": [12, 10]},
			{"type": &"enemy", "enemy": &"coro_mudo", "cell": [28, 19]},
		],
	},
	{
		"id": &"trono_sumergido", "name": "Trono Sumergido", "template": &"boss_arena", "col": 2, "row": 2,
		"spawns": [{"type": &"boss", "enemy": &"reina", "cell": [20, 19]}],
	},
	{
		"id": &"camara_sal", "name": "Cámara de Sal", "template": &"crypt", "col": 1, "row": 1,
		"spawns": [
			{"type": &"material", "item": &"name_shard", "cell": [20, 19]},
			{"type": &"consumable", "item": &"name_wax", "cell": [12, 19]},
		],
	},
	{
		"id": &"puente_sumerido", "name": "Puente Sumergido", "template": &"bridge", "col": 2, "row": 1,
		"spawns": [{"type": &"enemy", "enemy": &"peregrino", "cell": [16, 19]}],
	},
]

const CONNECTIONS_REINO := [
	{"a": &"orilla_ahogada", "b": &"galeria_acuatica"},
	{"a": &"galeria_acuatica", "b": &"trono_sumergido"},
	{"a": &"galeria_acuatica", "b": &"camara_sal"},
	{"a": &"trono_sumergido", "b": &"puente_sumerido"},
	{"a": &"puente_sumerido", "b": &"camara_sal"},
]

# ---------------------------------------------------------------------------
# El Santuario Final
# ---------------------------------------------------------------------------

const ROOMS_SANTUARIO := [
	{
		"id": &"umbral_santuario", "name": "Umbral del Santuario", "template": &"entry", "col": 0, "row": 2,
		"spawns": [
			{"type": &"region_door", "target": &"hub", "label": "El Campanario Roto", "cell": [4, 19]},
			{"type": &"checkpoint", "id": &"santuario", "cell": [20, 19]},
			{"type": &"inscription", "inscription": &"santuario_01", "cell": [30, 19]},
		],
	},
	{
		"id": &"via_veedores", "name": "Vía de los Veedores", "template": &"gallery", "col": 1, "row": 2,
		"spawns": [
			{"type": &"enemy", "enemy": &"peregrino", "cell": [12, 19]},
			{"type": &"enemy", "enemy": &"coro_mudo", "cell": [28, 19]},
		],
	},
	{
		"id": &"sala_campana", "name": "Sala de la Campana", "template": &"chapel", "col": 2, "row": 2,
		"spawns": [
			{"type": &"consumable", "item": &"name_wax", "cell": [6, 19]},
			{"type": &"npc", "npc": &"eco", "cell": [20, 17]},
		],
	},
	{
		"id": &"santuario_interior", "name": "Santuario Interior", "template": &"boss_arena", "col": 3, "row": 2,
		"spawns": [{"type": &"boss", "enemy": &"primer_veedor", "cell": [20, 19]}],
	},
	{
		"id": &"camara_eco", "name": "Cámara del Eco", "template": &"crypt", "col": 1, "row": 1,
		"spawns": [{"type": &"material", "item": &"name_shard", "cell": [20, 19]}],
	},
]

const CONNECTIONS_SANTUARIO := [
	{"a": &"umbral_santuario", "b": &"via_veedores"},
	{"a": &"via_veedores", "b": &"sala_campana"},
	{"a": &"sala_campana", "b": &"santuario_interior"},
	{"a": &"via_veedores", "b": &"camara_eco"},
]


static func get_rooms(region_id: StringName) -> Array:
	match region_id:
		&"hub":
			return ROOMS_HUB
		&"marchitas":
			return ROOMS_MARCHITAS
		&"catedral":
			return ROOMS_CATEDRAL
		&"catacumbas":
			return ROOMS_CATACUMBAS
		&"bosque":
			return ROOMS_BOSQUE
		&"fortaleza":
			return ROOMS_FORTALEZA
		&"reino_sumergido":
			return ROOMS_REINO
		&"santuario":
			return ROOMS_SANTUARIO
	return []


static func get_connections(region_id: StringName) -> Array:
	match region_id:
		&"hub":
			return []
		&"marchitas":
			return CONNECTIONS_MARCHITAS
		&"catedral":
			return CONNECTIONS_CATEDRAL
		&"catacumbas":
			return CONNECTIONS_CATACUMBAS
		&"bosque":
			return CONNECTIONS_BOSQUE
		&"fortaleza":
			return CONNECTIONS_FORTALEZA
		&"reino_sumergido":
			return CONNECTIONS_REINO
		&"santuario":
			return CONNECTIONS_SANTUARIO
	return []


static func get_region_name(region_id: StringName) -> String:
	return str(REGION_NAMES.get(region_id, String(region_id)))


static func get_room(region_id: StringName, room_id: StringName) -> Dictionary:
	for room in get_rooms(region_id):
		if room["id"] == room_id:
			return room
	return {}


static func get_room_at(region_id: StringName, col: int, row: int) -> Dictionary:
	for room in get_rooms(region_id):
		if int(room["col"]) == col and int(room["row"]) == row:
			return room
	return {}


static func are_connected(region_id: StringName, a: StringName, b: StringName) -> bool:
	for connection in get_connections(region_id):
		if (connection["a"] == a and connection["b"] == b) or (connection["a"] == b and connection["b"] == a):
			return true
	return false


static func get_connection(region_id: StringName, a: StringName, b: StringName) -> Dictionary:
	for connection in get_connections(region_id):
		if (connection["a"] == a and connection["b"] == b) or (connection["a"] == b and connection["b"] == a):
			return connection
	return {}
