extends SceneTree

## Development-only placeholder art generator.
## Produces original, clearly-marked pixel-art placeholders.
## Run with:
##   godot --headless --path . --script res://tools/generate_placeholder_art.gd

const OUT_PLAYER := "res://assets/art/characters/player/"
const OUT_ENEMY := "res://assets/art/characters/enemies/"
const OUT_VFX := "res://assets/art/vfx/"
const OUT_ENV := "res://assets/art/environment/"

const OUTLINE := Color("#141317")
const CLOAK := Color("#2b2a33")
const CLOAK_LIGHT := Color("#3f3d4a")
const VEIL := Color("#8a8794")
const VEIL_LIGHT := Color("#b9b5c2")
const VEIL_DARK := Color("#5d5a66")
const BELL := Color("#b08a4a")
const BELL_LIGHT := Color("#d8b36a")
const CHAIN := Color("#6d7079")
const BLADE := Color("#cfc9bd")
const BLADE_LIGHT := Color("#f1ead9")
const WOOD := Color("#5a4432")
const WOOD_LIGHT := Color("#7a5c42")
const RUST := Color("#8a4b32")
const STONE := Color("#3f444b")
const STONE_LIGHT := Color("#585e66")
const STONE_DARK := Color("#282b31")
const BLOOD := Color("#6e2b2b")


func _initialize() -> void:
	_ensure_dir(OUT_PLAYER)
	_ensure_dir(OUT_ENEMY)
	_ensure_dir(OUT_VFX)
	_ensure_dir(OUT_ENV)

	_veedor("veedor_idle_01__placeholder.png", 0, 0, 0, 0)
	for phase in range(4):
		_veedor("veedor_run_%02d__placeholder.png" % (phase + 1), phase % 2, phase, 0, 0)
	_veedor("veedor_jump__placeholder.png", -2, 0, 0, 1)
	_veedor("veedor_fall__placeholder.png", 1, 0, 0, 2)
	_veedor("veedor_land__placeholder.png", 3, 0, 4, 0)
	_veedor("veedor_dodge__placeholder.png", 8, 0, 10, 0, false, true)
	_veedor("veedor_block__placeholder.png", 0, 0, 0, 3)
	_veedor("veedor_parry__placeholder.png", 0, 0, 0, 4)
	_veedor("veedor_hurt__placeholder.png", 1, 0, 0, 0, true)
	_veedor("veedor_death_01__placeholder.png", 5, 0, 8, 0, true)
	_veedor("veedor_death_02__placeholder.png", 16, 0, 18, 0, true, false, true)

	_dummy("dummy__placeholder.png", false)
	_dummy("dummy_attack__placeholder.png", true)

	_slash("slash_light__placeholder.png", Color("#cfd8e8"), 2, 0.9)
	_slash("slash_heavy__placeholder.png", Color("#e8a35a"), 3, 1.25)
	_tile("tile_stone__placeholder.png", STONE, STONE_LIGHT, STONE_DARK)
	_tile("tile_stone_dark__placeholder.png", STONE_DARK, STONE, OUTLINE)

	print("Placeholder art generated.")
	quit(0)


func _ensure_dir(path: String) -> void:
	DirAccess.make_dir_recursive_absolute(path)


func _save(image: Image, path: String) -> void:
	var absolute := ProjectSettings.globalize_path(path)
	var error := image.save_png(absolute)
	if error != OK:
		printerr("No se pudo guardar %s (error %d)" % [path, error])


func _px(image: Image, x: int, y: int, color: Color) -> void:
	if x < 0 or y < 0 or x >= image.get_width() or y >= image.get_height():
		return
	image.set_pixel(x, y, color)


func _hline(image: Image, x0: int, x1: int, y: int, color: Color) -> void:
	for x in range(mini(x0, x1), maxi(x0, x1) + 1):
		_px(image, x, y, color)


