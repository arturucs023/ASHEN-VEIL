extends SceneTree

## SVG-authored environment art. Every asset is built as layered SVG source,
## rasterized by Godot, then snapped to a fixed pixel-art palette and saved as
## PNG. SVG files are source; PNG files are what the game loads.

const OUT_ENV := "res://assets/art/environment/"

var PALETTES: Dictionary = {
	&"hub": _palette("#07060a", "#121018", "#1d1820", "#2a2228", "#3a2e28", "#5a4632", "#8a6a3a", "#b08a4a", "#d8b36a", "#e8d8a8", "#4a3a2a", "#6a5a4a"),
	&"marchitas": _palette("#0a0807", "#14100d", "#1f1812", "#2a201a", "#3a2a20", "#5a3a28", "#7a4b32", "#8a5a3a", "#b07a4a", "#d8b07a", "#4a3a2a", "#6a5a4a"),
	&"catedral": _palette("#08070d", "#100e18", "#181426", "#242034", "#35304a", "#4a4066", "#6a5a8a", "#8a6ab0", "#b89ad8", "#d8c8f0", "#3a2a4a", "#5a4a6a"),
	&"catacumbas": _palette("#070806", "#0d0f0c", "#161a14", "#22281d", "#323a2a", "#4a563a", "#6a7a55", "#8a9a6a", "#b0b088", "#d0c8a0", "#2a2a22", "#4a443a"),
	&"bosque": _palette("#060806", "#0d120d", "#161e16", "#222a1e", "#323a28", "#4a5a38", "#6a7a4a", "#8a9a5a", "#b0a86a", "#d0c890", "#2a2018", "#4a3a28"),
	&"fortaleza": _palette("#070708", "#0d0e10", "#16181c", "#22242a", "#32353c", "#4a4e56", "#6a6e76", "#8a8e96", "#b0b0b0", "#d0d0d0", "#3a2a28", "#5a3a32"),
	&"reino_sumergido": _palette("#040708", "#081012", "#0e1a1c", "#162628", "#223638", "#345052", "#4a6a6a", "#6a8a88", "#8ab0a8", "#b0d0c8", "#2a3a38", "#4a5a50"),
	&"santuario": _palette("#080704", "#100e08", "#1a160c", "#282014", "#3a2e1c", "#5a4628", "#8a6a3a", "#b08a4a", "#d8b36a", "#f0e0a8", "#4a3a22", "#6a5a3a"),
}


func _initialize() -> void:
	for region_id in PALETTES.keys():
		_region_assets(region_id as StringName, PALETTES[region_id] as Dictionary)
	_prop_assets()
	_menu_background()
	print("SVG environment art generated.")
	quit(0)


static func _palette(
	deep: String,
	shadow: String,
	dark: String,
	stone: String,
	stone_light: String,
	mid: String,
	light: String,
	accent: String,
	glow: String,
	pale: String,
	warm: String,
	cool: String
) -> Dictionary:
	return {
		"deep": Color(deep),
		"shadow": Color(shadow),
		"dark": Color(dark),
		"stone": Color(stone),
		"stone_light": Color(stone_light),
		"mid": Color(mid),
		"light": Color(light),
		"accent": Color(accent),
		"glow": Color(glow),
		"pale": Color(pale),
		"warm": Color(warm),
		"cool": Color(cool),
	}


func _region_assets(region_id: StringName, palette: Dictionary) -> void:
	var colors := _color_list(palette)
	var far := _background(region_id, palette)
	SvgArt.rasterize(far, "%sbg_%s__placeholder.png" % [OUT_ENV, region_id], colors)

	var mid := _midground(region_id, palette)
	SvgArt.rasterize(mid, "%sbg_%s_mid__placeholder.png" % [OUT_ENV, region_id], colors)

	var tile := _tile(region_id, palette)
	SvgArt.rasterize(tile, "%stile_%s__placeholder.png" % [OUT_ENV, region_id], colors)


func _color_list(palette: Dictionary) -> Array[Color]:
	var result: Array[Color] = []
	for key in palette.keys():
		result.append(palette[key] as Color)
	return result


func _c(palette: Dictionary, key: String) -> Color:
	return palette.get(key, palette["stone"]) as Color


