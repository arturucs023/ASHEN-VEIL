extends SceneTree

## SVG-authored enemy and boss frames. Each pose is a distinct parametric rig
## state (limbs, cloak, weapon and head repositioned), never a duplicated frame.
## SVG is the source; Godot rasterizes it and the result is snapped to a fixed
## palette and saved as PNG for runtime use.

const OUT := "res://assets/art/characters/enemies/"
const OUT_BOSS := "res://assets/art/characters/bosses/"

const PEREGRINO_PALETTE: Array[String] = [
	"#0b0a0c", "#151216", "#211c20", "#31282a", "#46352f", "#5c4636",
	"#7a5c3e", "#9a7a4e", "#c2a06a", "#3a3730", "#6d7079", "#8a8276",
]
const CUERVO_PALETTE: Array[String] = [
	"#08090b", "#12151a", "#1d2229", "#2a3138", "#3c4650", "#5a6470",
	"#888f98", "#b9bcc2", "#b08a4a", "#6e2b2b",
]
const SEPULTURERO_PALETTE: Array[String] = [
	"#0b0908", "#161210", "#241d18", "#3a2d24", "#4a3428", "#6a4a34",
	"#8a6644", "#b08a56", "#d8b880", "#3a3834", "#6a665e", "#9a9484",
	"#7a3a28", "#b8a890", "#d8a860", "#5a3a24",
]

const P_DEEP := Color("#0b0a0c")
const P_CLOTH := Color("#31282a")
const P_CLOTH_LIGHT := Color("#46352f")
const P_LEATHER := Color("#5c4636")
const P_LEATHER_LIGHT := Color("#7a5c3e")
const P_GOLD := Color("#9a7a4e")
const P_BONE := Color("#c2a06a")
const P_CHAIN := Color("#6d7079")

const C_DEEP := Color("#08090b")
const C_BODY := Color("#1d2229")
const C_BODY_LIGHT := Color("#3c4650")
const C_WING := Color("#5a6470")
const C_FEATHER := Color("#888f98")
const C_BEAK := Color("#b08a4a")

const S_DEEP := Color("#0b0908")
const S_CLOTH := Color("#241d18")
const S_CLOTH_LIGHT := Color("#3a2d24")
const S_LEATHER := Color("#4a3428")
const S_LEATHER_LIGHT := Color("#6a4a34")
const S_METAL := Color("#6a665e")
const S_METAL_LIGHT := Color("#9a9484")
const S_BONE := Color("#b8a890")
const S_EYE := Color("#d8a860")
const S_WOOD := Color("#5a3a24")
const S_RUST := Color("#7a3a28")


func _initialize() -> void:
	var peregrino := SvgArt.palette(PEREGRINO_PALETTE)
	_generate_peregrino(peregrino)
	var cuervo := SvgArt.palette(CUERVO_PALETTE)
	_generate_cuervo(cuervo)
	var sepulturero := SvgArt.palette(SEPULTURERO_PALETTE)
	_generate_sepulturero(sepulturero)
	print("SVG enemy and boss frames generated.")
	quit(0)


func _save(filename: String, width: int, height: int, body: String, colors: Array[Color], boss: bool = false) -> void:
	var path := OUT_BOSS + filename if boss else OUT + filename
	SvgArt.rasterize(SvgArt.document(width, height, body), path, colors)


# ---------------------------------------------------------------------------
# Peregrino sin Nombre — hooded pilgrim with a staff (32x56)
# ---------------------------------------------------------------------------

