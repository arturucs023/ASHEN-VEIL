class_name WorldPickup
extends Interactable

## Weapon or armor pickup. The item is applied immediately and remembered by
## GameState so it survives room transitions and save/load.

@export var item_id: StringName = &"pickup"
@export var item_name: String = "Objeto"
@export var weapon: WeaponData
@export var armor: ArmorData
@export var material_data: MaterialData
@export var consumable: ConsumableData

const TEX_WEAPON := preload("res://assets/art/environment/pickup_weapon__placeholder.png")
const TEX_ARMOR := preload("res://assets/art/environment/pickup_armor__placeholder.png")

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	super._ready()
	prompt_text = "E recoger %s" % item_name
	add_to_group("pickup")
	if armor != null:
		sprite.texture = TEX_ARMOR
	elif weapon != null:
		sprite.texture = TEX_WEAPON
	elif material_data != null and material_data.icon != null:
		sprite.texture = material_data.icon
	elif consumable != null and consumable.icon != null:
		sprite.texture = consumable.icon


func interact(player: Node) -> void:
	if player != null:
		if weapon != null and player.has_method("equip_weapon"):
			player.equip_weapon(weapon)
		if armor != null and player.has_method("equip_armor"):
			player.equip_armor(armor)

	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		game_state.acquire_item(item_id)
		if weapon != null:
			game_state.set_equipped_weapon(weapon.id)
		if armor != null:
			game_state.set_equipped_armor(armor.id)
		if material_data != null or consumable != null:
			game_state.add_item(item_id, 1)

	GameServices.play_sfx(self, &"pickup")
	queue_free()