func _background(region_id: StringName, palette: Dictionary) -> String:
	var parts: Array[String] = []
	_sky(parts, palette)

	match region_id:
		&"catacumbas":
			_catacombs(parts, palette)
		&"reino_sumergido":
			_underwater(parts, palette)
		&"marchitas", &"bosque", &"fortaleza":
			_ruins(parts, palette, region_id)
		_:
			_gothic_hall(parts, palette, region_id)

	_vignette(parts, palette)
	var body := "".join(parts)
	return SvgArt.document(640, 360, body)


func _midground(region_id: StringName, palette: Dictionary) -> String:
	var parts: Array[String] = []
	var near := _c(palette, "deep")
	var edge := Color(near.r, near.g, near.b, 0.82)

	match region_id:
		&"catacumbas":
			parts.append(SvgArt.rect(0, 0, 44, 360, edge))
			parts.append(SvgArt.rect(596, 0, 44, 360, edge))
			for i in range(10):
				parts.append(SvgArt.rect(8 + (i % 2) * 12, 100 + i * 24, 10, 8, _c(palette, "stone_light")))
		&"reino_sumergido":
			parts.append(SvgArt.rect(0, 300, 640, 60, edge))
			for i in range(7):
				parts.append(SvgArt.path("M %d 360 L %d 200 L %d 360 Z" % [10 + i * 100, 22 + i * 100, 34 + i * 100], edge))
		&"bosque":
			parts.append(SvgArt.rect(0, 0, 36, 360, edge))
			parts.append(SvgArt.rect(604, 0, 36, 360, edge))
			parts.append(SvgArt.rect(0, 0, 640, 24, edge))
		&"fortaleza":
			parts.append(SvgArt.rect(0, 0, 54, 360, edge))
			parts.append(SvgArt.rect(586, 0, 54, 360, edge))
			parts.append(SvgArt.rect(0, 334, 640, 26, edge))
		_:
			parts.append(SvgArt.rect(0, 0, 46, 360, edge))
			parts.append(SvgArt.rect(594, 0, 46, 360, edge))

	var body := "".join(parts)
	return SvgArt.document(640, 360, body)


func _sky(parts: Array[String], palette: Dictionary) -> void:
	var top := _c(palette, "deep")
	var bottom := _c(palette, "mid")
	var bands := 14
	for i in range(bands):
		var t := float(i) / float(bands - 1)
		var color := top.lerp(bottom, t)
		parts.append(SvgArt.rect(0, i * 18, 640, 18, color))
	for i in range(1, bands):
		var y := i * 18
		var color_a := top.lerp(bottom, float(i - 1) / float(bands - 1))
		var color_b := top.lerp(bottom, float(i) / float(bands - 1))
		for x in range(0, 640, 2):
			parts.append(SvgArt.rect(x + (i % 2), y - 1, 1, 1, color_b if (x / 2) % 2 == 0 else color_a))


func _vignette(parts: Array[String], palette: Dictionary) -> void:
	var shade := _c(palette, "deep")
	for i in range(8):
		var alpha := 0.06 + i * 0.035
		parts.append(SvgArt.rect(i, i, 640 - i * 2, 1, Color(shade.r, shade.g, shade.b, alpha)))
		parts.append(SvgArt.rect(i, 360 - i - 1, 640 - i * 2, 1, Color(shade.r, shade.g, shade.b, alpha)))
		parts.append(SvgArt.rect(i, i, 1, 360 - i * 2, Color(shade.r, shade.g, shade.b, alpha)))
		parts.append(SvgArt.rect(640 - i - 1, i, 1, 360 - i * 2, Color(shade.r, shade.g, shade.b, alpha)))