func _generate_peregrino(colors: Array[Color]) -> void:
	_save("peregrino_idle_01__placeholder.png", 32, 56, _peregrino({"bob": 0}), colors)
	_save("peregrino_idle_02__placeholder.png", 32, 56, _peregrino({"bob": 1, "arm": 1}), colors)
	_save("peregrino_run_01__placeholder.png", 32, 56, _peregrino({"bob": 0, "leg_left": -2, "leg_right": 2, "arm": -1}), colors)
	_save("peregrino_run_02__placeholder.png", 32, 56, _peregrino({"bob": 1, "crouch": 1}), colors)
	_save("peregrino_run_03__placeholder.png", 32, 56, _peregrino({"bob": 0, "leg_left": 2, "leg_right": -2, "arm": 1}), colors)
	_save("peregrino_run_04__placeholder.png", 32, 56, _peregrino({"bob": 1, "crouch": 1}), colors)
	_save("peregrino_attack_windup__placeholder.png", 32, 56, _peregrino({"bob": -1, "staff": -4, "lean": -2}), colors)
	_save("peregrino_attack_active__placeholder.png", 32, 56, _peregrino({"bob": 0, "staff": 6, "lean": 3}), colors)
	_save("peregrino_attack_recover__placeholder.png", 32, 56, _peregrino({"bob": 1, "staff": 2, "lean": 1}), colors)
	_save("peregrino_hurt__placeholder.png", 32, 56, _peregrino({"bob": -1, "lean": -4, "hurt": true}), colors)
	_save("peregrino_death_01__placeholder.png", 32, 56, _peregrino_dead(1), colors)
	_save("peregrino_death_02__placeholder.png", 32, 56, _peregrino_dead(2), colors)


func _peregrino(pose: Dictionary) -> String:
	var parts: Array[String] = []
	var bob: int = int(pose.get("bob", 0))
	var crouch: int = int(pose.get("crouch", 0))
	var leg_left: int = int(pose.get("leg_left", 0))
	var leg_right: int = int(pose.get("leg_right", 0))
	var arm: int = int(pose.get("arm", 0))
	var staff: int = int(pose.get("staff", 0))
	var lean: int = int(pose.get("lean", 0))
	var hurt: bool = bool(pose.get("hurt", false))
	var top := 2 + bob
	var hem := 50 - crouch
	var cx := 16 + lean

	# Tattered robe.
	parts.append(SvgArt.path(
		"M %d %d Q %d %d %d %d L %d %d Q %d %d %d %d Z" % [
			cx - 5, top + 18, cx - 9, top + 34, cx - 10, hem,
			cx + 10, hem, cx + 9, top + 34, cx + 5, top + 18,
		], P_CLOTH
	))
	parts.append(SvgArt.path(
		"M %d %d L %d %d L %d %d L %d %d Z" % [cx - 5, top + 18, cx - 2, hem - 2, cx + 3, hem - 2, cx + 5, top + 18], P_CLOTH_LIGHT
	))
	for i in range(5):
		var x := cx - 10 + i * 5
		parts.append(SvgArt.path("M %d %d L %d %d L %d %d Z" % [x, hem, x + 2, hem + 3, x + 4, hem], P_CLOTH))

	# Legs and boots.
	parts.append(SvgArt.rect(cx - 4 + leg_left, hem - 6, 4, 8, P_DEEP))
	parts.append(SvgArt.rect(cx + 1 + leg_right, hem - 6, 4, 8, P_DEEP))
	parts.append(SvgArt.rect(cx - 5 + leg_left, 52, 6, 2, P_LEATHER))
	parts.append(SvgArt.rect(cx + 1 + leg_right, 52, 6, 2, P_LEATHER))

	# Hood and mask.
	parts.append(SvgArt.path(
		"M %d %d Q %d %d %d %d L %d %d Q %d %d %d %d Z" % [
			cx - 5, top + 3, cx, top - 2, cx + 5, top + 3,
			cx + 6, top + 15, cx, top + 19, cx - 6, top + 15,
		], P_LEATHER
	))
	parts.append(SvgArt.path("M %d %d Q %d %d %d %d L %d %d Q %d %d %d %d Z" % [
		cx - 3, top + 4, cx, top + 1, cx + 3, top + 4,
		cx + 4, top + 13, cx, top + 16, cx - 4, top + 13,
	], P_DEEP))
	parts.append(SvgArt.rect(cx - 2, top + 7, 2, 1, P_BONE))
	parts.append(SvgArt.rect(cx + 1, top + 7, 2, 1, P_BONE))

	# Sash and belt.
	parts.append(SvgArt.rect(cx - 6, top + 25, 13, 3, P_LEATHER_LIGHT))
	parts.append(SvgArt.rect(cx - 1, top + 25, 3, 3, P_GOLD))
	parts.append(SvgArt.stroke_path("M %d %d L %d %d" % [cx - 4, top + 18, cx + 4, top + 28], P_LEATHER_LIGHT, 1.0))

	# Staff arm.
	var hand_y := top + 24 + arm
	parts.append(SvgArt.line(cx + 5, top + 20, cx + 9, hand_y, P_CLOTH_LIGHT, 2.0))
	parts.append(SvgArt.circle(cx + 9, hand_y, 2, P_BONE))
	var staff_x := cx + 10 + staff
	parts.append(SvgArt.line(staff_x, 4, staff_x, 54, P_LEATHER_LIGHT, 2.0))
	parts.append(SvgArt.ellipse(staff_x, 5, 3, 4, P_GOLD))

	if hurt:
		parts.append(SvgArt.line(cx + 3, top + 10, cx + 8, top + 15, Color("#6e2b2b"), 1.0))
	return "".join(parts)


