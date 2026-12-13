extends SceneTree

## SVG source for the boss arena background (gothic stone hall), based on the
## reference art supplied for El Sepulturero. Rasterized to the runtime PNG by
## Godot and snapped to a fixed palette.

const OUT := "res://assets/art/environment/bg_boss_arena.png"

const PALETTE: Array[String] = [
	"#080709", "#0e0c11", "#15121a", "#1d1924", "#282230", "#352c3c",
	"#463a4a", "#5a4a58", "#73606a", "#8f7880", "#b09790", "#d8bfa0",
	"#c8863c", "#e8b45c", "#3a3028", "#574636",
]

const DEEP := Color("#080709")
const WALL := Color("#1d1924")
const WALL_LIGHT := Color("#282230")
const STONE := Color("#352c3c")
const STONE_LIGHT := Color("#5a4a58")
const EDGE := Color("#8f7880")
const WARM := Color("#c8863c")
const FLAME := Color("#e8b45c")
const FLOOR := Color("#15121a")


func _initialize() -> void:
	var parts: Array[String] = []
	_sky(parts)
	_wall(parts)
	_arches(parts)
	_columns(parts)
	_torches(parts)
	_floor(parts)
	_vignette(parts)
	SvgArt.rasterize(SvgArt.document(640, 360, "".join(parts)), OUT, SvgArt.palette(PALETTE))
	print("SVG boss arena generated.")
	quit(0)


func _sky(parts: Array[String]) -> void:
	for band in range(12):
		var t := float(band) / 11.0
		var color := DEEP.lerp(WALL, t * 0.5)
		parts.append(SvgArt.rect(0, band * 12, 640, 12, color))


func _wall(parts: Array[String]) -> void:
	parts.append(SvgArt.rect(0, 18, 640, 300, WALL))
	# Irregular brick courses.
	for row in range(17):
		var y := 24 + row * 17
		var offset := (row % 2) * 14
		for col in range(24):
			var x := -14 + col * 28 + offset
			var shade := STONE if (row + col) % 4 != 0 else WALL_LIGHT
			parts.append(SvgArt.rect(x, y, 26, 15, shade))
			parts.append(SvgArt.rect(x, y, 26, 1, STONE_LIGHT.darkened(0.25)))
	# Deep recesses behind the arches.
	for i in range(5):
		var x := 56 + i * 128
		parts.append(SvgArt.path("M %d 268 L %d 82 Q %d 28 %d 82 L %d 268 Z" % [
			x, x, x + 52, x + 104, x + 104,
		], DEEP))


func _arches(parts: Array[String]) -> void:
	for i in range(5):
		var x := 56 + i * 128
		_arch(parts, x, 70, 104, 198)


func _arch(parts: Array[String], x: int, y: int, width: int, height: int) -> void:
	var half := width / 2
	# Outer stone band.
	parts.append(SvgArt.path("M %d %d L %d %d Q %d %d %d %d L %d %d L %d %d L %d %d Q %d %d %d %d L %d %d Z" % [
		x, y + height, x, y + 56, x, y, x + half, y,
		x + width, y + 56, x + width, y + height,
		x + width - 10, y + height, x + width - 10, y + 58,
		x + width - 10, y + 14, x + half, y + 14,
	], STONE))
	parts.append(SvgArt.path("M %d %d Q %d %d %d %d Q %d %d %d %d Z" % [
		x + 10, y + height, x + 10, y + 14, x + half, y + 14,
		x + width - 10, y + 14, x + width - 10, y + height,
	], DEEP))
	# Arch outline highlight.
	parts.append(SvgArt.stroke_path("M %d %d Q %d %d %d %d Q %d %d %d %d" % [
		x, y + 56, x, y, x + half, y, x + width, y, x + width, y + 56,
	], STONE_LIGHT, 2.0))
	parts.append(SvgArt.line(x + half, y + 14, x + half, y + height, STONE_LIGHT.darkened(0.2), 1.0))
	# Keystone and imposts.
	parts.append(SvgArt.rect(x + half - 3, y - 4, 6, 10, EDGE))
	parts.append(SvgArt.rect(x - 4, y + 54, width + 8, 5, STONE_LIGHT))
	# Iron gate in two bays.
	for bay in range(2):
		var gx := x + 12 + bay * 42
		parts.append(SvgArt.rect(gx, y + 92, 34, height - 92, STONE.darkened(0.2)))
		for bar in range(5):
			parts.append(SvgArt.rect(gx + 3 + bar * 7, y + 92, 2, height - 92, STONE_LIGHT.darkened(0.1)))
		parts.append(SvgArt.rect(gx, y + 120, 34, 3, STONE_LIGHT))
		parts.append(SvgArt.rect(gx, y + 170, 34, 3, STONE_LIGHT))


