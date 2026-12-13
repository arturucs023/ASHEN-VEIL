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
	_peregrino("peregrino__placeholder.png")
	_cuervo("cuervo__placeholder.png")
	_sepulturero("sepulturero__placeholder.png")
	_bell("bell__placeholder.png")
	_gate("gate__placeholder.png")
	_pickup("pickup_weapon__placeholder.png", false)
	_pickup("pickup_armor__placeholder.png", true)
	_npc_cartografo("npc_cartografo__placeholder.png")
	_names_mask("names_mask__placeholder.png")
	_item_wax("item_wax__placeholder.png")
	_item_shard("item_shard__placeholder.png")
	_projectile("projectile_wave__placeholder.png")
	_tablet("tablet__placeholder.png")
	_particle("particle_spark__placeholder.png")
	_portal("portal__placeholder.png")
	_weapon_sword("weapon_sword__placeholder.png")
	_weapon_spear("weapon_spear__placeholder.png")
	_game_icon()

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


func _peregrino(filename: String) -> void:
	var image := Image.create(32, 56, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var hood := Color("#5a3c2e")
	var hood_light := Color("#7a5640")
	var robe := Color("#3d2f2a")
	var mask := Color("#b9ae9a")
	var staff := Color("#4a3524")

	# Hood and face.
	for y in range(8, 30):
		var t := float(y - 8) / 21.0
		var half := int(lerpf(4.0, 9.0, t))
		_hline(image, 15 - half, 15 + half, y, hood if y < 24 else robe)
		_px(image, 15 - half, y, hood_light)
	_rect(image, 12, 16, 7, 6, OUTLINE)
	_px(image, 13, 18, mask)
	_px(image, 17, 18, mask)

	# Robe.
	for y in range(26, 56):
		var t := float(y - 26) / 29.0
		var half := int(lerpf(7.0, 13.0, t))
		_hline(image, 15 - half, 15 + half, y, robe)
		_px(image, 15 - half, y, hood_light)

	# Staff.
	_line(image, 26, 6, 26, 55, staff)
	_px(image, 27, 6, BELL)
	_px(image, 26, 5, BELL_LIGHT)

	# Feet.
	_rect(image, 9, 52, 5, 3, OUTLINE)
	_rect(image, 17, 52, 5, 3, OUTLINE)
	_save(image, OUT_ENEMY + filename)


func _cuervo(filename: String) -> void:
	var image := Image.create(32, 24, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var feather := Color("#1f2026")
	var feather_light := Color("#3a3d47")
	var eye := Color("#b05a3a")

	# Body.
	for y in range(9, 18):
		var half := 7 - absi(y - 13)
		_hline(image, 16 - half, 16 + half, y, feather)
	# Head.
	_rect(image, 21, 7, 6, 6, feather)
	_rect(image, 26, 9, 4, 2, Color("#6a5a42"))
	_px(image, 24, 9, eye)
	# Wing.
	for i in range(10):
		_hline(image, 6 + i, 14 + i / 2, 11 + i / 3, feather_light if i % 2 == 0 else feather)
	# Tail.
	_hline(image, 2, 8, 14, feather)
	_hline(image, 1, 7, 15, feather_light)
	# Claws.
	_px(image, 14, 18, BELL)
	_px(image, 18, 18, BELL)
	_save(image, OUT_ENEMY + filename)


func _sepulturero(filename: String) -> void:
	var image := Image.create(48, 64, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var cloak := Color("#27302a")
	var cloak_light := Color("#3d4a40")
	var bone := Color("#cfc6b2")
	var shovel := Color("#5b4a35")
	var iron := Color("#6b7076")

	# Wide hat.
	_rect(image, 10, 3, 28, 3, Color("#1c211d"))
	_rect(image, 15, 0, 18, 4, Color("#2b332d"))
	# Head / mask.
	_rect(image, 17, 7, 14, 12, bone)
	_rect(image, 19, 10, 4, 3, OUTLINE)
	_rect(image, 25, 10, 4, 3, OUTLINE)
	_line(image, 20, 16, 28, 16, OUTLINE)
	# Huge cloak.
	for y in range(16, 64):
		var t := float(y - 16) / 47.0
		var half := int(lerpf(9.0, 22.0, t))
		_hline(image, 24 - half, 24 + half, y, cloak)
		_px(image, 24 - half, y, cloak_light)
	# Shovel.
	_line(image, 37, 8, 42, 55, shovel)
	_rect(image, 38, 52, 9, 10, iron)
	_px(image, 41, 54, Color("#9aa0a6"))
	# Chains.
	for i in range(6):
		_px(image, 10, 26 + i * 5, CHAIN)
		_px(image, 11, 27 + i * 5, OUTLINE)
	_save(image, OUT_ENEMY + filename)


func _bell(filename: String) -> void:
	var image := Image.create(32, 48, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	# Support frame.
	_rect(image, 4, 40, 3, 8, Color("#3a2e22"))
	_rect(image, 25, 40, 3, 8, Color("#3a2e22"))
	_rect(image, 2, 44, 28, 4, Color("#2a211a"))
	# Bell body.
	for y in range(8, 38):
		var t := float(y - 8) / 29.0
		var half := int(lerpf(4.0, 12.0, t))
		_hline(image, 16 - half, 16 + half, y, BELL)
		_px(image, 16 - half, y, BELL_LIGHT)
	# Crack.
	for i in range(8):
		_px(image, 20 + (i % 2), 16 + i * 2, OUTLINE)
	# Clapper and lip.
	_rect(image, 6, 37, 21, 3, Color("#6b502a"))
	_rect(image, 14, 39, 4, 4, BELL_LIGHT)
	# Glow.
	_px(image, 10, 12, Color(1, 0.9, 0.6, 0.8))
	_px(image, 8, 15, Color(1, 0.8, 0.4, 0.5))
	_save(image, OUT_ENV + filename)


func _gate(filename: String) -> void:
	var image := Image.create(64, 48, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var iron := Color("#4a4d52")
	var iron_light := Color("#757a80")
	var rust := Color("#6e3b2a")
	for x in range(2, 62, 7):
		_rect(image, x, 2, 3, 46, iron)
		_px(image, x, 2, iron_light)
	_rect(image, 0, 8, 64, 3, iron)
	_rect(image, 0, 30, 64, 3, iron)
	_rect(image, 0, 44, 64, 4, Color("#2a2b2e"))
	for i in range(8):
		_px(image, 8 + i * 7, 18 + (i % 3) * 4, rust)
	_save(image, OUT_ENV + filename)


func _pickup(filename: String, armor: bool) -> void:
	var image := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	if armor:
		_rect(image, 4, 4, 8, 3, Color("#4a3a58"))
		for y in range(7, 14):
			var half := 4 + (y - 7) / 2
			_hline(image, 8 - half, 8 + half, y, Color("#2d2438"))
		_rect(image, 7, 6, 2, 8, BELL)
		_px(image, 5, 12, BELL_LIGHT)
	else:
		_line(image, 3, 12, 12, 3, BLADE)
		_line(image, 4, 13, 13, 4, BLADE_LIGHT)
		_rect(image, 3, 10, 5, 2, BELL)
		_px(image, 2, 14, BELL_LIGHT)
	_save(image, OUT_ENV + filename)


func _npc_cartografo(filename: String) -> void:
	var image := Image.create(32, 56, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var hood := Color("#3a4450")
	var hood_light := Color("#566270")
	var robe := Color("#262d35")
	var scroll := Color("#c9b98f")

	for y in range(8, 30):
		var t := float(y - 8) / 21.0
		var half := int(lerpf(4.0, 9.0, t))
		_hline(image, 15 - half, 15 + half, y, hood if y < 24 else robe)
		_px(image, 15 - half, y, hood_light)
	_rect(image, 12, 16, 7, 5, OUTLINE)
	_px(image, 13, 18, BELL_LIGHT)
	_px(image, 17, 18, BELL_LIGHT)

	for y in range(26, 56):
		var t := float(y - 26) / 29.0
		var half := int(lerpf(7.0, 13.0, t))
		_hline(image, 15 - half, 15 + half, y, robe)
		_px(image, 15 - half, y, hood_light)

	# Scroll and staff.
	_rect(image, 20, 32, 7, 9, scroll)
	_hline(image, 21, 25, 35, Color("#8a7a55"))
	_hline(image, 21, 25, 38, Color("#8a7a55"))
	_line(image, 8, 20, 8, 55, Color("#4a3524"))
	_rect(image, 6, 18, 5, 4, BELL)
	_rect(image, 8, 52, 5, 3, OUTLINE)
	_save(image, OUT_ENEMY + filename)


func _names_mask(filename: String) -> void:
	var image := Image.create(24, 24, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var bone := Color("#cfc6b2")
	var bone_dark := Color("#8a8272")
	for y in range(4, 21):
		var t := float(y - 4) / 16.0
		var half := int(lerpf(4.0, 8.0, sin(t * PI)))
		_hline(image, 12 - half, 12 + half, y, bone)
		_px(image, 12 - half, y, bone_dark)
	_rect(image, 7, 9, 3, 3, OUTLINE)
	_rect(image, 14, 9, 3, 3, OUTLINE)
	_hline(image, 10, 14, 16, OUTLINE)
	_px(image, 12, 17, OUTLINE)
	_px(image, 11, 18, OUTLINE)
	for i in range(4):
		_px(image, 6 + i, 6 + i * 3, Color("#8a2b2b"))
	_save(image, OUT_VFX + filename)


func _item_wax(filename: String) -> void:
	var image := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	_rect(image, 5, 6, 6, 8, Color("#7a4a22"))
	_rect(image, 6, 7, 4, 6, Color("#a86a2e"))
	_rect(image, 6, 13, 4, 2, Color("#4a2e18"))
	_px(image, 7, 4, Color("#e8a35a"))
	_px(image, 8, 3, Color("#f1d27a"))
	_px(image, 8, 2, Color("#f7e8a8"))
	_px(image, 4, 8, Color("#d8b36a"))
	_save(image, OUT_ENV + filename)


func _item_shard(filename: String) -> void:
	var image := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var points := [Vector2i(8, 1), Vector2i(12, 6), Vector2i(10, 14), Vector2i(5, 12), Vector2i(3, 6)]
	var color := Color("#7a8a9a")
	var light := Color("#c0d0e0")
	for i in range(points.size()):
		var a: Vector2i = points[i]
		var b: Vector2i = points[(i + 1) % points.size()]
		_line(image, a.x, a.y, b.x, b.y, color)
	_line(image, 8, 1, 6, 14, light)
	_px(image, 7, 6, Color("#e0ecf8"))
	_save(image, OUT_ENV + filename)


func _projectile(filename: String) -> void:
	var image := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var color := Color("#c9b98f")
	var light := Color("#f1ead9")
	for i in range(8):
		_px(image, i, 3, color if i % 2 == 0 else light)
		_px(image, i, 4, color)
	_px(image, 3, 2, color)
	_px(image, 4, 5, color)
	_save(image, OUT_VFX + filename)


func _tablet(filename: String) -> void:
	var image := Image.create(24, 32, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var stone := Color("#4a4a4e")
	var stone_light := Color("#6a6a70")
	var rune := Color("#b8a77a")
	_rect(image, 4, 2, 16, 28, stone)
	_rect(image, 3, 2, 2, 28, stone_light)
	_rect(image, 5, 1, 14, 2, stone_light)
	_rect(image, 6, 29, 12, 3, Color("#2f2f33"))
	for i in range(4):
		_px(image, 9 + (i % 2) * 4, 7 + i * 5, rune)
		_px(image, 10 + (i % 2) * 4, 8 + i * 5, rune)
	_save(image, OUT_ENV + filename)


func _game_icon() -> void:
	var image := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	image.fill(Color("#141317"))
	# Bell silhouette.
	for y in range(22, 96):
		var t := float(y - 22) / 73.0
		var half := int(lerpf(12.0, 38.0, t))
		_hline(image, 64 - half, 64 + half, y, BELL)
		_px(image, 64 - half, y, BELL_LIGHT)
	# Crack.
	for i in range(24):
		_px(image, 76 + (i % 3), 38 + i * 2, OUTLINE)
	# Lip and clapper.
	_rect(image, 24, 94, 81, 7, Color("#6b502a"))
	_rect(image, 58, 101, 12, 10, BELL_LIGHT)
	# Veil shadow.
	_rect(image, 46, 48, 36, 7, OUTLINE)
	_px(image, 56, 51, Color("#8a2b2b"))
	_px(image, 74, 51, Color("#8a2b2b"))
	_save(image, "res://icon.png")


func _particle(filename: String) -> void:
	var image := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	_rect(image, 1, 1, 2, 2, Color.WHITE)
	_px(image, 0, 1, Color(1, 1, 1, 0.5))
	_px(image, 3, 2, Color(1, 1, 1, 0.5))
	_save(image, OUT_VFX + filename)


func _portal(filename: String) -> void:
	var image := Image.create(48, 64, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var stone := Color("#3f444b")
	var stone_light := Color("#656b73")
	var void_color := Color("#0b0a12")
	var glow := Color("#8a6ab0")
	var glow_light := Color("#c9a8e8")

	# Pillars.
	_rect(image, 5, 18, 8, 44, stone)
	_rect(image, 35, 18, 8, 44, stone)
	_rect(image, 5, 18, 2, 44, stone_light)
	_rect(image, 35, 18, 2, 44, stone_light)
	# Arch.
	for y in range(8, 19):
		var t := float(y - 8) / 10.0
		var half := int(lerpf(13.0, 19.0, t))
		_hline(image, 24 - half, 24 + half, y, stone)
	# Inner void.
	for y in range(16, 59):
		var t := float(y - 16) / 42.0
		var half := int(lerpf(11.0, 14.0, sin(t * PI)))
		_hline(image, 24 - half, 24 + half, y, void_color)
	# Glow rim.
	for y in range(16, 59):
		var t := float(y - 16) / 42.0
		var half := int(lerpf(11.0, 14.0, sin(t * PI)))
		_px(image, 24 - half, y, glow)
		_px(image, 24 + half, y, glow)
	for i in range(10):
		var angle := lerpf(PI, TAU, float(i) / 9.0)
		_px(image, 24 + int(cos(angle) * 13.0), 17 + int(sin(angle) * 5.0), glow_light)
	# Steps.
	_rect(image, 2, 60, 44, 4, Color("#2a2b2e"))
	_rect(image, 6, 58, 36, 3, stone)
	# Runes.
	for i in range(4):
		_px(image, 9, 28 + i * 7, glow_light)
		_px(image, 38, 28 + i * 7, glow_light)
	_save(image, OUT_ENV + filename)


func _weapon_sword(filename: String) -> void:
	var image := Image.create(32, 8, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	# Blade.
	_hline(image, 8, 29, 3, BLADE)
	_hline(image, 8, 29, 4, BLADE_LIGHT)
	_hline(image, 8, 28, 2, Color("#8a8a86"))
	_px(image, 30, 3, BLADE_LIGHT)
	# Guard.
	_rect(image, 6, 1, 2, 6, BELL)
	# Grip.
	_rect(image, 1, 3, 5, 2, Color("#3a2a1e"))
	_px(image, 0, 3, BELL_LIGHT)
	_save(image, OUT_ENV + filename)


func _weapon_spear(filename: String) -> void:
	var image := Image.create(48, 6, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	# Shaft.
	_hline(image, 2, 40, 2, Color("#4a3524"))
	_hline(image, 2, 40, 3, Color("#6a4a2e"))
	# Spear head.
	_hline(image, 41, 46, 2, BLADE)
	_hline(image, 41, 46, 3, BLADE_LIGHT)
	_px(image, 47, 2, BLADE_LIGHT)
	_px(image, 47, 3, BLADE)
	# Binding.
	_rect(image, 38, 1, 3, 4, BELL)
	_save(image, OUT_ENV + filename)