func _peregrino_dead(stage: int) -> String:
	var parts: Array[String] = []
	if stage == 1:
		parts.append(SvgArt.path("M 6 48 Q 16 36 26 48 L 28 54 L 4 54 Z", P_CLOTH))
		parts.append(SvgArt.ellipse(12, 42, 5, 5, P_LEATHER))
		parts.append(SvgArt.rect(9, 40, 2, 1, P_BONE))
		parts.append(SvgArt.line(24, 40, 29, 52, P_LEATHER_LIGHT, 2.0))
	else:
		parts.append(SvgArt.rect(3, 49, 26, 6, P_CLOTH))
		parts.append(SvgArt.ellipse(9, 47, 6, 4, P_LEATHER))
		parts.append(SvgArt.line(22, 44, 28, 52, P_LEATHER_LIGHT, 2.0))
		parts.append(SvgArt.rect(6, 53, 20, 2, P_DEEP))
	return "".join(parts)


# ---------------------------------------------------------------------------
# Cuervo de Ceniza — flying ash crow (32x24)
# ---------------------------------------------------------------------------

func _generate_cuervo(colors: Array[Color]) -> void:
	_save("cuervo_idle_01__placeholder.png", 32, 24, _cuervo({"wing": 0}), colors)
	_save("cuervo_idle_02__placeholder.png", 32, 24, _cuervo({"wing": 1}), colors)
	_save("cuervo_fly_01__placeholder.png", 32, 24, _cuervo({"wing": -3, "fly": true}), colors)
	_save("cuervo_fly_02__placeholder.png", 32, 24, _cuervo({"wing": 3, "fly": true}), colors)
	_save("cuervo_attack__placeholder.png", 32, 24, _cuervo({"wing": 2, "beak": 3, "dive": true}), colors)
	_save("cuervo_attack_recover__placeholder.png", 32, 24, _cuervo({"wing": -2, "beak": 1, "recover": true}), colors)
	_save("cuervo_hurt__placeholder.png", 32, 24, _cuervo({"wing": -2, "hurt": true}), colors)
	_save("cuervo_death__placeholder.png", 32, 24, _cuervo_dead(), colors)


func _cuervo(pose: Dictionary) -> String:
	var parts: Array[String] = []
	var wing: int = int(pose.get("wing", 0))
	var beak: int = int(pose.get("beak", 0))
	var fly: bool = bool(pose.get("fly", false))
	var dive: bool = bool(pose.get("dive", false))
	var hurt: bool = bool(pose.get("hurt", false))
	var recover: bool = bool(pose.get("recover", false))
	var cy := 10 if recover else (12 if not dive else 15)
	var wing_tip := 4 - wing

	# Far wing.
	parts.append(SvgArt.polygon([
		Vector2(14, cy - 2), Vector2(6, wing_tip), Vector2(2, wing_tip + 4),
		Vector2(9, cy + 2),
	], C_BODY))
	# Body and tail.
	parts.append(SvgArt.ellipse(17, cy, 8, 5, C_BODY))
	parts.append(SvgArt.polygon([
		Vector2(23, cy - 2), Vector2(31, cy - 5 + wing / 2), Vector2(29, cy + 3), Vector2(22, cy + 3),
	], C_BODY_LIGHT))
	# Head.
	parts.append(SvgArt.ellipse(11, cy - 3, 4, 4, C_BODY))
	parts.append(SvgArt.polygon([
		Vector2(8, cy - 4), Vector2(2 - beak, cy - 3), Vector2(8, cy - 1),
	], C_BEAK))
	parts.append(SvgArt.rect(9, cy - 4, 2, 2, S_EYE))
	# Near wing.
	parts.append(SvgArt.polygon([
		Vector2(15, cy - 2), Vector2(12, wing_tip - 1), Vector2(7, wing_tip + 2),
		Vector2(13, cy + 3),
	], C_WING))
	for i in range(3):
		parts.append(SvgArt.line(13, wing_tip + 1 + i, 8 + i, wing_tip + 5 + i, C_FEATHER, 1.0))
	# Legs tucked while flying.
	if fly:
		parts.append(SvgArt.line(17, cy + 4, 16, cy + 7, C_BEAK, 1.0))
		parts.append(SvgArt.line(20, cy + 4, 21, cy + 7, C_BEAK, 1.0))
	if hurt:
		parts.append(SvgArt.line(12, cy - 6, 16, cy - 2, Color("#6e2b2b"), 1.0))
	return "".join(parts)


