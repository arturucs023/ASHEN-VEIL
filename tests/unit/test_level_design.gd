extends TestCase

## Structural tests for every region: room geometry, graph connectivity,
## doors, spawn placement, entry points and scene registration.


func test_room_library_is_valid() -> void:
	var errors := RoomLibrary.validate()
	assert_true(errors.is_empty(), "RoomLibrary inválido: %s" % str(errors))


func test_region_registry_is_complete() -> void:
	for region_id in RegionLibrary.all_ids():
		var region := RegionLibrary.get_region(region_id)
		assert_false(region.is_empty(), "Región sin datos: %s" % region_id)
		assert_true(RegionLibrary.name_for(region_id) != "", "Región sin nombre: %s" % region_id)
		assert_true(ResourceLoader.exists(RegionLibrary.scene_for(region_id)), "Falta la escena de %s" % region_id)
		assert_false(LevelLayout.get_rooms(region_id).is_empty(), "Región sin salas: %s" % region_id)


func test_marchitas_slice_size() -> void:
	var rooms := LevelLayout.get_rooms(&"marchitas")
	assert_true(rooms.size() >= 12, "El vertical slice necesita al menos 12 salas.")
	assert_true(rooms.size() <= 18, "El vertical slice no debe superar 18 salas.")


func test_all_region_graphs_are_valid_and_connected() -> void:
	var total_rooms := 0
	var global_ids := {}
	for region_id in RegionLibrary.all_ids():
		var rooms := LevelLayout.get_rooms(region_id)
		var connections := LevelLayout.get_connections(region_id)
		total_rooms += rooms.size()

		var ids := {}
		var positions := {}
		for room in rooms:
			var room_id: StringName = room["id"]
			assert_false(ids.has(room_id), "Id duplicado en %s: %s" % [region_id, room_id])
			assert_false(global_ids.has(room_id), "Id de sala repetido entre regiones: %s" % room_id)
			global_ids[room_id] = true
			ids[room_id] = true

			var col := int(room["col"])
			var row := int(room["row"])
			assert_true(col >= 0 and col < LevelLayout.GRID_COLS, "Columna fuera de rango en %s" % room_id)
			assert_true(row >= 0 and row < LevelLayout.GRID_ROWS, "Fila fuera de rango en %s" % room_id)
			var key := Vector2i(col, row)
			assert_false(positions.has(key), "Dos salas comparten celda en %s: %s" % [region_id, key])
			positions[key] = true

		for connection in connections:
			var a: StringName = connection["a"]
			var b: StringName = connection["b"]
			assert_true(ids.has(a), "Conexión con sala inexistente %s en %s" % [a, region_id])
			assert_true(ids.has(b), "Conexión con sala inexistente %s en %s" % [b, region_id])
			if ids.has(a) and ids.has(b):
				var room_a := LevelLayout.get_room(region_id, a)
				var room_b := LevelLayout.get_room(region_id, b)
				var delta := absi(int(room_a["col"]) - int(room_b["col"])) + absi(int(room_a["row"]) - int(room_b["row"]))
				assert_eq(delta, 1, "Salas no adyacentes conectadas en %s: %s <-> %s" % [region_id, a, b])

		if not rooms.is_empty():
			var reachable := _reachable(region_id, rooms[0]["id"])
			assert_eq(reachable.size(), rooms.size(), "Grafo desconectado en %s" % region_id)

	assert_true(total_rooms >= 30, "El mundo completo debe superar 30 salas; hay %d." % total_rooms)


func test_required_entity_types_exist() -> void:
	var marchitas_types := _spawn_types(&"marchitas")
	for required in [&"player", &"enemy", &"boss", &"checkpoint", &"npc", &"weapon", &"armor", &"shortcut", &"region_door"]:
		assert_true(marchitas_types.has(required), "Falta un spawn de tipo %s en marchitas" % required)

	for region_id in RegionLibrary.all_ids():
		var types := _spawn_types(region_id)
		assert_true(types.has(&"checkpoint"), "La región %s no tiene checkpoint." % region_id)
		assert_true(types.has(&"region_door"), "La región %s no tiene puerta de región." % region_id)


func test_hub_links_every_region() -> void:
	var targets := {}
	for room in LevelLayout.get_rooms(&"hub"):
		for spawn in room["spawns"]:
			if spawn["type"] == &"region_door":
				targets[spawn["target"]] = true

	for region_id in RegionLibrary.all_ids():
		if region_id == &"hub":
			continue
		assert_true(targets.has(region_id), "El hub no tiene puerta a %s." % region_id)


