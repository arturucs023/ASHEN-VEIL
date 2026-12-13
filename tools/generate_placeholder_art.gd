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
	_veedor("veedor_idle_02__placeholder.png", 1, 0, 0, 0)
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
	_peregrino("peregrino__placeholder.png", 0)
	_peregrino("peregrino_alt__placeholder.png", 1)
	_cuervo("cuervo__placeholder.png", 0)
	_cuervo("cuervo_alt__placeholder.png", 1)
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
	_light("light_radial__placeholder.png")
	_prop_candle("prop_candle__placeholder.png")
	_prop_chain("prop_chain__placeholder.png")
	_prop_statue("prop_statue__placeholder.png")
	_prop_banner("prop_banner__placeholder.png")
	_prop_crystal("prop_crystal__placeholder.png")
	_prop_skulls("prop_skull_pile__placeholder.png")
	_game_icon()

	_slash("slash_light__placeholder.png", Color("#cfd8e8"), 2, 0.9)
	_slash("slash_heavy__placeholder.png", Color("#e8a35a"), 3, 1.25)
	_tile("tile_stone__placeholder.png", STONE, STONE_LIGHT, STONE_DARK)
	_tile("tile_stone_dark__placeholder.png", STONE_DARK, STONE, OUTLINE)

	_tile("tile_hub__placeholder.png", Color("#3a3428"), Color("#6a5c3a"), Color("#1f1b16"), 5)
	_tile("tile_marchitas__placeholder.png", Color("#3f3a32"), Color("#5e5546"), Color("#28241f"), 0)
	_tile("tile_catedral__placeholder.png", Color("#353040"), Color("#58506a"), Color("#201d28"), 0)
	_tile("tile_catacumbas__placeholder.png", Color("#3a3d32"), Color("#5d604c"), Color("#22241d"), 1)
	_tile("tile_bosque__placeholder.png", Color("#30382c"), Color("#4e5a40"), Color("#1c221a"), 2)
	_tile("tile_fortaleza__placeholder.png", Color("#3a3532"), Color("#5c5550"), Color("#211f1d"), 3)
	_tile("tile_reino__placeholder.png", Color("#263838"), Color("#3f5a58"), Color("#142020"), 4)
	_tile("tile_santuario__placeholder.png", Color("#3a3528"), Color("#6a5c3a"), Color("#1f1b16"), 5)

	_region_bg("bg_hub__placeholder.png", _palette("#0d0b12", "#2a2118", "#1a1620", "#0b0910", "#d8b36a"), "bell")
	_region_bg("bg_marchitas__placeholder.png", _palette("#1a1512", "#3a2a20", "#2a201a", "#120e0c", "#8a4b32"), "arches")
	_region_bg("bg_catedral__placeholder.png", _palette("#100e1a", "#2a2438", "#1c1828", "#0c0a12", "#8a6ab0"), "arches")
	_region_bg("bg_catacumbas__placeholder.png", _palette("#0d0f0c", "#23281e", "#161a14", "#090b08", "#6a7a55"), "skulls")
	_region_bg("bg_bosque__placeholder.png", _palette("#0f120d", "#2a2418", "#1a2016", "#0b0d09", "#7a8a55"), "trees")
	_region_bg("bg_fortaleza__placeholder.png", _palette("#0c0d10", "#24242a", "#17181d", "#09090c", "#8a5a4a"), "towers")
	_region_bg("bg_reino__placeholder.png", _palette("#081012", "#1a2e30", "#102022", "#060c0d", "#6aa8a0"), "water")
	_region_bg("bg_santuario__placeholder.png", _palette("#12100a", "#3a2e18", "#241e14", "#0d0b07", "#e0c070"), "bell")
	_menu_background("bg_menu__placeholder.png")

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