func _cuervo_dead() -> String:
	var parts: Array[String] = []
	parts.append(SvgArt.ellipse(16, 20, 9, 3, C_BODY))
	parts.append(SvgArt.ellipse(8, 18, 4, 3, C_BODY_LIGHT))
	parts.append(SvgArt.polygon([Vector2(5, 18), Vector2(1, 19), Vector2(5, 20)], C_BEAK))
	parts.append(SvgArt.polygon([Vector2(20, 19), Vector2(30, 16), Vector2(29, 21), Vector2(19, 21)], C_WING))
	return "".join(parts)


# ---------------------------------------------------------------------------
# El Sepulturero de Nombres — armoured gravedigger with a shovel (65x88)
# ---------------------------------------------------------------------------

func _generate_sepulturero(colors: Array[Color]) -> void:
	_save("sepulturero_idle_01__placeholder.png", 65, 88, _sepulturero({"bob": 0}), colors, true)
	_save("sepulturero_idle_02__placeholder.png", 65, 88, _sepulturero({"bob": 1, "chain": 2}), colors, true)
	_save("sepulturero_walk_01__placeholder.png", 65, 88, _sepulturero({"bob": 0, "leg_left": -2, "leg_right": 2, "sway": -2}), colors, true)
	_save("sepulturero_walk_02__placeholder.png", 65, 88, _sepulturero({"bob": 1, "crouch": 1}), colors, true)
	_save("sepulturero_walk_03__placeholder.png", 65, 88, _sepulturero({"bob": 0, "leg_left": 2, "leg_right": -2, "sway": 2}), colors, true)
	_save("sepulturero_walk_04__placeholder.png", 65, 88, _sepulturero({"bob": 1, "crouch": 1}), colors, true)
	_save("sepulturero_attack_windup__placeholder.png", 65, 88, _sepulturero({"bob": -1, "shovel": "windup", "lean": -3}), colors, true)
	_save("sepulturero_attack_active__placeholder.png", 65, 88, _sepulturero({"bob": 1, "shovel": "slam", "lean": 4, "impact": true}), colors, true)
	_save("sepulturero_attack_recover__placeholder.png", 65, 88, _sepulturero({"bob": 2, "crouch": 3, "shovel": "recover", "lean": 2}), colors, true)
	_save("sepulturero_sweep_windup__placeholder.png", 65, 88, _sepulturero({"bob": -1, "shovel": "sweep_windup", "sway": -4}), colors, true)
	_save("sepulturero_sweep_active__placeholder.png", 65, 88, _sepulturero({"bob": 0, "shovel": "sweep_active", "sway": 6}), colors, true)
	_save("sepulturero_hurt__placeholder.png", 65, 88, _sepulturero({"bob": -2, "lean": -5, "hurt": true}), colors, true)
	_save("sepulturero_stagger__placeholder.png", 65, 88, _sepulturero({"bob": 2, "crouch": 4, "lean": 3, "hurt": true}), colors, true)
	_save("sepulturero_phase__placeholder.png", 65, 88, _sepulturero({"bob": -1, "phase": true, "shovel": "windup"}), colors, true)
	_save("sepulturero_death_01__placeholder.png", 65, 88, _sepulturero_dead(1), colors, true)
	_save("sepulturero_death_02__placeholder.png", 65, 88, _sepulturero_dead(2), colors, true)


