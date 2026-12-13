extends TestCase

## Structural tests for the vertical-slice world: room geometry, room graph,
## connections, spawn placement and assembled map topology.


func test_room_library_is_valid() -> void:
	var errors := RoomLibrary.validate()
	assert_true(errors.is_empty(), "RoomLibrary inválido: %s" % str(errors))


func test_room_count_and_unique_ids() -> void:
	assert_true(LevelLayout.ROOMS.size() >= 12, "El vertical slice necesita al menos 12 salas.")
	assert_true(LevelLayout.ROOMS.size() <= 18, "El vertical slice no debe superar 18 salas.")

	var ids := {}
	for room in LevelLayout.ROOMS:
		var room_id: StringName = room["id"]
		assert_false(ids.has(room_id), "Id de sala duplicado: %s" % room_id)
		ids[room_id] = true


func test_room_grid_positions_are_unique_and_in_bounds() -> void:
	var positions := {}
	for room in LevelLayout.ROOMS:
		var col := int(room["col"])
		var row := int(room["row"])
		assert_true(col >= 0 and col < LevelLayout.GRID_COLS, "Columna fuera de rango en %s" % room["id"])
		assert_true(row >= 0 and row < LevelLayout.GRID_ROWS, "Fila fuera de rango en %s" % room["id"])
		var key := Vector2i(col, row)
		assert_false(positions.has(key), "Dos salas comparten la celda %s" % key)
		positions[key] = true


func test_connections_reference_adjacent_existing_rooms() -> void:
	var rooms := {}
	for room in LevelLayout.ROOMS:
		rooms[room["id"]] = room

	for connection in LevelLayout.CONNECTIONS:
		var a: StringName = connection["a"]
		var b: StringName = connection["b"]
		assert_true(rooms.has(a), "Conexión con sala inexistente: %s" % a)
		assert_true(rooms.has(b), "Conexión con sala inexistente: %s" % b)
		if not rooms.has(a) or not rooms.has(b):
			continue
		var room_a: Dictionary = rooms[a]
		var room_b: Dictionary = rooms[b]
		var delta := absi(int(room_a["col"]) - int(room_b["col"])) + absi(int(room_a["row"]) - int(room_b["row"]))
		assert_eq(delta, 1, "Las salas conectadas deben ser adyacentes: %s <-> %s" % [a, b])


func test_world_graph_is_fully_connected() -> void:
	var adjacency := {}
	for room in LevelLayout.ROOMS:
		adjacency[room["id"]] = []
	for connection in LevelLayout.CONNECTIONS:
		(adjacency[connection["a"]] as Array).append(connection["b"])
		(adjacency[connection["b"]] as Array).append(connection["a"])

	var visited := {&"umbral": true}
	var queue: Array[StringName] = [&"umbral"]
	while not queue.is_empty():
		var current: StringName = queue.pop_front()
		for neighbor in adjacency.get(current, []) as Array:
			var next_id: StringName = neighbor
			if not visited.has(next_id):
				visited[next_id] = true
				queue.append(next_id)

	assert_eq(visited.size(), LevelLayout.ROOMS.size(), "Todas las salas deben ser alcanzables desde El Umbral.")


func test_required_entity_types_exist() -> void:
	var types := {}
	for room in LevelLayout.ROOMS:
		for spawn in room["spawns"]:
			types[spawn["type"]] = true

	for required in [&"player", &"enemy", &"boss", &"checkpoint", &"npc", &"weapon", &"armor", &"shortcut"]:
		assert_true(types.has(required), "Falta un spawn de tipo %s" % required)