func test_region_entry_points_exist() -> void:
	for region_id in RegionLibrary.all_ids():
		var entry := RegionLibrary.entry_for(region_id)
		var room := LevelLayout.get_room(region_id, entry["room"])
		assert_false(room.is_empty(), "Entrada de %s apunta a una sala inexistente." % region_id)
		if room.is_empty():
			continue
		var template := RoomLibrary.build(room["template"])
		var cell: Array = entry["cell"]
		var x := int(cell[0])
		var y := int(cell[1])
		assert_true(x >= 0 and x < RoomLibrary.WIDTH and y >= 0 and y < RoomLibrary.HEIGHT, "Entrada fuera de sala en %s" % region_id)
		if x >= 0 and x < RoomLibrary.WIDTH and y >= 0 and y < RoomLibrary.HEIGHT:
			assert_true(template[y][x] != "#", "Entrada dentro de un sólido en %s" % region_id)


func test_spawn_cells_are_inside_rooms_and_on_surfaces() -> void:
	for region_id in RegionLibrary.all_ids():
		for room in LevelLayout.get_rooms(region_id):
			var template := RoomLibrary.build(room["template"])
			for spawn in room["spawns"]:
				var cell: Array = spawn["cell"]
				var x := int(cell[0])
				var y := int(cell[1])
				assert_true(x >= 0 and x < RoomLibrary.WIDTH, "Spawn X fuera de sala en %s/%s" % [region_id, room["id"]])
				assert_true(y >= 0 and y < RoomLibrary.HEIGHT, "Spawn Y fuera de sala en %s/%s" % [region_id, room["id"]])
				if x < 0 or x >= RoomLibrary.WIDTH or y < 0 or y >= RoomLibrary.HEIGHT:
					continue

				assert_true(template[y][x] != "#", "Spawn dentro de sólido en %s/%s (%d,%d)" % [region_id, room["id"], x, y])

				var flying: bool = spawn["type"] == &"enemy" and spawn.get("enemy", &"") == &"cuervo"
				if not flying and y + 1 < RoomLibrary.HEIGHT:
					var below := template[y + 1][x]
					assert_true(below == "#" or below == "=", "Spawn sin superficie en %s/%s (%d,%d)" % [region_id, room["id"], x, y])


func test_room_platforms_are_reachable_from_the_floor() -> void:
	for room_id in RoomLibrary.DEFS.keys():
		var rows := RoomLibrary.build(room_id as StringName)
		var surfaces := _surfaces(rows)
		var reachable := {}
		var queue: Array[Dictionary] = []

		for surface in surfaces:
			if int(surface["y"]) >= RoomLibrary.FLOOR_ROW:
				reachable[_surface_key(surface)] = true
				queue.append(surface)

		while not queue.is_empty():
			var current: Dictionary = queue.pop_front()
			for candidate in surfaces:
				var key := _surface_key(candidate)
				if reachable.has(key):
					continue
				if not _can_traverse(current, candidate):
					continue
				reachable[key] = true
				queue.append(candidate)

		for surface in surfaces:
			if int(surface["x1"]) - int(surface["x0"]) < 1:
				continue
			assert_true(reachable.has(_surface_key(surface)), "Plataforma inalcanzable en %s: %s" % [room_id, surface])


func _surfaces(rows: PackedStringArray) -> Array[Dictionary]:
	var surfaces: Array[Dictionary] = []
	for y in range(1, RoomLibrary.HEIGHT):
		var x := 0
		while x < RoomLibrary.WIDTH:
			var cell := rows[y][x]
			var is_surface := (cell == "#" or cell == "=") and rows[y - 1][x] != "#" and rows[y - 1][x] != "="
			if not is_surface:
				x += 1
				continue
			var start := x
			while x < RoomLibrary.WIDTH and rows[y][x] == cell and rows[y - 1][x] != "#" and rows[y - 1][x] != "=":
				x += 1
			surfaces.append({"y": y, "x0": start, "x1": x - 1})
	return surfaces


func _surface_key(surface: Dictionary) -> String:
	return "%d:%d:%d" % [surface["y"], surface["x0"], surface["x1"]]