func _rect(image: Image, x: int, y: int, width: int, height: int, color: Color) -> void:
	for yy in range(y, y + height):
		for xx in range(x, x + width):
			_px(image, xx, yy, color)


func _line(image: Image, x0: int, y0: int, x1: int, y1: int, color: Color) -> void:
	var dx := absi(x1 - x0)
	var sx := 1 if x0 < x1 else -1
	var dy := -absi(y1 - y0)
	var sy := 1 if y0 < y1 else -1
	var error := dx + dy
	var x := x0
	var y := y0
	while true:
		_px(image, x, y, color)
		if x == x1 and y == y1:
			break
		var doubled := error * 2
		if doubled >= dy:
			error += dy
			x += sx
		if doubled <= dx:
			error += dx
			y += sy


func _veedor(
	filename: String,
	bob: int,
	leg_phase: int,
	crouch: int,
	mode: int,
	hurt: bool = false,
	dodge: bool = false,
	dead: bool = false
) -> void:
	var image := Image.create(32, 56, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))

	var shift_x := -2 if hurt else 0
	var top := 4 + bob + crouch

	if dead:
		_rect(image, 4, 46, 24, 7, CLOAK)
		_rect(image, 8, 43, 12, 5, VEIL_DARK)
		_rect(image, 18, 44, 6, 4, BELL)
		_rect(image, 2, 50, 28, 3, CLOAK_LIGHT)
		_save(image, OUT_PLAYER + filename)
		return

	# Cloak / body silhouette.
	var cloak_top := top + 15
	var bottom := 55 - crouch
	for y in range(cloak_top, bottom + 1):
		var t := float(y - cloak_top) / float(maxi(bottom - cloak_top, 1))
		var half := int(lerp(5.0, 12.0, t))
		_hline(image, 16 - half + shift_x, 16 + half + shift_x, y, CLOAK)
		_px(image, 16 - half + shift_x, y, CLOAK_LIGHT)

	# Ragged cloak bottom.
	for x in range(4, 29, 3):
		_px(image, x + shift_x, bottom + 1, CLOAK)
		_px(image, x + shift_x, bottom + 2, CLOAK_LIGHT)

	# Veil / head.
	for y in range(top, top + 18):
		var t := float(y - top) / 17.0
		var half := int(lerp(3.0, 8.0, t))
		var color := VEIL if y < top + 10 else VEIL_DARK
		_hline(image, 16 - half + shift_x, 16 + half + shift_x, y, color)
		_px(image, 16 - half + shift_x, y, VEIL_LIGHT)

	# Face shadow inside the veil.
	_rect(image, 12 + shift_x, top + 8, 8, 6, OUTLINE)

	# Veil tail.
	for i in range(6):
		_px(image, 8 + shift_x - i / 2, top + 12 + i, VEIL_DARK)
		_px(image, 7 + shift_x - i / 2, top + 13 + i, VEIL)

	# Cracked bell pauldron (left shoulder).
	for y in range(top + 16, top + 26):
		var t := float(y - (top + 16)) / 9.0
		var half := int(lerp(2.0, 4.0, t))
		_hline(image, 8 - half + shift_x, 8 + half + shift_x, y, BELL)
	_px(image, 7 + shift_x, top + 18, BELL_LIGHT)
	_px(image, 9 + shift_x, top + 22, OUTLINE)
	_px(image, 8 + shift_x, top + 23, OUTLINE)

	# Chain-wrapped arm.
	for i in range(10):
		var y := top + 22 + i * 2
		_px(image, 22 + shift_x, y, CHAIN)
		_px(image, 23 + shift_x, y + 1, OUTLINE)
		if i % 2 == 0:
			_px(image, 21 + shift_x, y, CHAIN)

	# Waist bell.
	_rect(image, 16 + shift_x, top + 33, 5, 4, BELL)
	_px(image, 17 + shift_x, top + 33, BELL_LIGHT)
	_px(image, 18 + shift_x, top + 37, OUTLINE)

	# Legs.
	var leg_y := 47 - crouch
	if dodge:
		_rect(image, 8, leg_y + 2, 8, 6, CLOAK)
		_rect(image, 17, leg_y + 2, 8, 6, CLOAK)
	else:
		var offsets: Array[int] = [0, 2, 0, -2]
		var offset: int = offsets[leg_phase % 4]
		_rect(image, 12 + offset, leg_y, 4, 8, CLOAK)
		_rect(image, 18 - offset, leg_y, 4, 8, CLOAK)
		_rect(image, 12 + offset, 54, 4, 2, OUTLINE)
		_rect(image, 18 - offset, 54, 4, 2, OUTLINE)

	# Block / parry blade.
	if mode == 3:
		_line(image, 25 + shift_x, top + 12, 25 + shift_x, top + 38, BLADE)
		_line(image, 26 + shift_x, top + 12, 26 + shift_x, top + 38, OUTLINE)
		_rect(image, 23 + shift_x, top + 24, 6, 2, BELL)
	elif mode == 4:
		_line(image, 25 + shift_x, top + 8, 25 + shift_x, top + 40, BLADE_LIGHT)
		_line(image, 26 + shift_x, top + 8, 26 + shift_x, top + 40, BLADE)
		_rect(image, 23 + shift_x, top + 24, 7, 2, BELL_LIGHT)

	if hurt:
		for i in range(5):
			_px(image, 10 + i * 3, top + 18 + (i % 3) * 3, BLOOD)

	_save(image, OUT_PLAYER + filename)