func _sepulturero(pose: Dictionary) -> String:
	var parts: Array[String] = []
	var bob: int = int(pose.get("bob", 0))
	var crouch: int = int(pose.get("crouch", 0))
	var leg_left: int = int(pose.get("leg_left", 0))
	var leg_right: int = int(pose.get("leg_right", 0))
	var sway: int = int(pose.get("sway", 0))
	var lean: int = int(pose.get("lean", 0))
	var chain: int = int(pose.get("chain", 0))
	var shovel: String = str(pose.get("shovel", "idle"))
	var hurt: bool = bool(pose.get("hurt", false))
	var phase: bool = bool(pose.get("phase", false))
	var impact: bool = bool(pose.get("impact", false))
	var cx := 32 + lean
	var top := 4 + bob
	var hem := 82 - crouch

	# Heavy cloak silhouette.
	parts.append(SvgArt.path(
		"M %d %d Q %d %d %d %d L %d %d Q %d %d %d %d Z" % [
			cx - 9, top + 22, cx - 16, top + 44, cx - 20 + sway, hem,
			cx + 20 + sway, hem, cx + 16, top + 44, cx + 9, top + 22,
		], S_CLOTH
	))
	parts.append(SvgArt.path(
		"M %d %d Q %d %d %d %d L %d %d Q %d %d %d %d Z" % [
			cx - 9, top + 22, cx - 13, top + 44, cx - 14 + sway, hem - 2,
			cx - 3 + sway, hem - 2, cx - 2, top + 44, cx - 2, top + 24,
		], S_CLOTH_LIGHT
	))
	# Ragged hem.
	for i in range(8):
		var x := cx - 20 + i * 5 + sway
		parts.append(SvgArt.path("M %d %d L %d %d L %d %d Z" % [x, hem, x + 2, hem + 5, x + 5, hem], S_CLOTH))

	# Legs and boots.
	parts.append(SvgArt.rect(cx - 9 + leg_left, hem - 14, 7, 16, S_DEEP))
	parts.append(SvgArt.rect(cx + 3 + leg_right, hem - 14, 7, 16, S_DEEP))
	parts.append(SvgArt.rect(cx - 11 + leg_left, 82, 10, 4, S_LEATHER))
	parts.append(SvgArt.rect(cx + 2 + leg_right, 82, 10, 4, S_LEATHER))

	# Wide hood and skull mask.
	parts.append(SvgArt.path(
		"M %d %d L %d %d Q %d %d %d %d L %d %d Q %d %d %d %d Q %d %d %d %d Z" % [
			cx - 12, top + 6, cx - 8, top, cx, top - 4, cx + 8, top,
			cx + 12, top + 6, cx + 11, top + 15, cx, top + 19,
			cx - 11, top + 15, cx - 12, top + 6,
		], S_LEATHER
	))
	parts.append(SvgArt.path(
		"M %d %d Q %d %d %d %d L %d %d Q %d %d %d %d Z" % [
			cx - 7, top + 7, cx, top + 2, cx + 7, top + 7,
			cx + 7, top + 16, cx, top + 20, cx - 7, top + 16,
		], S_DEEP
	))
	parts.append(SvgArt.ellipse(cx, top + 13, 5, 6, S_BONE))
	parts.append(SvgArt.rect(cx - 4, top + 12, 3, 2, S_EYE if phase else S_DEEP))
	parts.append(SvgArt.rect(cx + 2, top + 12, 3, 2, S_EYE if phase else S_DEEP))
	parts.append(SvgArt.rect(cx - 1, top + 17, 3, 1, S_DEEP))

	# Pauldrons and torso plates.
	parts.append(SvgArt.ellipse(cx - 14, top + 24, 8, 6, S_METAL))
	parts.append(SvgArt.ellipse(cx + 14, top + 24, 8, 6, S_METAL))
	parts.append(SvgArt.rect(cx - 9, top + 20, 18, 32, S_LEATHER))
	parts.append(SvgArt.path("M %d %d L %d %d L %d %d L %d %d Z" % [
		cx - 8, top + 22, cx + 8, top + 22, cx + 6, top + 48, cx - 6, top + 48,
	], S_METAL))
	parts.append(SvgArt.line(cx, top + 22, cx, top + 48, S_METAL_LIGHT, 1.0))
	for i in range(3):
		parts.append(SvgArt.rect(cx - 7, top + 28 + i * 7, 14, 2, S_LEATHER_LIGHT))
		parts.append(SvgArt.rect(cx - 1, top + 28 + i * 7, 2, 2, S_METAL_LIGHT))
	parts.append(SvgArt.rect(cx - 10, top + 47, 20, 4, S_LEATHER_LIGHT))

	# Hanging chains.
	for i in range(5):
		var y := top + 30 + i * 6 + chain
		parts.append(SvgArt.ellipse(cx - 17, y, 2, 3, S_METAL_LIGHT))
		parts.append(SvgArt.ellipse(cx - 17, y + 2, 1, 2, S_DEEP))

	# Shovel, posed explicitly per state.
	parts.append(_shovel(shovel, cx))

	if hurt:
		parts.append(SvgArt.line(cx + 8, top + 18, cx + 14, top + 26, S_RUST, 2.0))
	if impact:
		parts.append(SvgArt.circle(18, 76, 6, Color(S_EYE.r, S_EYE.g, S_EYE.b, 0.35)))
	return "".join(parts)