func test_spawn_cells_are_inside_rooms_and_on_surfaces() -> void:
	for room in LevelLayout.ROOMS:
		var template := RoomLibrary.build(room["template"])
		for spawn in room["spawns"]:
			var cell: Array = spawn["cell"]
			var x := int(cell[0])
			var y := int(cell[1])
			assert_true(x >= 0 and x < RoomLibrary.WIDTH, "Spawn X fuera de sala en %s" % room["id"])
			assert_true(y >= 0 and y < RoomLibrary.HEIGHT, "Spawn Y fuera de sala en %s" % room["id"])
			if x < 0 or x >= RoomLibrary.WIDTH or y < 0 or y >= RoomLibrary.HEIGHT:
				continue

			assert_true(template[y][x] != "#", "Spawn dentro de un sólido en %s (%d,%d)" % [room["id"], x, y])

			var flying: bool = spawn["type"] == &"enemy" and spawn.get("enemy", &"") == &"cuervo"
			if not flying and y + 1 < RoomLibrary.HEIGHT:
				var below := template[y + 1][x]
				assert_true(below == "#" or below == "=", "Spawn sin superficie debajo en %s (%d,%d)" % [room["id"], x, y])


func test_assembled_map_dimensions() -> void:
	var rows := LevelMap.build()
	assert_eq(rows.size(), LevelMap.MAP_HEIGHT)
	for y in range(rows.size()):
		assert_eq(rows[y].length(), LevelMap.MAP_WIDTH, "Fila %d con ancho incorrecto" % y)


func test_connected_rooms_have_open_doors() -> void:
	var rows := LevelMap.build()
	var rooms := {}
	for room in LevelLayout.ROOMS:
		rooms[room["id"]] = room

	for connection in LevelLayout.CONNECTIONS:
		var room_a: Dictionary = rooms[connection["a"]]
		var room_b: Dictionary = rooms[connection["b"]]
		var a_origin := LevelMap.room_origin(room_a)
		var b_origin := LevelMap.room_origin(room_b)
		if a_origin.y == b_origin.y:
			var left := room_a if a_origin.x < b_origin.x else room_b
			var right := room_b if left == room_a else room_a
			var left_origin := LevelMap.room_origin(left)
			var right_origin := LevelMap.room_origin(right)
			for y in range(left_origin.y + 17, left_origin.y + 20):
				assert_true(LevelMap.cell_at(rows, left_origin.x + LevelLayout.ROOM_WIDTH - 1, y) != "#", "Puerta oeste cerrada")
				assert_true(LevelMap.cell_at(rows, right_origin.x, y) != "#", "Puerta este cerrada")
		elif a_origin.x == b_origin.x:
			var upper := room_a if a_origin.y < b_origin.y else room_b
			var lower := room_b if upper == room_a else room_a
			var upper_origin := LevelMap.room_origin(upper)
			var lower_origin := LevelMap.room_origin(lower)
			for x in range(upper_origin.x + 18, upper_origin.x + 22):
				assert_true(LevelMap.cell_at(rows, x, upper_origin.y + LevelLayout.ROOM_HEIGHT - 1) != "#", "Puerta superior cerrada")
				assert_true(LevelMap.cell_at(rows, x, lower_origin.y) != "#", "Puerta inferior cerrada")


func test_unconnected_adjacent_rooms_remain_sealed() -> void:
	var rows := LevelMap.build()
	var rooms := {}
	for room in LevelLayout.ROOMS:
		rooms[room["id"]] = room

	var claustro: Dictionary = rooms[&"claustro"]
	var refugio: Dictionary = rooms[&"refugio"]
	if LevelLayout.are_connected(&"claustro", &"refugio"):
		return

	var upper_origin := LevelMap.room_origin(refugio)
	var lower_origin := LevelMap.room_origin(claustro)
	for x in range(upper_origin.x + 18, upper_origin.x + 22):
		assert_eq(LevelMap.cell_at(rows, x, upper_origin.y + LevelLayout.ROOM_HEIGHT - 1), "#", "Sala superior no conectada tiene hueco")
		assert_eq(LevelMap.cell_at(rows, x, lower_origin.y), "#", "Sala inferior no conectada tiene hueco")
