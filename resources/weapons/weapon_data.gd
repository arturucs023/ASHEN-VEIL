class_name WeaponData
extends Resource

@export var id: StringName = &"weapon"
@export var display_name: String = "Arma"
@export_multiline var description: String = ""
@export var light_attack: AttackData
@export var heavy_attack: AttackData
@export var damage_bonus: int = 0