func _tile(filename: String, base: Color, light: Color, dark: Color, pattern: int = 0) -> void:
	var image := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	image.fill(base)
	for x in range(16):
		_px(image, x, 0, light)
		_px(image, x, 15, dark)
	for y in range(16):
		_px(image, 0, y, light)
		_px(image, 15, y, dark)

	match pattern:
		0:
			for i in range(4):
				_px(image, 3 + i * 3, 4 + (i % 3) * 3, dark)
				_px(image, 5 + i * 2, 9 - (i % 2) * 2, light)
		1:
			for i in range(3):
				var cx := 4 + i * 5
				_px(image, cx, 5, light)
				_px(image, cx + 1, 6, light)
				_px(image, cx - 1, 7, light)
				_px(image, cx + 2, 7, light)
				_px(image, cx, 9, dark)
		2:
			for i in range(5):
				_px(image, 3 + i * 2, 4 + i, dark)
				_px(image, 11 - i, 8 + i, light)
		3:
			_hline(image, 2, 13, 5, dark)
			_hline(image, 2, 13, 11, dark)
			for i in range(4):
				_px(image, 3 + i * 3, 8, light)
		4:
			for i in range(4):
				_hline(image, 3, 12, 5 + i * 2, light if i % 2 == 0 else dark)
		5:
			_rect(image, 7, 5, 2, 7, light)
			_rect(image, 4, 7, 8, 2, light)
			_px(image, 8, 4, dark)

	_save(image, OUT_ENV + filename)