func _columns(parts: Array[String]) -> void:
	for i in range(6):
		var x := 10 + i * 124
		_column(parts, x, 34, 300, 22)


func _column(parts: Array[String], x: int, top: int, bottom: int, width: int) -> void:
	parts.append(SvgArt.rect(x, top, width, bottom - top, STONE))
	parts.append(SvgArt.rect(x + 2, top, 4, bottom - top, STONE_LIGHT))
	parts.append(SvgArt.rect(x + width - 5, top, 4, bottom - top, WALL))
	parts.append(SvgArt.rect(x - 5, top - 6, width + 10, 10, STONE_LIGHT))
	parts.append(SvgArt.rect(x - 4, bottom - 10, width + 8, 12, STONE_LIGHT))
	for i in range(6):
		parts.append(SvgArt.rect(x + 3, top + 18 + i * 38, width - 6, 2, WALL_LIGHT))


func _torches(parts: Array[String]) -> void:
	for x in [36, 604]:
		_torch(parts, x, 128)
	for x in [180, 460]:
		_torch(parts, x, 158)


func _torch(parts: Array[String], x: int, y: int) -> void:
	parts.append(SvgArt.rect(x, y, 5, 22, Color("#574636")))
	parts.append(SvgArt.path("M %d %d L %d %d L %d %d Z" % [x - 5, y + 2, x + 10, y + 2, x + 2, y + 12], STONE_LIGHT))
	parts.append(SvgArt.ellipse(x + 2, y - 3, 3, 6, WARM))
	parts.append(SvgArt.ellipse(x + 2, y - 5, 2, 4, FLAME))
	for i in range(3):
		var alpha := 0.10 - i * 0.025
		parts.append(SvgArt.circle(x + 2, y - 4, 10 + i * 8, Color(FLAME.r, FLAME.g, FLAME.b, alpha)))


func _floor(parts: Array[String]) -> void:
	parts.append(SvgArt.rect(0, 300, 640, 60, FLOOR))
	for row in range(4):
		var y := 300 + row * 15
		var offset := (row % 2) * 18
		for col in range(20):
			var x := -18 + col * 36 + offset
			parts.append(SvgArt.rect(x, y, 34, 13, STONE.darkened(0.55 + row * 0.04)))
			parts.append(SvgArt.rect(x, y, 34, 1, STONE_LIGHT.darkened(0.35)))
	# Foreground shadow.
	for i in range(6):
		parts.append(SvgArt.rect(0, 330 + i * 5, 640, 5, Color(DEEP.r, DEEP.g, DEEP.b, 0.10 + i * 0.10)))


func _vignette(parts: Array[String]) -> void:
	for i in range(10):
		var alpha := 0.05 + i * 0.03
		parts.append(SvgArt.rect(i, i, 640 - i * 2, 1, Color(DEEP.r, DEEP.g, DEEP.b, alpha)))
		parts.append(SvgArt.rect(i, 360 - i - 1, 640 - i * 2, 1, Color(DEEP.r, DEEP.g, DEEP.b, alpha)))
		parts.append(SvgArt.rect(i, i, 1, 360 - i * 2, Color(DEEP.r, DEEP.g, DEEP.b, alpha)))
		parts.append(SvgArt.rect(640 - i - 1, i, 1, 360 - i * 2, Color(DEEP.r, DEEP.g, DEEP.b, alpha)))