func _gothic_hall(parts: Array[String], palette: Dictionary, region_id: StringName) -> void:
	var stone := _c(palette, "stone")
	var light := _c(palette, "stone_light")
	var dark := _c(palette, "dark")
	var accent := _c(palette, "accent")
	var glow := _c(palette, "glow")
	var pale := _c(palette, "pale")

	# Back wall and arches.
	parts.append(SvgArt.rect(0, 120, 640, 240, stone.darkened(0.25)))
	for i in range(3):
		var x := 70 + i * 180
		_arch(parts, x, 70, 150, 250, palette, glow.darkened(0.3))
	for i in range(4):
		_column(parts, 40 + i * 190, 60, 360, 26, palette)

	# Rose window or bell.
	if region_id == &"santuario":
		parts.append(SvgArt.circle(320, 110, 54, dark))
		parts.append(SvgArt.circle(320, 110, 44, accent.darkened(0.2)))
		for i in range(12):
			var angle := TAU * float(i) / 12.0
			parts.append(SvgArt.line(320, 110, 320 + cos(angle) * 44.0, 110 + sin(angle) * 44.0, pale, 1.0))
		parts.append(SvgArt.circle(320, 110, 10, pale))
	elif region_id == &"hub":
		_bell_shape(parts, 320, 90, 46, accent, glow)
	else:
		_window(parts, 275, 60, 90, 150, palette, glow)

	# Floor.
	parts.append(SvgArt.rect(0, 320, 640, 40, dark))
	for i in range(16):
		parts.append(SvgArt.rect(i * 40, 320, 38, 2, light.darkened(0.25)))
	for i in range(5):
		parts.append(SvgArt.rect(60 + i * 120, 330, 12, 30, stone.darkened(0.05)))

	# Chains and candles.
	for i in range(6):
		_chain(parts, 90 + i * 92, 10, 70 + (i % 3) * 24, palette)
	for i in range(5):
		_candle(parts, 80 + i * 120, 300, palette)


func _ruins(parts: Array[String], palette: Dictionary, region_id: StringName) -> void:
	var stone := _c(palette, "stone")
	var light := _c(palette, "stone_light")
	var dark := _c(palette, "dark")
	var accent := _c(palette, "accent")
	var pale := _c(palette, "pale")

	# Moon and distant hills.
	parts.append(SvgArt.circle(470, 70, 34, pale.darkened(0.15)))
	parts.append(SvgArt.circle(458, 62, 30, _c(palette, "mid").lerp(_c(palette, "deep"), 0.25)))
	_mountains(parts, palette, 235)

	# Broken skyline.
	parts.append(SvgArt.rect(0, 250, 640, 110, dark))
	for i in range(6):
		var x := 20 + i * 108
		var height := 50 + (i * 31) % 70
		parts.append(SvgArt.rect(x, 250 - height, 42, height, stone.darkened(0.2)))
		parts.append(SvgArt.rect(x + 8, 250 - height - 18, 26, 18, stone.darkened(0.3)))
		for j in range(3):
			parts.append(SvgArt.rect(x + 8 + j * 12, 250 - height + 10, 5, 12, dark))

	if region_id == &"bosque":
		for i in range(5):
			_tree(parts, 60 + i * 130, 260, 120 + (i % 3) * 30, palette)
	elif region_id == &"fortaleza":
		for i in range(4):
			_banner(parts, 80 + i * 150, 170, 18, 70, palette)
		for i in range(40):
			var x := (i * 73) % 640
			var y := (i * 41) % 260
			parts.append(SvgArt.line(x, y, x - 2, y + 10, Color(0.6, 0.7, 0.8, 0.35), 1.0))
	else:
		for i in range(7):
			parts.append(SvgArt.rect(40 + i * 90, 286, 8, 34, stone.darkened(0.35)))
			parts.append(SvgArt.rect(36 + i * 90, 282, 16, 5, stone))
		for i in range(8):
			_candle(parts, 50 + i * 76, 308, palette)

	# Foreground rubble.
	for i in range(24):
		var x := (i * 53) % 640
		var y := 330 + (i * 17) % 24
		parts.append(SvgArt.rect(x, y, 12 + (i % 4) * 4, 5, stone.darkened(0.1)))
	parts.append(SvgArt.rect(0, 350, 640, 10, _c(palette, "deep")))