func _can_traverse(from_surface: Dictionary, to_surface: Dictionary) -> bool:
	var from_y := int(from_surface["y"])
	var to_y := int(to_surface["y"])
	var gap := maxi(0, maxi(int(from_surface["x0"]), int(to_surface["x0"])) - mini(int(from_surface["x1"]), int(to_surface["x1"])) - 1)
	if gap > 4:
		return false
	if to_y < from_y:
		return from_y - to_y <= 3
	return true
	for region_id in RegionLibrary.all_ids():
		var rows := LevelMap.build(region_id)
		assert_eq(rows.size(), LevelMap.MAP_HEIGHT, "Alto incorrecto en %s" % region_id)
		for y in range(rows.size()):
			assert_eq(rows[y].length(), LevelMap.MAP_WIDTH, "Fila %d con ancho incorrecto en %s" % [y, region_id])


func test_assembled_maps_have_correct_dimensions() -> void:
	for region_id in RegionLibrary.all_ids():
		var rows := LevelMap.build(region_id)
		assert_eq(rows.size(), LevelMap.MAP_HEIGHT, "Alto incorrecto en %s" % region_id)
		for y in range(rows.size()):
			assert_eq(rows[y].length(), LevelMap.MAP_WIDTH, "Fila %d con ancho incorrecto en %s" % [y, region_id])


func test_connected_rooms_have_open_doors() -> void:
	for region_id in RegionLibrary.all_ids():
		var rows := LevelMap.build(region_id)
		for connection in LevelLayout.get_connections(region_id):
			var room_a := LevelLayout.get_room(region_id, connection["a"])
			var room_b := LevelLayout.get_room(region_id, connection["b"])
			var a_origin := LevelMap.room_origin(room_a)
			var b_origin := LevelMap.room_origin(room_b)
			if a_origin.y == b_origin.y:
				var left := room_a if a_origin.x < b_origin.x else room_b
				var right := room_b if left == room_a else room_a
				var left_origin := LevelMap.room_origin(left)
				var right_origin := LevelMap.room_origin(right)
				for y in range(left_origin.y + 17, left_origin.y + 20):
					assert_true(LevelMap.cell_at(rows, left_origin.x + LevelLayout.ROOM_WIDTH - 1, y) != "#", "Puerta oeste cerrada en %s" % region_id)
					assert_true(LevelMap.cell_at(rows, right_origin.x, y) != "#", "Puerta este cerrada en %s" % region_id)
			elif a_origin.x == b_origin.x:
				var upper := room_a if a_origin.y < b_origin.y else room_b
				var lower := room_b if upper == room_a else room_a
				var upper_origin := LevelMap.room_origin(upper)
				var lower_origin := LevelMap.room_origin(lower)
				for x in range(upper_origin.x + 18, upper_origin.x + 22):
					assert_true(LevelMap.cell_at(rows, x, upper_origin.y + LevelLayout.ROOM_HEIGHT - 1) != "#", "Puerta superior cerrada en %s" % region_id)
					assert_true(LevelMap.cell_at(rows, x, lower_origin.y) != "#", "Puerta inferior cerrada en %s" % region_id)


func test_unconnected_adjacent_rooms_remain_sealed() -> void:
	if LevelLayout.are_connected(&"marchitas", &"claustro", &"refugio"):
		return

	var rows := LevelMap.build(&"marchitas")
	var claustro := LevelLayout.get_room(&"marchitas", &"claustro")
	var refugio := LevelLayout.get_room(&"marchitas", &"refugio")
	var upper_origin := LevelMap.room_origin(refugio)
	var lower_origin := LevelMap.room_origin(claustro)
	for x in range(upper_origin.x + 18, upper_origin.x + 22):
		assert_eq(LevelMap.cell_at(rows, x, upper_origin.y + LevelLayout.ROOM_HEIGHT - 1), "#", "Sala superior no conectada tiene hueco")
		assert_eq(LevelMap.cell_at(rows, x, lower_origin.y), "#", "Sala inferior no conectada tiene hueco")


func _reachable(region_id: StringName, start: StringName) -> Dictionary:
	var adjacency := {}
	for room in LevelLayout.get_rooms(region_id):
		adjacency[room["id"]] = []
	for connection in LevelLayout.get_connections(region_id):
		(adjacency[connection["a"]] as Array).append(connection["b"])
		(adjacency[connection["b"]] as Array).append(connection["a"])

	var visited := {start: true}
	var queue: Array[StringName] = [start]
	while not queue.is_empty():
		var current: StringName = queue.pop_front()
		for neighbor in adjacency.get(current, []) as Array:
			var next_id: StringName = neighbor
			if not visited.has(next_id):
				visited[next_id] = true
				queue.append(next_id)
	return visited


func _spawn_types(region_id: StringName) -> Dictionary:
	var types := {}
	for room in LevelLayout.get_rooms(region_id):
		for spawn in room["spawns"]:
			types[spawn["type"]] = true
	return types
