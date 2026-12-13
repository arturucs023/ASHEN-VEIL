class_name CharacterStats
extends Resource

## Six-attribute RPG progression. Derived values are intentionally centralized
## here so the player, UI and save system agree on the same formulas.

@export var level: int = 1
@export var vitality: int = 10
@export var endurance: int = 10
@export var strength: int = 10
@export var dexterity: int = 10
@export var faith: int = 10
@export var arcane: int = 10


func max_health() -> int:
	return 80 + vitality * 6


func max_stamina() -> float:
	return 70.0 + endurance * 3.0


func max_equip_load() -> float:
	return 20.0 + endurance * 1.5


func weapon_attack_bonus(weapon: WeaponData) -> int:
	if weapon == null:
		return 0
	var raw := (
		strength * weapon.strength_scale
		+ dexterity * weapon.dexterity_scale
		+ faith * weapon.faith_scale
		+ arcane * weapon.arcane_scale
	)
	return int(floor(raw * 0.5))


func level_cost() -> int:
	return 60 + level * 35 + int(pow(float(level), 1.5) * 3.0)


func attribute_value(attribute: StringName) -> int:
	match attribute:
		&"vitality":
			return vitality
		&"endurance":
			return endurance
		&"strength":
			return strength
		&"dexterity":
			return dexterity
		&"faith":
			return faith
		&"arcane":
			return arcane
	return 0


func increase_attribute(attribute: StringName) -> bool:
	match attribute:
		&"vitality":
			vitality += 1
		&"endurance":
			endurance += 1
		&"strength":
			strength += 1
		&"dexterity":
			dexterity += 1
		&"faith":
			faith += 1
		&"arcane":
			arcane += 1
		_:
			return false
	level += 1
	return true


func to_dict() -> Dictionary:
	return {
		"level": level,
		"vitality": vitality,
		"endurance": endurance,
		"strength": strength,
		"dexterity": dexterity,
		"faith": faith,
		"arcane": arcane,
	}


func from_dict(data: Dictionary) -> void:
	level = int(data.get("level", 1))
	vitality = int(data.get("vitality", 10))
	endurance = int(data.get("endurance", 10))
	strength = int(data.get("strength", 10))
	dexterity = int(data.get("dexterity", 10))
	faith = int(data.get("faith", 10))
	arcane = int(data.get("arcane", 10))
