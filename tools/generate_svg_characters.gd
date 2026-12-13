extends SceneTree

## SVG-authored character frames. The Veedor is built from a parametric rig:
## cloak, veil, bell pauldron, chain arm and legs move together per pose.
## Output keeps the existing player filenames so the game can use them directly.

const OUT := "res://assets/art/characters/player/"

const PALETTE: Array[String] = [
	"#0b0a0f", "#15131a", "#24222c", "#3a3744", "#4a4654", "#5d5a66",
	"#8a8794", "#b9b5c2", "#d8cfc0", "#b08a4a", "#d8b36a", "#6d7079",
	"#6e2b2b", "#d04a3a",
]

const DEEP := Color("#0b0a0f")
const BOOT := Color("#15131a")
const CLOAK := Color("#24222c")
const CLOAK_LIGHT := Color("#3a3744")
const HOOD := Color("#4a4654")
const VEIL := Color("#8a8794")
const VEIL_LIGHT := Color("#b9b5c2")
const FACE := Color("#0b0a0f")
const EYE := Color("#d8b36a")
const BELL := Color("#b08a4a")
const BELL_LIGHT := Color("#d8b36a")
const CHAIN := Color("#6d7079")
const BLOOD := Color("#6e2b2b")


func _initialize() -> void:
	var colors := _colors()
	_generate("veedor_idle_01__placeholder.png", {"bob": 0}, colors)
	_generate("veedor_idle_02__placeholder.png", {"bob": 1, "arm": 1}, colors)
	_generate("veedor_run_01__placeholder.png", {"bob": 0, "leg_left": -2, "leg_right": 2, "arm": -1}, colors)
	_generate("veedor_run_02__placeholder.png", {"bob": 1, "leg_left": 0, "leg_right": 0, "arm": 0}, colors)
	_generate("veedor_run_03__placeholder.png", {"bob": 0, "leg_left": 2, "leg_right": -2, "arm": 1}, colors)
	_generate("veedor_run_04__placeholder.png", {"bob": 1, "leg_left": 0, "leg_right": 0, "arm": 0}, colors)
	_generate("veedor_jump__placeholder.png", {"bob": -1, "crouch": -2, "leg_left": -1, "leg_right": 1, "arm": -2}, colors)
	_generate("veedor_fall__placeholder.png", {"bob": 1, "leg_left": 1, "leg_right": -1, "arm": 2, "sway": 2}, colors)
	_generate("veedor_land__placeholder.png", {"bob": 2, "crouch": 3, "arm": 1}, colors)
	_generate("veedor_dodge__placeholder.png", {"bob": 6, "crouch": 8, "sway": 6, "arm": 3}, colors)
	_generate("veedor_block__placeholder.png", {"arm": -4}, colors)
	_generate("veedor_parry__placeholder.png", {"bob": -1, "arm": -6}, colors)
	_generate("veedor_hurt__placeholder.png", {"bob": -1, "sway": -3, "hurt": true, "arm": 3}, colors)
	for stage in range(5):
		_generate("veedor_attack_light_%02d__placeholder.png" % (stage + 1), {"attack": stage, "heavy": false}, colors)
		_generate("veedor_attack_heavy_%02d__placeholder.png" % (stage + 1), {"attack": stage, "heavy": true}, colors)
	_generate("veedor_death_01__placeholder.png", {"dead": 1}, colors)
	_generate("veedor_death_02__placeholder.png", {"dead": 2}, colors)
	_generate("veedor_hero__static.png", {"bob": 0}, colors)
	print("SVG character frames generated.")
	quit(0)


func _colors() -> Array[Color]:
	return SvgArt.palette(PALETTE)


func _generate(filename: String, pose: Dictionary, colors: Array[Color]) -> void:
	var svg := SvgArt.document(32, 56, _veedor(pose))
	SvgArt.rasterize(svg, OUT + filename, colors)


