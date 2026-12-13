class_name MapView
extends Control

## Schematic map of the room graph. Only visited rooms are revealed, preserving
## exploration while still helping orientation.

const CELL := Vector2(102.0, 62.0)
const ORIGIN := Vector2(10.0, 12.0)


func _process(_delta: float) -> void:
	if visible:
		queue_redraw()


func _draw() -> void:
	var game_state := get_node_or_null("/root/GameState")
	var current: StringName = game_state.current_room if game_state != null else &""
	var visited: Array = game_state.visited_rooms if game_state != null else []
	var region_id: StringName = game_state.current_region if game_state != null else RegionLibrary.DEFAULT_REGION
	var rooms := LevelLayout.get_rooms(region_id)
	var connections := LevelLayout.get_connections(region_id)

	# Connections first, so room boxes sit on top.
	for connection in connections:
		var room_a := LevelLayout.get_room(region_id, connection["a"])
		var room_b := LevelLayout.get_room(region_id, connection["b"])
		if room_a.is_empty() or room_b.is_empty():
			continue
		if not _is_revealed(room_a, visited, current) or not _is_revealed(room_b, visited, current):
			continue
		draw_line(_room_center(room_a), _room_center(room_b), Color(0.35, 0.33, 0.3, 1.0), 1.0)

	for room in rooms:
		if not _is_revealed(room, visited, current):
			continue
		var rect := _room_rect(room)
		var is_current: bool = room["id"] == current
		var fill := Color(0.16, 0.15, 0.17, 1.0) if not is_current else Color(0.24, 0.2, 0.14, 1.0)
		draw_rect(rect, fill)
		draw_rect(rect, Color(0.82, 0.72, 0.45, 1.0) if is_current else Color(0.42, 0.4, 0.36, 1.0), false, 1.0)
		var short_name := str(room["name"]).substr(0, 14)
		draw_string(ThemeDB.fallback_font, rect.position + Vector2(4, 13), short_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.8, 0.76, 0.68, 1.0))
		if room["id"] == &"capilla":
			draw_circle(rect.position + rect.size - Vector2(8, 8), 3.0, Color(0.78, 0.62, 0.28, 1.0))
		if is_current:
			draw_circle(rect.position + rect.size - Vector2(8, 8), 2.0, Color(0.9, 0.3, 0.25, 1.0))


func _is_revealed(room: Dictionary, visited: Array, current: StringName) -> bool:
	return visited.has(room["id"]) or room["id"] == current


func _room_rect(room: Dictionary) -> Rect2:
	var col := int(room["col"])
	var row := int(room["row"])
	return Rect2(ORIGIN + Vector2(col * CELL.x, row * CELL.y), CELL - Vector2(8, 8))


func _room_center(room: Dictionary) -> Vector2:
	return _room_rect(room).get_center()
