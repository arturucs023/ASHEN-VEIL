class_name LevelMap
extends RefCounted

## Pure map assembly: composes room templates and carves doors only for the
## connections declared in LevelLayout. Keeping this separate makes the level
## topology testable without instantiating scenes.

const TILE_SIZE := 16
const ROOM_WIDTH := LevelLayout.ROOM_WIDTH
const ROOM_HEIGHT := LevelLayout.ROOM_HEIGHT
const MAP_WIDTH := LevelLayout.GRID_COLS * ROOM_WIDTH
const MAP_HEIGHT := LevelLayout.GRID_ROWS * ROOM_HEIGHT


static func build(region_id: StringName = &"marchitas") -> Array[String]:
	var rows: Array[String] = []
	for _y in range(MAP_HEIGHT):
		rows.append("#".repeat(MAP_WIDTH))

	var rooms_by_id := _index_rooms(region_id)
	for room in LevelLayout.get_rooms(region_id):
		var origin := room_origin(room)
		var template := RoomLibrary.build(room["template"] as StringName)
		for y in range(ROOM_HEIGHT):
			var line := template[y]
			for x in range(ROOM_WIDTH):
				set_cell(rows, origin.x + x, origin.y + y, line[x])

	for connection in LevelLayout.get_connections(region_id):
		carve_connection(rows, connection, rooms_by_id)

	return rows


static func room_origin(room: Dictionary) -> Vector2i:
	return Vector2i(int(room["col"]) * ROOM_WIDTH, int(room["row"]) * ROOM_HEIGHT)


static func set_cell(rows: Array[String], x: int, y: int, value: String) -> void:
	if x < 0 or y < 0 or x >= MAP_WIDTH or y >= MAP_HEIGHT:
		return
	var row := rows[y]
	rows[y] = row.substr(0, x) + value + row.substr(x + 1)


static func cell_at(rows: Array[String], x: int, y: int) -> String:
	if x < 0 or y < 0 or x >= MAP_WIDTH or y >= MAP_HEIGHT:
		return "#"
	return rows[y][x]


static func carve_connection(rows: Array[String], connection: Dictionary, rooms_by_id: Dictionary) -> void:
	var room_a := rooms_by_id.get(connection["a"], {}) as Dictionary
	var room_b := rooms_by_id.get(connection["b"], {}) as Dictionary
	if room_a.is_empty() or room_b.is_empty():
		return

	var a_origin := room_origin(room_a)
	var b_origin := room_origin(room_b)

	if a_origin.y == b_origin.y:
		var left := room_a if a_origin.x < b_origin.x else room_b
		var right := room_b if left == room_a else room_a
		var left_origin := room_origin(left)
		var right_origin := room_origin(right)
		for y in range(left_origin.y + 17, left_origin.y + 20):
			set_cell(rows, left_origin.x + ROOM_WIDTH - 1, y, ".")
			set_cell(rows, right_origin.x, y, ".")
	elif a_origin.x == b_origin.x:
		var upper := room_a if a_origin.y < b_origin.y else room_b
		var lower := room_b if upper == room_a else room_a
		var upper_origin := room_origin(upper)
		var lower_origin := room_origin(lower)
		for x in range(upper_origin.x + 18, upper_origin.x + 22):
			for y in range(upper_origin.y + 19, upper_origin.y + ROOM_HEIGHT):
				set_cell(rows, x, y, ".")
			for y in range(lower_origin.y, lower_origin.y + 3):
				set_cell(rows, x, y, ".")


static func _index_rooms(region_id: StringName = &"marchitas") -> Dictionary:
	var rooms_by_id := {}
	for room in LevelLayout.get_rooms(region_id):
		rooms_by_id[room["id"]] = room
	return rooms_by_id