func _catacombs(parts: Array[String], palette: Dictionary) -> void:
	var stone := _c(palette, "stone")
	var light := _c(palette, "stone_light")
	var dark := _c(palette, "dark")
	var glow := _c(palette, "glow")

	parts.append(SvgArt.rect(0, 0, 640, 80, dark))
	for i in range(20):
		var x := i * 32
		parts.append(SvgArt.path("M %d 80 L %d 40 L %d 80 Z" % [x, x + 16, x + 32], stone.darkened(0.35)))
	for i in range(5):
		_column(parts, 30 + i * 145, 60, 360, 22, palette)

	for row in range(4):
		for col in range(6):
			var x := 46 + col * 96
			var y := 120 + row * 54
			parts.append(SvgArt.path("M %d %d L %d %d L %d %d L %d %d L %d %d Z" % [x, y + 40, x, y + 12, x + 24, y, x + 48, y + 12, x + 48, y + 40], stone.darkened(0.3)))
			_skull(parts, x + 18, y + 22, palette)
			_skull(parts, x + 28, y + 26, palette)

	for i in range(8):
		_chain(parts, 30 + i * 84, 0, 50 + (i % 3) * 30, palette)
	for i in range(6):
		_candle(parts, 70 + i * 100, 318, palette)

	parts.append(SvgArt.rect(0, 320, 640, 40, dark))
	for i in range(16):
		parts.append(SvgArt.rect(i * 40, 320, 38, 2, light.darkened(0.3)))

	# Green mist.
	for i in range(6):
		parts.append(SvgArt.rect(0, 280 + i * 12, 640, 8, Color(glow.r, glow.g, glow.b, 0.04 + i * 0.012)))


func _underwater(parts: Array[String], palette: Dictionary) -> void:
	var stone := _c(palette, "stone")
	var light := _c(palette, "stone_light")
	var dark := _c(palette, "dark")
	var glow := _c(palette, "glow")
	var pale := _c(palette, "pale")

	# Light rays.
	for i in range(7):
		var x := 40 + i * 90
		parts.append(SvgArt.path("M %d 0 L %d 0 L %d 300 L %d 300 Z" % [x, x + 26, x + 8, x - 10], Color(glow.r, glow.g, glow.b, 0.05)))
	# Palace wall.
	parts.append(SvgArt.rect(0, 90, 640, 270, stone.darkened(0.3)))
	for i in range(3):
		_arch(parts, 60 + i * 190, 60, 160, 260, palette, glow.darkened(0.2))
	for i in range(4):
		_column(parts, 24 + i * 200, 70, 360, 28, palette)

	# Seaweed and bubbles.
	for i in range(18):
		var x := (i * 47) % 640
		var y := 300 + (i % 4) * 10
		parts.append(SvgArt.stroke_path("M %d %d C %d %d %d %d %d %d" % [x, y, x + 8, y - 22, x - 8, y - 42, x + 4, y - 60], _c(palette, "mid"), 2.0))
	for i in range(24):
		var x := (i * 83) % 640
		var y := 40 + (i * 37) % 260
		parts.append(SvgArt.circle(x, y, 1 + i % 3, Color(pale.r, pale.g, pale.b, 0.35)))
	parts.append(SvgArt.rect(0, 320, 640, 40, dark))
	for i in range(12):
		parts.append(SvgArt.rect(i * 55, 320, 50, 2, light.darkened(0.3)))


func _mountains(parts: Array[String], palette: Dictionary, base_y: int) -> void:
	var color := _c(palette, "dark")
	var points: Array[Vector2] = [Vector2(0, 360)]
	for x in range(0, 641, 32):
		var y := base_y - int(sin(x * 0.02) * 14.0 + sin(x * 0.007) * 22.0)
		points.append(Vector2(x, y))
	points.append(Vector2(640, 360))
	parts.append(SvgArt.polygon(points, color))


func _column(parts: Array[String], x: int, top: int, bottom: int, width: int, palette: Dictionary) -> void:
	var stone := _c(palette, "stone")
	var light := _c(palette, "stone_light")
	var dark := _c(palette, "dark")
	parts.append(SvgArt.rect(x, top, width, bottom - top, stone))
	parts.append(SvgArt.rect(x + 2, top, 3, bottom - top, light.darkened(0.15)))
	parts.append(SvgArt.rect(x + width - 4, top, 3, bottom - top, dark))
	parts.append(SvgArt.rect(x - 4, top, width + 8, 8, stone.lightened(0.05)))
	parts.append(SvgArt.rect(x - 4, bottom - 8, width + 8, 8, stone.darkened(0.1)))
	for i in range(4):
		parts.append(SvgArt.rect(x + 4 + (i % 2) * 8, top + 20 + i * 42, 6, 2, dark))
	parts.append(SvgArt.rect(x + width / 2 - 1, top + 30, 2, bottom - top - 50, light))