func _shovel(pose: String, cx: int) -> String:
	var parts: Array[String] = []
	var top_a := Vector2(cx + 18, 20)
	var blade := "M 50 66 L 62 66 L 64 82 L 48 82 Z"
	match pose:
		"windup":
			top_a = Vector2(cx + 12, 16)
			blade = "M 46 14 L 60 18 L 56 36 L 42 32 Z"
		"slam":
			top_a = Vector2(cx + 18, 18)
			blade = "M 16 70 L 32 70 L 34 84 L 14 84 Z"
		"recover":
			top_a = Vector2(cx + 16, 24)
			blade = "M 40 66 L 52 66 L 54 80 L 38 80 Z"
		"sweep_windup":
			top_a = Vector2(cx + 18, 26)
			blade = "M 44 40 L 60 42 L 58 58 L 42 56 Z"
		"sweep_active":
			top_a = Vector2(cx + 16, 22)
			blade = "M 8 50 L 24 44 L 26 60 L 10 66 Z"
	parts.append(SvgArt.line(top_a.x, top_a.y, _blade_center(blade).x, _blade_center(blade).y, S_WOOD, 3.0))
	parts.append(SvgArt.path(blade, S_METAL))
	parts.append(SvgArt.line(_blade_center(blade).x - 5, _blade_center(blade).y - 4, _blade_center(blade).x - 5, _blade_center(blade).y + 5, S_METAL_LIGHT, 1.0))
	parts.append(SvgArt.rect(int(top_a.x) - 3, int(top_a.y) - 2, 7, 5, S_RUST))
	return "".join(parts)


func _blade_center(path: String) -> Vector2:
	# Blade paths are axis-aligned or near-axis-aligned; average the numeric tokens.
	var tokens := path.split(" ")
	var xs: Array[float] = []
	var ys: Array[float] = []
	for i in range(tokens.size()):
		var token := tokens[i].strip_edges()
		if token == "M" or token == "L" or token == "Z":
			continue
		var comma := token.find(",")
		if comma == -1:
			continue
		xs.append(float(token.substr(0, comma)))
		ys.append(float(token.substr(comma + 1)))
	if xs.is_empty():
		return Vector2.ZERO
	var sx := 0.0
	var sy := 0.0
	for value in xs:
		sx += value
	for value in ys:
		sy += value
	return Vector2(sx / xs.size(), sy / ys.size())


func _sepulturero_dead(stage: int) -> String:
	var parts: Array[String] = []
	if stage == 1:
		parts.append(SvgArt.path("M 8 74 Q 32 52 56 74 L 60 84 L 4 84 Z", S_CLOTH))
		parts.append(SvgArt.ellipse(20, 66, 8, 7, S_LEATHER))
		parts.append(SvgArt.rect(14, 64, 3, 2, S_EYE))
		parts.append(SvgArt.line(48, 62, 58, 82, S_WOOD, 3.0))
		parts.append(SvgArt.path("M 52 74 L 62 74 L 64 84 L 50 84 Z", S_METAL))
	else:
		parts.append(SvgArt.rect(4, 76, 58, 8, S_CLOTH))
		parts.append(SvgArt.ellipse(14, 74, 9, 5, S_LEATHER_LIGHT))
		parts.append(SvgArt.rect(9, 73, 3, 2, S_EYE))
		parts.append(SvgArt.line(46, 70, 58, 84, S_WOOD, 3.0))
		parts.append(SvgArt.rect(2, 84, 62, 3, S_DEEP))
	return "".join(parts)
