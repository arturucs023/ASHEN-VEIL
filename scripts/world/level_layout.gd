class_name LevelLayout
extends RefCounted

## Room graph for the vertical slice "El Umbral de la Campana Hueca".
## Rooms live on a 5x3 grid of 40x22-tile screens. Only listed connections
## are carved, so adjacency alone does not create unintended doors.

const ROOM_WIDTH := 40
const ROOM_HEIGHT := 22
const GRID_COLS := 5
const GRID_ROWS := 3

const ROOMS := [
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
		"spawns": [{"type": &"checkpoint", "id": &"capilla", "cell": [20, 17]}],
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
		"spawns": [{"type": &"npc", "npc": &"cartografo", "cell": [20, 19]}, {"type": &"consumable", "item": &"name_wax", "cell": [12, 19]}],
	},
	{
		"id": &"sala_sellada", "name": "Sala Sellada", "template": &"corridor", "col": 0, "row": 1,
		"spawns": [{"type": &"shortcut", "id": &"atajo_umbral", "cell": [20, 19]}],
	},
	{
		"id": &"coro", "name": "Coro Vacío", "template": &"gallery", "col": 4, "row": 0,
		"spawns": [
			{"type": &"boss", "enemy": &"abadesa", "cell": [20, 19]},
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
		"spawns": [{"type": &"boss", "enemy": &"primer_veedor", "cell": [20, 19]}],
	},
	{
		"id": &"balcon", "name": "Balcón de Ceniza", "template": &"balcony", "col": 1, "row": 0,
		"spawns": [{"type": &"armor", "item": &"ashen_mantle", "cell": [32, 8]}, {"type": &"material", "item": &"name_shard", "cell": [20, 19]}],
	},
	{
		"id": &"arena", "name": "Arena del Sepulturero", "template": &"boss_arena", "col": 0, "row": 0,
		"spawns": [{"type": &"boss", "enemy": &"sepulturero", "cell": [20, 19]}],
	},
]

const CONNECTIONS := [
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


static func get_room(room_id: StringName) -> Dictionary:
	for room in ROOMS:
		if room["id"] == room_id:
			return room
	return {}


static func get_room_at(col: int, row: int) -> Dictionary:
	for room in ROOMS:
		if int(room["col"]) == col and int(room["row"]) == row:
			return room
	return {}


static func are_connected(a: StringName, b: StringName) -> bool:
	for connection in CONNECTIONS:
		if (connection["a"] == a and connection["b"] == b) or (connection["a"] == b and connection["b"] == a):
			return true
	return false


static func get_connection(a: StringName, b: StringName) -> Dictionary:
	for connection in CONNECTIONS:
		if (connection["a"] == a and connection["b"] == b) or (connection["a"] == b and connection["b"] == a):
			return connection
	return {}
