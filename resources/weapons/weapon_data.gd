class_name WeaponData
extends Resource

@export var id: StringName = &"weapon"
@export var display_name: String = "Arma"
@export_multiline var description: String = ""
@export var light_attack: AttackData
@export var heavy_attack: AttackData
@export var damage_bonus: int = 0
@export_group("Scaling")
@export var strength_scale: float = 0.6
@export var dexterity_scale: float = 0.4
@export var faith_scale: float = 0.0
@export var arcane_scale: float = 0.0
@export_group("Equipment")
@export var weight: float = 4.0