func _dummy(filename: String, attacking: bool) -> void:
	var image := Image.create(32, 48, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))

	# Post.
	_rect(image, 14, 18, 4, 29, WOOD)
	_rect(image, 13, 18, 1, 29, WOOD_LIGHT)
	_rect(image, 8, 45, 16, 3, WOOD)

	# Sack head.
	_rect(image, 11, 4, 10, 10, WOOD_LIGHT)
	_rect(image, 12, 6, 8, 7, WOOD)
	_px(image, 13, 9, OUTLINE)
	_px(image, 18, 9, OUTLINE)
	_line(image, 13, 12, 18, 12, OUTLINE)

	# Cross arms.
	_rect(image, 7, 20, 18, 3, WOOD)
	_rect(image, 8, 19, 2, 5, WOOD_LIGHT)
	_rect(image, 22, 19, 2, 5, WOOD_LIGHT)

	# Chains.
	for i in range(5):
		_px(image, 10, 24 + i * 4, CHAIN)
		_px(image, 21, 24 + i * 4, CHAIN)

	# Target mark.
	_rect(image, 14, 26, 4, 4, RUST)
	_px(image, 15, 27, BLOOD)

	if attacking:
		_rect(image, 24, 18, 8, 2, WOOD_LIGHT)
		_line(image, 31, 18, 31, 12, BLADE)

	_save(image, OUT_ENEMY + filename)


func _slash(filename: String, color: Color, thickness: int, radius_scale: float) -> void:
	var image := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var center := Vector2(0, 16)
	var radius := 14.0 * radius_scale
	for i in range(18):
		var angle: float = lerpf(-0.8, 0.9, float(i) / 17.0)
		for t in range(thickness):
			var point: Vector2 = center + Vector2(cos(angle), sin(angle)) * (radius - t)
			_px(image, int(point.x), int(point.y), color)
	_save(image, OUT_VFX + filename)


func _tile(filename: String, base: Color, light: Color, dark: Color) -> void:
	var image := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	image.fill(base)
	for x in range(16):
		_px(image, x, 0, light)
		_px(image, x, 15, dark)
	for y in range(16):
		_px(image, 0, y, light)
		_px(image, 15, y, dark)
	for i in range(4):
		_px(image, 3 + i * 3, 4 + (i % 3) * 3, dark)
		_px(image, 5 + i * 2, 9 - (i % 2) * 2, light)
	_save(image, OUT_ENV + filename)