func _arch(parts: Array[String], x: int, y: int, width: int, height: int, palette: Dictionary, window_color: Color) -> void:
	var stone := _c(palette, "stone")
	var light := _c(palette, "stone_light")
	var dark := _c(palette, "dark")
	var half := width / 2
	var d := "M %d %d L %d %d Q %d %d %d %d L %d %d Z" % [
		x, y + height, x, y + 50, x, y, x + half, y, x + width, y,
	]
	var d2 := "M %d %d L %d %d Q %d %d %d %d L %d %d Z" % [
		x + width, y + height, x + width, y + 50, x + width, y, x + half, y, x, y,
	]
	parts.append(SvgArt.path(d, stone))
	parts.append(SvgArt.path(d2, stone))
	parts.append(SvgArt.path("M %d %d L %d %d Q %d %d %d %d L %d %d Z" % [x + 8, y + height - 10, x + 8, y + 58, x + 8, y + 12, x + half, y + 12, x + width - 8, y + 12], window_color.darkened(0.25)))
	parts.append(SvgArt.path("M %d %d Q %d %d %d %d" % [x + 8, y + 58, x + 8, y + 12, x + half, y + 12], light))
	parts.append(SvgArt.path("M %d %d Q %d %d %d %d" % [x + width - 8, y + 58, x + width - 8, y + 12, x + half, y + 12], light))
	parts.append(SvgArt.rect(x + half - 2, y + 12, 4, height - 22, dark))
	parts.append(SvgArt.rect(x + half - 8, y + 70, 16, 4, stone.lightened(0.08)))
	parts.append(SvgArt.line(x + half, y + 12, x + half, y + 70, window_color, 1.0))


func _window(parts: Array[String], x: int, y: int, width: int, height: int, palette: Dictionary, glow: Color) -> void:
	var dark := _c(palette, "dark")
	var light := _c(palette, "stone_light")
	parts.append(SvgArt.path("M %d %d L %d %d Q %d %d %d %d L %d %d Z" % [x, y + height, x, y + 30, x, y, x + width / 2, y, x + width, y], dark))
	parts.append(SvgArt.path("M %d %d L %d %d Q %d %d %d %d L %d %d Z" % [x + 8, y + height - 8, x + 8, y + 36, x + 8, y + 8, x + width / 2, y + 8, x + width - 8, y + 8], glow.darkened(0.15)))
	parts.append(SvgArt.rect(x + width / 2 - 1, y + 8, 2, height - 16, light.darkened(0.2)))
	parts.append(SvgArt.rect(x + 8, y + height / 2, width - 16, 2, light.darkened(0.2)))
	for i in range(5):
		parts.append(SvgArt.circle(x + 12 + i * (width - 24) / 4.0, y + 30 + (i % 2) * 24, 3, glow))


func _chain(parts: Array[String], x: int, y: int, length: int, palette: Dictionary) -> void:
	var color := _c(palette, "stone_light").darkened(0.2)
	for i in range(0, length, 5):
		parts.append(SvgArt.ellipse(x, y + i, 2, 3, color))
		parts.append(SvgArt.ellipse(x, y + i + 2, 1, 2, _c(palette, "dark")))


func _candle(parts: Array[String], x: int, y: int, palette: Dictionary) -> void:
	var wax := _c(palette, "pale").darkened(0.15)
	var flame := _c(palette, "accent")
	parts.append(SvgArt.rect(x, y, 4, 12, wax))
	parts.append(SvgArt.rect(x - 1, y + 12, 6, 2, _c(palette, "dark")))
	parts.append(SvgArt.ellipse(x + 2, y - 3, 2, 4, flame))
	parts.append(SvgArt.circle(x + 2, y - 5, 3, Color(flame.r, flame.g, flame.b, 0.18)))


