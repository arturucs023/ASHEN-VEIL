class_name RoomLibrary
extends RefCounted

## Hand-authored room geometry. Each room is a 40x22 tile screen with a solid
## border and floor. Platforms are one-way; solids are full collision.
## Doorways are carved later by the level assembler only for real connections.

const WIDTH := 40
const HEIGHT := 22
const FLOOR_ROW := 20

const DEFS := {
	&"entry": {
		"platforms": [[16, 17, 7, 1], [28, 14, 5, 1]],
		"solids": [],
	},
	&"corridor": {
		"platforms": [[18, 15, 5, 1]],
		"solids": [[10, 16, 2, 4], [28, 16, 2, 4]],
	},
	&"gallery": {
		"platforms": [[6, 16, 6, 1], [28, 16, 6, 1], [17, 12, 6, 1]],
		"solids": [],
	},
	&"chapel": {
		"platforms": [],
		"solids": [[15, 18, 10, 2], [13, 19, 2, 1], [25, 19, 2, 1]],
	},
	&"bridge": {
		"platforms": [[12, 17, 4, 1], [18, 14, 4, 1], [24, 17, 4, 1]],
		"solids": [[7, 18, 2, 2], [31, 18, 2, 2]],
	},
	&"shaft": {
		"platforms": [
			[4, 18, 6, 1],
			[12, 15, 6, 1],
			[20, 12, 6, 1],
			[12, 9, 6, 1],
			[20, 6, 6, 1],
			[12, 3, 6, 1],
		],
		"solids": [],
	},
	&"crypt": {
		"platforms": [[12, 15, 5, 1], [23, 15, 5, 1], [17, 11, 6, 1]],
		"solids": [[0, 8, 8, 2], [32, 8, 8, 2]],
	},
	&"refuge": {
		"platforms": [[18, 15, 4, 1]],
		"solids": [[8, 18, 4, 2], [28, 18, 4, 2]],
	},
	&"library": {
		"platforms": [[6, 16, 5, 1], [17, 13, 6, 1], [29, 16, 5, 1]],
		"solids": [[12, 18, 2, 2], [26, 18, 2, 2]],
	},
	&"balcony": {
		"platforms": [[6, 18, 5, 1], [14, 15, 5, 1], [22, 12, 5, 1], [30, 9, 5, 1]],
		"solids": [],
	},
	&"boss_arena": {
		"platforms": [[4, 15, 6, 1], [30, 15, 6, 1]],
		"solids": [],
	},
}


static func build(room_id: StringName) -> PackedStringArray:
	var cells: Array = []
	for y in range(HEIGHT):
		var row: Array[String] = []
		for x in range(WIDTH):
			var cell := "."
			if x == 0 or x == WIDTH - 1 or y == 0 or y >= FLOOR_ROW:
				cell = "#"
			row.append(cell)
		cells.append(row)

	var definition := DEFS.get(room_id, DEFS[&"entry"]) as Dictionary
	for rect in definition.get("solids", []) as Array:
		_fill(cells, rect as Array, "#")
	for rect in definition.get("platforms", []) as Array:
		_fill(cells, rect as Array, "=")

	var rows := PackedStringArray()
	for y in range(HEIGHT):
		rows.append("".join(cells[y]))
	return rows


static func _fill(cells: Array, rect: Array, value: String) -> void:
	if rect.size() != 4:
		return
	var x0 := int(rect[0])
	var y0 := int(rect[1])
	var width := int(rect[2])
	var height := int(rect[3])
	for y in range(maxi(y0, 1), mini(y0 + height, HEIGHT - 1)):
		for x in range(maxi(x0, 1), mini(x0 + width, WIDTH - 1)):
			cells[y][x] = value


static func validate() -> Array[String]:
	var errors: Array[String] = []
	for room_id in DEFS.keys():
		var rows := build(room_id as StringName)
		if rows.size() != HEIGHT:
			errors.append("%s: %d filas (esperado %d)" % [room_id, rows.size(), HEIGHT])
			continue
		for y in range(rows.size()):
			if rows[y].length() != WIDTH:
				errors.append("%s fila %d: %d columnas (esperado %d)" % [room_id, y, rows[y].length(), WIDTH])
	return errors