func _peregrino(filename: String, phase: int = 0) -> void:
	var image := Image.create(32, 56, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var hood := Color("#5a3c2e")
	var hood_light := Color("#7a5640")
	var robe := Color("#3d2f2a")
	var mask := Color("#b9ae9a")
	var staff := Color("#4a3524")
	var bob := phase

	# Hood and face.
	for y in range(8 + bob, 30 + bob):
		var t := float(y - 8 - bob) / 21.0
		var half := int(lerpf(4.0, 9.0, t))
		_hline(image, 15 - half, 15 + half, y, hood if y < 24 + bob else robe)
		_px(image, 15 - half, y, hood_light)
	_rect(image, 12, 16 + bob, 7, 6, OUTLINE)
	_px(image, 13, 18 + bob, mask)
	_px(image, 17, 18 + bob, mask)

	# Robe.
	for y in range(26, 56):
		var t := float(y - 26) / 29.0
		var half := int(lerpf(7.0, 13.0, t))
		_hline(image, 15 - half, 15 + half, y, robe)
		_px(image, 15 - half, y, hood_light)

	# Staff.
	var staff_x := 26 - phase
	_line(image, staff_x, 6 + bob, staff_x, 55, staff)
	_px(image, staff_x + 1, 6 + bob, BELL)
	_px(image, staff_x, 5 + bob, BELL_LIGHT)

	# Feet.
	_rect(image, 9 + phase, 52, 5, 3, OUTLINE)
	_rect(image, 17 - phase, 52, 5, 3, OUTLINE)
	_save(image, OUT_ENEMY + filename)


func _cuervo(filename: String, phase: int = 0) -> void:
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
	_rect(image, 21, 7 + phase, 6, 6, feather)
	_rect(image, 26, 9 + phase, 4, 2, Color("#6a5a42"))
	_px(image, 24, 9 + phase, eye)
	# Wing.
	for i in range(10):
		var wing_y := 11 + i / 3 + (phase if i % 2 == 0 else -phase)
		_hline(image, 6 + i, 14 + i / 2, wing_y, feather_light if i % 2 == 0 else feather)
	# Tail.
	_hline(image, 2, 8, 14, feather)
	_hline(image, 1, 7, 15, feather_light)
	# Claws.
	_px(image, 14, 18 + phase, BELL)
	_px(image, 18, 18 - phase, BELL)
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


func _light(filename: String) -> void:
	var image := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var center := Vector2(64, 64)
	for y in range(128):
		for x in range(128):
			var distance := Vector2(x, y).distance_to(center)
			if distance >= 64.0:
				continue
			var t := 1.0 - distance / 64.0
			var alpha: float = floorf(t * 4.0) / 4.0 * 0.55
			if (x + y) % 2 == 0 and t < 0.35:
				alpha *= 0.6
			_px(image, x, y, Color(1, 1, 1, alpha))
	_save(image, OUT_VFX + filename)


func _prop_candle(filename: String) -> void:
	var image := Image.create(16, 24, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	_rect(image, 5, 12, 6, 10, Color("#4a3524"))
	_rect(image, 6, 10, 4, 4, Color("#a86a2e"))
	_rect(image, 7, 8, 2, 3, Color("#e8a35a"))
	_px(image, 8, 6, Color("#f1d27a"))
	_px(image, 8, 5, Color("#f7e8a8"))
	_rect(image, 3, 22, 10, 2, Color("#2a211a"))
	_save(image, OUT_ENV + filename)


func _prop_chain(filename: String) -> void:
	var image := Image.create(8, 32, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	for i in range(8):
		var y := i * 4
		_px(image, 3, y, CHAIN)
		_px(image, 4, y + 1, CHAIN)
		_px(image, 3, y + 2, OUTLINE)
		_px(image, 2, y + 1, CHAIN)
	_save(image, OUT_ENV + filename)


func _prop_statue(filename: String) -> void:
	var image := Image.create(24, 40, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var stone := Color("#4a4a50")
	var light := Color("#6a6a72")
	_rect(image, 4, 34, 16, 6, stone)
	for y in range(8, 34):
		var t := float(y - 8) / 25.0
		var half := int(lerpf(4.0, 8.0, t))
		_hline(image, 12 - half, 12 + half, y, stone)
		_px(image, 12 - half, y, light)
	_rect(image, 8, 4, 8, 8, stone)
	_px(image, 10, 7, OUTLINE)
	_px(image, 13, 7, OUTLINE)
	_px(image, 9, 2, light)
	_save(image, OUT_ENV + filename)


func _prop_banner(filename: String) -> void:
	var image := Image.create(12, 32, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var cloth := Color("#5a2424")
	var cloth_light := Color("#7a3434")
	_rect(image, 2, 0, 8, 26, cloth)
	_rect(image, 3, 0, 2, 26, cloth_light)
	_px(image, 5, 24, Color(0, 0, 0, 0))
	_px(image, 7, 25, Color(0, 0, 0, 0))
	_px(image, 3, 26, Color(0, 0, 0, 0))
	_rect(image, 0, 0, 12, 2, BELL)
	_rect(image, 5, 8, 2, 8, BELL)
	_rect(image, 3, 10, 6, 2, BELL)
	_save(image, OUT_ENV + filename)


func _prop_crystal(filename: String) -> void:
	var image := Image.create(16, 24, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var crystal := Color("#4a8a84")
	var light := Color("#8ad0c8")
	_line(image, 8, 2, 4, 20, crystal)
	_line(image, 8, 2, 12, 20, crystal)
	_line(image, 4, 20, 12, 20, crystal)
	_line(image, 8, 2, 8, 20, light)
	_px(image, 7, 8, light)
	_rect(image, 2, 21, 12, 3, Color("#1a2a28"))
	_save(image, OUT_ENV + filename)


func _prop_skulls(filename: String) -> void:
	var image := Image.create(24, 16, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var bone := Color("#b9ae9a")
	var dark := Color("#6a6255")
	for i in range(4):
		var x := 2 + i * 5
		var y := 6 + (i % 2) * 4
		_rect(image, x, y, 5, 4, bone)
		_px(image, x + 1, y + 1, dark)
		_px(image, x + 3, y + 1, dark)
		_px(image, x + 2, y + 3, dark)
	_rect(image, 0, 13, 24, 3, Color("#2a211a"))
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


func _palette(top: String, bottom: String, far: String, near: String, accent: String) -> Dictionary:
	return {
		"sky_top": Color(top),
		"sky_bottom": Color(bottom),
		"far": Color(far),
		"near": Color(near),
		"accent": Color(accent),
	}


func _region_bg(filename: String, palette: Dictionary, motif: String) -> void:
	var image := Image.create(640, 360, false, Image.FORMAT_RGBA8)
	var top: Color = palette["sky_top"]
	var bottom: Color = palette["sky_bottom"]

	for y in range(360):
		var t := float(y) / 359.0
		var color := top.lerp(bottom, t)
		for x in range(640):
			_px(image, x, y, _quantize(color, 6, (x + y) % 2 == 0))

	match motif:
		"arches":
			_bg_arches(image, palette)
		"trees":
			_bg_trees(image, palette)
		"skulls":
			_bg_skulls(image, palette)
		"towers":
			_bg_towers(image, palette)
		"water":
			_bg_water(image, palette)
		"bell":
			_bg_bell(image, palette)

	var fog: Color = (palette["far"] as Color).lerp(palette["near"] as Color, 0.55)
	for y in range(250, 360):
		var t := float(y - 250) / 109.0
		for x in range(640):
			if (x + y) % 3 == 0:
				_blend(image, x, y, fog, 0.08 + t * 0.22)

	_save(image, OUT_ENV + filename)

	var mid := Image.create(640, 360, false, Image.FORMAT_RGBA8)
	mid.fill(Color(0, 0, 0, 0))
	match motif:
		"arches":
			_mid_arches(mid, palette)
		"trees":
			_mid_trees(mid, palette)
		"skulls":
			_mid_skulls(mid, palette)
		"towers":
			_mid_towers(mid, palette)
		"water":
			_mid_water(mid, palette)
		"bell":
			_mid_bell(mid, palette)
	_save(mid, OUT_ENV + filename.replace("__placeholder.png", "_mid__placeholder.png"))


func _quantize(color: Color, levels: int, dither: bool) -> Color:
	var step := 1.0 / float(levels)
	var offset := step * 0.5 if dither else 0.0
	return Color(
		clampf(floor((color.r + offset) / step) * step, 0.0, 1.0),
		clampf(floor((color.g + offset) / step) * step, 0.0, 1.0),
		clampf(floor((color.b + offset) / step) * step, 0.0, 1.0),
		1.0
	)


func _blend(image: Image, x: int, y: int, color: Color, alpha: float) -> void:
	if x < 0 or y < 0 or x >= image.get_width() or y >= image.get_height():
		return
	var base := image.get_pixel(x, y)
	image.set_pixel(x, y, base.lerp(color, clampf(alpha, 0.0, 1.0)))


func _bg_arches(image: Image, palette: Dictionary) -> void:
	var far: Color = palette["far"]
	var near: Color = palette["near"]
	var accent: Color = palette["accent"]

	_rect(image, 0, 300, 640, 60, near)
	for i in range(4):
		var x := 36 + i * 160
		_rect(image, x, 118, 28, 242, far)
		_rect(image, x + 8, 106, 12, 254, far.lightened(0.08))
		for y in range(70, 108):
			var t := float(y - 70) / 37.0
			var half := int(lerpf(34.0, 18.0, t))
			_hline(image, x + 14 - half, x + 14 + half, y, far)
		_rect(image, x + 7, 128, 14, 42, accent.darkened(0.72))
		_px(image, x + 13, 138, accent)
		_px(image, x + 14, 149, accent.darkened(0.2))
		_rect(image, x - 6, 352, 44, 8, near)


func _bg_trees(image: Image, palette: Dictionary) -> void:
	var far: Color = palette["far"]
	var near: Color = palette["near"]
	var accent: Color = palette["accent"]

	_rect(image, 0, 320, 640, 40, near)
	for i in range(6):
		var x := 24 + i * 112
		_rect(image, x, 150, 9, 210, near)
		_px(image, x + 2, 160, far.lightened(0.1))
		for j in range(7):
			var y := 160 + j * 20
			var direction := -1 if j % 2 == 0 else 1
			_line(image, x + 4, y, x + 4 + direction * (18 + j * 3), y - 13, far)
		_rect(image, x - 14, 138, 34, 10, far.darkened(0.2))
	for i in range(26):
		var x := (i * 97) % 640
		var y := 80 + (i * 53) % 220
		_px(image, x, y, accent.darkened(0.45))


func _bg_skulls(image: Image, palette: Dictionary) -> void:
	var far: Color = palette["far"]
	var near: Color = palette["near"]

	_rect(image, 0, 330, 640, 30, near)
	for row in range(6):
		for col in range(17):
			var x := 8 + col * 38
			var y := 160 + row * 28
			_rect(image, x, y, 10, 8, far)
			_px(image, x + 2, y + 3, near)
			_px(image, x + 7, y + 3, near)
			_px(image, x + 4, y + 6, near)
			_px(image, x + 5, y + 6, near)
	for i in range(5):
		var x := 60 + i * 130
		_rect(image, x, 110, 12, 250, far.darkened(0.25))


func _bg_towers(image: Image, palette: Dictionary) -> void:
	var far: Color = palette["far"]
	var near: Color = palette["near"]
	var accent: Color = palette["accent"]

	_rect(image, 0, 280, 640, 80, near)
	for i in range(4):
		var x := 30 + i * 170
		_rect(image, x, 110, 64, 250, far)
		for battlement in range(4):
			_rect(image, x + battlement * 17, 98, 10, 14, far)
		_rect(image, x + 24, 150, 16, 26, accent.darkened(0.75))
		_px(image, x + 32, 162, accent)
		_rect(image, x - 8, 352, 80, 8, near)
	for i in range(60):
		var x := (i * 71) % 640
		var y := (i * 43) % 360
		_px(image, x, y, Color(0.55, 0.62, 0.72, 0.35))


func _bg_water(image: Image, palette: Dictionary) -> void:
	var far: Color = palette["far"]
	var near: Color = palette["near"]
	var accent: Color = palette["accent"]

	_rect(image, 0, 230, 640, 130, near.darkened(0.15))
	for i in range(5):
		var x := 40 + i * 140
		_rect(image, x, 90, 22, 270, far)
		_rect(image, x + 7, 78, 8, 282, far.lightened(0.08))
		_rect(image, x - 10, 348, 42, 12, near)
	for i in range(40):
		var x := (i * 73) % 640
		var y := 150 + (i * 37) % 190
		_px(image, x, y, accent.darkened(0.3))
		if i % 3 == 0:
			_px(image, x + 1, y - 1, accent)
	for y in range(260, 360):
		if y % 4 == 0:
			_hline(image, 0, 639, y, far.darkened(0.1))


func _bg_bell(image: Image, palette: Dictionary) -> void:
	var far: Color = palette["far"]
	var near: Color = palette["near"]
	var accent: Color = palette["accent"]

	# Broken bell silhouette.
	for y in range(50, 310):
		var t := float(y - 50) / 259.0
		var half := int(lerpf(34.0, 122.0, t))
		_hline(image, 320 - half, 320 + half, y, far.darkened(0.25))
	# Crack.
	for i in range(32):
		_px(image, 330 + (i % 3) * 2, 62 + i * 7, near)
	# Arch.
	for y in range(18, 92):
		var t := float(y - 18) / 73.0
		var half := int(lerpf(46.0, 190.0, t))
		_hline(image, 320 - half, 320 - half + 6, y, near)
		_hline(image, 320 + half - 6, 320 + half, y, near)
	# Golden glow.
	for i in range(14):
		var angle := lerpf(PI, TAU, float(i) / 13.0)
		_px(image, 320 + int(cos(angle) * 80.0), 190 + int(sin(angle) * 40.0), accent.darkened(0.2))
	_rect(image, 0, 344, 640, 16, near)


func _mid_arches(image: Image, palette: Dictionary) -> void:
	var near: Color = palette["near"]
	var accent: Color = palette["accent"]
	var color := Color(near.r, near.g, near.b, 0.82)
	for side in [0, 1]:
		var x := 0 if side == 0 else 570
		_rect(image, x, 40, 70, 320, color)
		for y in range(20, 60):
			var t := float(y - 20) / 39.0
			var half := int(lerpf(30.0, 52.0, t))
			_hline(image, x + 35 - half, x + 35 + half, y, color)
	for i in range(5):
		_px(image, 120 + i * 100, 18 + (i % 3) * 16, Color(accent.r, accent.g, accent.b, 0.35))


func _mid_trees(image: Image, palette: Dictionary) -> void:
	var near: Color = palette["near"]
	var color := Color(near.r, near.g, near.b, 0.85)
	_rect(image, 0, 30, 36, 330, color)
	_rect(image, 604, 50, 36, 310, color)
	_rect(image, 0, 0, 640, 28, color)
	for i in range(8):
		var x := 12 + i * 18
		_line(image, x, 40, x + (i % 2) * 22 - 11, 90 + i * 4, color)
	for i in range(6):
		_line(image, 622 - i * 10, 60, 640 - i * 6, 110 + i * 8, color)


func _mid_skulls(image: Image, palette: Dictionary) -> void:
	var near: Color = palette["near"]
	var color := Color(near.r, near.g, near.b, 0.82)
	_rect(image, 0, 80, 44, 280, color)
	_rect(image, 596, 80, 44, 280, color)
	for i in range(10):
		var x := 8 + (i % 2) * 12
		var y := 120 + i * 24
		_rect(image, x, y, 10, 8, color.lightened(0.08))
		_px(image, x + 2, y + 3, Color(0, 0, 0, 0.65))
		_px(image, x + 7, y + 3, Color(0, 0, 0, 0.65))


func _mid_towers(image: Image, palette: Dictionary) -> void:
	var near: Color = palette["near"]
	var color := Color(near.r, near.g, near.b, 0.85)
	_rect(image, 0, 0, 60, 360, color)
	_rect(image, 580, 0, 60, 360, color)
	_rect(image, 0, 330, 640, 30, color)
	for i in range(6):
		_rect(image, i * 110, 340, 60, 20, color)


func _mid_water(image: Image, palette: Dictionary) -> void:
	var near: Color = palette["near"]
	var color := Color(near.r, near.g, near.b, 0.72)
	_rect(image, 0, 300, 640, 60, color)
	for i in range(6):
		var x := 20 + i * 110
		for j in range(8):
			_px(image, x + (j % 3), 180 + j * 18, color)
		_line(image, x, 180, x + 14, 300, Color(color.r, color.g, color.b, 0.45))


func _mid_bell(image: Image, palette: Dictionary) -> void:
	var near: Color = palette["near"]
	var accent: Color = palette["accent"]
	var color := Color(near.r, near.g, near.b, 0.8)
	_rect(image, 0, 0, 46, 360, color)
	_rect(image, 594, 0, 46, 360, color)
	for i in range(6):
		_px(image, 320, i * 18, Color(accent.r, accent.g, accent.b, 0.35))
	for y in range(0, 120):
		_px(image, 320 + int(sin(y * 0.1) * 3.0), y, color)


func _menu_background(filename: String) -> void:
	var image := Image.create(640, 360, false, Image.FORMAT_RGBA8)
	var sky_top := Color("#07060a")
	var horizon := Color("#3a2c1e")

	for y in range(360):
		var t := clampf(float(y) / 240.0, 0.0, 1.0)
		var color := sky_top.lerp(horizon, t)
		for x in range(640):
			_px(image, x, y, _quantize(color, 8, (x + y) % 2 == 0))

	var far := Color("#17130f")
	var near := Color("#09080a")
	var accent := Color("#8a6a3a")

	# Distant mountain line.
	for x in range(640):
		var height := 214 + int(sin(x * 0.02) * 8.0 + sin(x * 0.007) * 14.0)
		_rect(image, x, height, 1, 360 - height, far.darkened(0.25))

	# Warm horizon glow.
	for y in range(196, 238):
		var alpha := 0.18 * (1.0 - absf(y - 216.0) / 22.0)
		for x in range(640):
			if (x + y) % 2 == 0:
				_blend(image, x, y, Color("#8a5a2a"), alpha)

	# Central gothic tower.
	_rect(image, 314, 96, 12, 220, near)
	_rect(image, 306, 152, 28, 168, near)
	_rect(image, 296, 214, 48, 108, near)
	for y in range(52, 97):
		var t := float(y - 52) / 44.0
		var half := int(lerpf(1.0, 6.0, t))
		_hline(image, 320 - half, 320 + half, y, near)
	for side in [-1, 1]:
		var base_x: int = 320 + int(side) * 22
		for y in range(120, 180):
			var t := float(y - 120) / 59.0
			var half := int(lerpf(1.0, 4.0, t))
			_hline(image, base_x - half, base_x + half, y, near)
	for i in range(6):
		_px(image, 318, 120 + i * 24, accent.darkened(0.15))
		_px(image, 321, 132 + i * 24, accent.darkened(0.3))

	# Ruined columns.
	for i in range(6):
		var x := 18 + i * 108
		var height := 58 + (i * 37) % 76
		_rect(image, x, 266 - height, 11, height, far)
		_rect(image, x - 4, 266 - height, 19, 6, far)
		_px(image, x + 2, 266 - height - 3, far)
		_px(image, x + 7, 266 - height - 5, far)

	# Foreground rubble.
	for x in range(640):
		var height := 300 + int(sin(x * 0.05) * 6.0 + sin(x * 0.013) * 12.0)
		_rect(image, x, height, 1, 360 - height, near)

	# Fog.
	for y in range(228, 360):
		var t := float(y - 228) / 131.0
		for x in range(640):
			if (x + y) % 3 == 0:
				_blend(image, x, y, Color("#2a241c"), 0.06 + t * 0.18)

	# Ash / birds.
	for i in range(46):
		var x := (i * 73) % 640
		var y := 84 + (i * 41) % 168
		_px(image, x, y, Color(0.28, 0.24, 0.19, 0.7))

	# Vignette.
	for y in range(360):
		for x in range(640):
			var dx := absf(x - 320.0) / 320.0
			var dy := absf(y - 180.0) / 180.0
			var v := maxf(dx, dy)
			if v > 0.6:
				_blend(image, x, y, Color.BLACK, (v - 0.6) / 0.4 * 0.55)

	_save(image, OUT_ENV + filename)