func _bell_shape(parts: Array[String], cx: int, top: int, size: int, color: Color, highlight: Color) -> void:
	var points: Array[Vector2] = [
		Vector2(cx - size * 0.25, top),
		Vector2(cx + size * 0.25, top),
		Vector2(cx + size * 0.55, top + size * 1.5),
		Vector2(cx - size * 0.55, top + size * 1.5),
	]
	parts.append(SvgArt.polygon(points, color))
	parts.append(SvgArt.rect(cx - size * 0.6, top + size * 1.5, size * 1.2, 6, color.darkened(0.2)))
	parts.append(SvgArt.circle(cx, top + size * 1.6, 5, highlight))
	parts.append(SvgArt.line(cx + 4, top + 8, cx - 2, top + size * 1.3, color.darkened(0.35), 1.0))


func _tree(parts: Array[String], x: int, y: int, height: int, palette: Dictionary) -> void:
	var trunk := _c(palette, "warm")
	var branch := _c(palette, "dark")
	parts.append(SvgArt.rect(x, y - height, 8, height, trunk))
	for i in range(6):
		var by := y - 20 - i * (height / 7)
		var direction := -1 if i % 2 == 0 else 1
		parts.append(SvgArt.stroke_path("M %d %d Q %d %d %d %d" % [x + 4, by, x + 4 + direction * 20, by - 12, x + 4 + direction * 38, by - 22], branch, 2.0))
	parts.append(SvgArt.ellipse(x + 4, y - height - 4, 28, 10, _c(palette, "dark")))


func _banner(parts: Array[String], x: int, y: int, width: int, height: int, palette: Dictionary) -> void:
	var cloth := _c(palette, "warm")
	parts.append(SvgArt.rect(x, y, width, height, cloth))
	parts.append(SvgArt.path("M %d %d L %d %d L %d %d L %d %d Z" % [x, y + height, x + width / 2, y + height - 8, x + width, y + height, x + width, y], cloth))
	parts.append(SvgArt.rect(x - 2, y, width + 4, 3, _c(palette, "accent")))
	parts.append(SvgArt.rect(x + width / 2 - 2, y + 12, 4, 20, _c(palette, "accent")))
	parts.append(SvgArt.rect(x + width / 2 - 8, y + 18, 16, 4, _c(palette, "accent")))


func _skull(parts: Array[String], x: int, y: int, palette: Dictionary) -> void:
	var bone := _c(palette, "pale").darkened(0.18)
	var dark := _c(palette, "dark")
	parts.append(SvgArt.rect(x, y, 8, 6, bone))
	parts.append(SvgArt.rect(x + 1, y + 6, 6, 2, bone.darkened(0.1)))
	parts.append(SvgArt.rect(x + 1, y + 2, 2, 2, dark))
	parts.append(SvgArt.rect(x + 5, y + 2, 2, 2, dark))
	parts.append(SvgArt.rect(x + 3, y + 5, 2, 1, dark))


func _tile(region_id: StringName, palette: Dictionary) -> String:
	var stone := _c(palette, "stone")
	var light := _c(palette, "stone_light")
	var dark := _c(palette, "dark")
	var accent := _c(palette, "accent")
	var parts: Array[String] = []
	parts.append(SvgArt.rect(0, 0, 16, 16, stone))
	parts.append(SvgArt.rect(0, 0, 16, 1, light))
	parts.append(SvgArt.rect(0, 0, 1, 16, light.darkened(0.15)))
	parts.append(SvgArt.rect(0, 15, 16, 1, dark))
	parts.append(SvgArt.rect(15, 0, 1, 16, dark))
	parts.append(SvgArt.rect(2, 5, 12, 1, dark.darkened(0.15)))
	parts.append(SvgArt.rect(6, 2, 1, 4, dark.darkened(0.15)))
	parts.append(SvgArt.rect(3, 10, 10, 1, dark.darkened(0.1)))
	parts.append(SvgArt.rect(9, 6, 1, 4, dark.darkened(0.1)))

	match region_id:
		&"catacumbas":
			_skull(parts, 4, 7, palette)
		&"bosque":
			parts.append(SvgArt.stroke_path("M 2 14 Q 7 8 13 3", _c(palette, "mid"), 1.0))
			parts.append(SvgArt.circle(12, 4, 1, accent))
		&"fortaleza":
			for i in range(4):
				parts.append(SvgArt.rect(3 + i * 3, 7, 1, 1, light))
		&"reino_sumergido":
			parts.append(SvgArt.stroke_path("M 2 8 Q 6 5 10 8 T 14 8", _c(palette, "glow"), 1.0))
		&"santuario", &"hub":
			parts.append(SvgArt.rect(7, 4, 2, 7, accent))
			parts.append(SvgArt.rect(4, 6, 8, 2, accent))
	return SvgArt.document(16, 16, "".join(parts))