func _veedor(pose: Dictionary) -> String:
	var parts: Array[String] = []
	var bob: int = int(pose.get("bob", 0))
	var crouch: int = int(pose.get("crouch", 0))
	var leg_left: int = int(pose.get("leg_left", 0))
	var leg_right: int = int(pose.get("leg_right", 0))
	var arm: int = int(pose.get("arm", 0))
	var sway: int = int(pose.get("sway", 0))
	var hurt: bool = bool(pose.get("hurt", false))
	var dead: int = int(pose.get("dead", 0))
	var attack: int = int(pose.get("attack", -1))
	var heavy: bool = bool(pose.get("heavy", false))
	var cx := 16
	if attack >= 0:
		var lean: int = [0, 1, 3, 4, 2][attack]
		if heavy:
			lean = [-3, -1, 4, 5, 2][attack]
		cx += lean
		bob = [0, -1, 1, 1, 2][attack]
		sway = [-2, 0, 3, 4, 1][attack]
	var top := 2 + bob
	var hem := 55 - crouch

	if dead > 0:
		return _dead_veedor(dead)

	# Cloak.
	parts.append(SvgArt.path(
		"M %d %d Q %d %d %d %d L %d %d Q %d %d %d %d Z" % [
			cx - 6, top + 17, cx - 12, top + 34, cx - 13 + sway, hem,
			cx + 13 + sway, hem, cx + 12, top + 34, cx + 6, top + 17,
		],
		CLOAK
	))
	parts.append(SvgArt.path(
		"M %d %d Q %d %d %d %d L %d %d Q %d %d %d %d Z" % [
			cx - 6, top + 17, cx - 9, top + 34, cx - 10 + sway, hem - 2,
			cx - 2 + sway, hem - 2, cx - 2, top + 34, cx - 1, top + 18,
		],
		CLOAK_LIGHT
	))

	# Ragged hem.
	for i in range(6):
		var x := cx - 12 + i * 5 + sway
		parts.append(SvgArt.path("M %d %d L %d %d L %d %d Z" % [x, hem, x + 2, hem + 3, x + 4, hem], CLOAK))

	# Legs.
	parts.append(SvgArt.rect(cx - 5 + leg_left, hem - 8, 4, 10, BOOT))
	parts.append(SvgArt.rect(cx + 2 + leg_right, hem - 8, 4, 10, BOOT))
	parts.append(SvgArt.rect(cx - 6 + leg_left, 54, 5, 2, DEEP))
	parts.append(SvgArt.rect(cx + 1 + leg_right, 54, 5, 2, DEEP))

	# Hood and veil.
	parts.append(SvgArt.path(
		"M %d %d Q %d %d %d %d L %d %d Q %d %d %d %d Z" % [
			cx - 5, top + 3, cx, top - 2, cx + 5, top + 3,
			cx + 6, top + 15, cx, top + 19, cx - 6, top + 15,
		],
		HOOD
	))
	parts.append(SvgArt.path(
		"M %d %d Q %d %d %d %d L %d %d Q %d %d %d %d Z" % [
			cx - 3, top + 4, cx, top + 1, cx + 3, top + 4,
			cx + 4, top + 14, cx, top + 17, cx - 4, top + 14,
		],
		VEIL
	))
	parts.append(SvgArt.path("M %d %d Q %d %d %d %d" % [cx - 4, top + 10, cx - 10, top + 18, cx - 7, top + 28], VEIL.darkened(0.2)))
	parts.append(SvgArt.ellipse(cx, top + 10, 3, 4, FACE))
	parts.append(SvgArt.rect(cx - 2, top + 8, 1, 2, EYE))
	parts.append(SvgArt.rect(cx + 1, top + 8, 1, 2, EYE))

	# Bell pauldron.
	parts.append(SvgArt.ellipse(cx - 8, top + 21, 4, 5, BELL))
	parts.append(SvgArt.ellipse(cx - 9, top + 20, 2, 3, BELL_LIGHT))
	parts.append(SvgArt.rect(cx - 9, top + 26, 3, 1, DEEP))

	# Waist bell.
	parts.append(SvgArt.ellipse(cx + 2, top + 33, 3, 4, BELL))
	parts.append(SvgArt.rect(cx + 1, top + 37, 3, 1, DEEP))

	# Chain arm and hand. Attack poses extend the arm along the swing arc.
	var hand := Vector2(cx + 7, top + 24 + arm)
	if attack >= 0:
		var light_arc: Array[Vector2] = [Vector2(2, 9), Vector2(9, 5), Vector2(14, 14), Vector2(15, 22), Vector2(10, 28)]
		var heavy_arc: Array[Vector2] = [Vector2(-2, 5), Vector2(4, 1), Vector2(16, 10), Vector2(18, 24), Vector2(8, 32)]
		var arc: Array[Vector2] = heavy_arc if heavy else light_arc
		hand = arc[attack] + Vector2(cx, top)
	parts.append(SvgArt.line(cx + 4, top + 19, hand.x, hand.y, CHAIN, 2.0))
	parts.append(SvgArt.circle(hand.x, hand.y, 2, HOOD))

	# Swing trail on the active frames (distinct per stage, not a stretched idle).
	if attack == 2 or attack == 3:
		var trail := "M %d %d Q %d %d %d %d" % [
			int(hand.x) - 6, int(hand.y) - 6,
			int(hand.x) + 8, int(hand.y) - 12,
			int(hand.x) + 10, int(hand.y) + 4,
		]
		parts.append(SvgArt.stroke_path(trail, BELL_LIGHT if attack == 2 else EYE, 2.0))

	# Damage accent.
	if hurt:
		parts.append(SvgArt.line(cx + 2, top + 12, cx + 7, top + 18, BLOOD, 1.0))

	return "".join(parts)


func _dead_veedor(stage: int) -> String:
	var parts: Array[String] = []
	if stage == 1:
		parts.append(SvgArt.path("M 6 50 Q 16 38 26 50 L 28 55 L 4 55 Z", CLOAK))
		parts.append(SvgArt.ellipse(14, 43, 5, 5, VEIL))
		parts.append(SvgArt.ellipse(22, 47, 4, 5, BELL))
		parts.append(SvgArt.rect(4, 53, 24, 2, DEEP))
	else:
		parts.append(SvgArt.rect(4, 49, 24, 6, CLOAK))
		parts.append(SvgArt.ellipse(10, 47, 6, 4, VEIL.darkened(0.15)))
		parts.append(SvgArt.ellipse(20, 48, 4, 4, BELL))
		parts.append(SvgArt.rect(2, 53, 28, 2, DEEP))
		parts.append(SvgArt.rect(8, 50, 10, 1, CLOAK_LIGHT))
	return "".join(parts)