func _prop_assets() -> void:
	var palette := PALETTES[&"marchitas"] as Dictionary
	var colors := _color_list(palette)

	var candle: Array[String] = []
	candle.append(SvgArt.rect(5, 12, 6, 10, _c(palette, "pale").darkened(0.2)))
	candle.append(SvgArt.rect(6, 10, 4, 4, _c(palette, "accent")))
	candle.append(SvgArt.ellipse(8, 7, 2, 4, _c(palette, "glow")))
	candle.append(SvgArt.rect(3, 22, 10, 2, _c(palette, "dark")))
	SvgArt.rasterize(SvgArt.document(16, 24, "".join(candle)), OUT_ENV + "prop_candle__placeholder.png", colors)

	var chain: Array[String] = []
	for i in range(8):
		chain.append(SvgArt.ellipse(4, 2 + i * 4, 2, 3, _c(palette, "stone_light")))
		chain.append(SvgArt.ellipse(4, 4 + i * 4, 1, 2, _c(palette, "dark")))
	SvgArt.rasterize(SvgArt.document(8, 32, "".join(chain)), OUT_ENV + "prop_chain__placeholder.png", colors)

	var statue: Array[String] = []
	statue.append(SvgArt.rect(4, 34, 16, 6, _c(palette, "stone")))
	statue.append(SvgArt.path("M 8 34 L 8 14 Q 8 8 12 8 Q 16 8 16 14 L 16 34 Z", _c(palette, "stone")))
	statue.append(SvgArt.circle(12, 8, 5, _c(palette, "stone")))
	statue.append(SvgArt.rect(10, 7, 2, 1, _c(palette, "dark")))
	statue.append(SvgArt.rect(13, 7, 2, 1, _c(palette, "dark")))
	statue.append(SvgArt.rect(11, 11, 3, 1, _c(palette, "dark")))
	statue.append(SvgArt.rect(7, 14, 2, 18, _c(palette, "stone_light")))
	SvgArt.rasterize(SvgArt.document(24, 40, "".join(statue)), OUT_ENV + "prop_statue__placeholder.png", colors)

	var banner: Array[String] = []
	banner.append(SvgArt.rect(2, 0, 8, 26, _c(palette, "warm")))
	banner.append(SvgArt.path("M 2 26 L 6 20 L 10 26 L 10 0 L 2 0 Z", _c(palette, "warm")))
	banner.append(SvgArt.rect(0, 0, 12, 2, _c(palette, "accent")))
	banner.append(SvgArt.rect(5, 8, 2, 8, _c(palette, "accent")))
	banner.append(SvgArt.rect(3, 10, 6, 2, _c(palette, "accent")))
	SvgArt.rasterize(SvgArt.document(12, 32, "".join(banner)), OUT_ENV + "prop_banner__placeholder.png", colors)

	var crystal: Array[String] = []
	crystal.append(SvgArt.path("M 8 2 L 4 20 L 12 20 Z", _c(palette, "glow")))
	crystal.append(SvgArt.path("M 8 2 L 8 20 L 12 20 Z", _c(palette, "accent")))
	crystal.append(SvgArt.rect(2, 21, 12, 3, _c(palette, "dark")))
	SvgArt.rasterize(SvgArt.document(16, 24, "".join(crystal)), OUT_ENV + "prop_crystal__placeholder.png", colors)

	var skulls: Array[String] = []
	for i in range(4):
		_skull(skulls, 2 + i * 5, 6 + (i % 2) * 4, palette)
	skulls.append(SvgArt.rect(0, 13, 24, 3, _c(palette, "dark")))
	SvgArt.rasterize(SvgArt.document(24, 16, "".join(skulls)), OUT_ENV + "prop_skull_pile__placeholder.png", colors)

	var portal: Array[String] = []
	var p_stone := _c(palette, "stone")
	var p_glow := _c(PALETTES[&"catedral"] as Dictionary, "glow")
	portal.append(SvgArt.rect(5, 18, 8, 44, p_stone))
	portal.append(SvgArt.rect(35, 18, 8, 44, p_stone))
	portal.append(SvgArt.path("M 5 18 Q 24 -4 43 18 L 43 30 Q 24 8 5 30 Z", p_stone))
	portal.append(SvgArt.path("M 13 18 Q 24 6 35 18 L 35 58 L 13 58 Z", _c(palette, "deep")))
	portal.append(SvgArt.stroke_path("M 13 18 Q 24 6 35 18", p_glow, 2.0))
	portal.append(SvgArt.rect(2, 60, 44, 4, _c(palette, "dark")))
	SvgArt.rasterize(SvgArt.document(48, 64, "".join(portal)), OUT_ENV + "portal__placeholder.png", colors)

	var bell: Array[String] = []
	_bell_shape(bell, 16, 8, 24, _c(palette, "accent"), _c(palette, "glow"))
	bell.append(SvgArt.rect(4, 40, 3, 8, _c(palette, "warm")))
	bell.append(SvgArt.rect(25, 40, 3, 8, _c(palette, "warm")))
	SvgArt.rasterize(SvgArt.document(32, 48, "".join(bell)), OUT_ENV + "bell__placeholder.png", colors)

	var tablet: Array[String] = []
	tablet.append(SvgArt.rect(4, 2, 16, 28, _c(palette, "stone")))
	tablet.append(SvgArt.rect(3, 2, 2, 28, _c(palette, "stone_light")))
	tablet.append(SvgArt.rect(6, 29, 12, 3, _c(palette, "dark")))
	for i in range(4):
		tablet.append(SvgArt.rect(9 + (i % 2) * 4, 7 + i * 5, 2, 2, _c(palette, "accent")))
	SvgArt.rasterize(SvgArt.document(24, 32, "".join(tablet)), OUT_ENV + "tablet__placeholder.png", colors)


func _menu_background() -> void:
	var palette := PALETTES[&"hub"] as Dictionary
	var parts: Array[String] = []
	_sky(parts, palette)
	parts.append(SvgArt.circle(320, 80, 48, Color(_c(palette, "pale").r, _c(palette, "pale").g, _c(palette, "pale").b, 0.12)))
	_mountains(parts, palette, 230)

	# Central gothic tower.
	parts.append(SvgArt.rect(314, 96, 12, 220, _c(palette, "dark")))
	parts.append(SvgArt.rect(306, 152, 28, 168, _c(palette, "dark")))
	parts.append(SvgArt.rect(296, 214, 48, 108, _c(palette, "dark")))
	parts.append(SvgArt.path("M 314 96 L 320 52 L 326 96 Z", _c(palette, "dark")))
	for i in range(6):
		parts.append(SvgArt.rect(318, 120 + i * 24, 2, 3, _c(palette, "accent")))
	for i in range(4):
		parts.append(SvgArt.rect(308 + i * 5, 240 + (i % 2) * 12, 2, 8, _c(palette, "glow")))
	for i in range(6):
		var x := 18 + i * 108
		var height := 58 + (i * 37) % 76
		parts.append(SvgArt.rect(x, 266 - height, 11, height, _c(palette, "dark")))
		parts.append(SvgArt.rect(x - 4, 266 - height, 19, 6, _c(palette, "dark")))
	for x in range(640):
		var height := 300 + int(sin(x * 0.05) * 6.0 + sin(x * 0.013) * 12.0)
		parts.append(SvgArt.rect(x, height, 1, 360 - height, _c(palette, "deep")))

	_vignette(parts, palette)
	SvgArt.rasterize(SvgArt.document(640, 360, "".join(parts)), OUT_ENV + "bg_menu__placeholder.png", _color_list(palette))
