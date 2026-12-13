class_name ItemLibrary
extends RefCounted

## Central registry for item ids used by UI, pickups and equipment.

const WEAPONS := {
	&"sword_broken_voice": preload("res://resources/weapons/weapon_broken_voice.tres"),
	&"badajo": preload("res://resources/weapons/weapon_badajo.tres"),
}

const ARMORS := {
	&"mantle_veedor": preload("res://resources/items/armor_mantle_veedor.tres"),
	&"ashen_mantle": preload("res://resources/items/armor_ashen_mantle.tres"),
}

const CONSUMABLES := {
	&"name_wax": preload("res://resources/items/consumable_name_wax.tres"),
}

const MATERIALS := {
	&"name_shard": preload("res://resources/items/material_name_shard.tres"),
}


static func weapon(item_id: StringName) -> WeaponData:
	return WEAPONS.get(item_id) as WeaponData


static func armor(item_id: StringName) -> ArmorData:
	return ARMORS.get(item_id) as ArmorData


static func consumable(item_id: StringName) -> ConsumableData:
	return CONSUMABLES.get(item_id) as ConsumableData


static func material(item_id: StringName) -> MaterialData:
	return MATERIALS.get(item_id) as MaterialData


static func display_name(item_id: StringName) -> String:
	var weapon_data := weapon(item_id)
	if weapon_data != null:
		return weapon_data.display_name
	var armor_data := armor(item_id)
	if armor_data != null:
		return armor_data.display_name
	var consumable_data := consumable(item_id)
	if consumable_data != null:
		return consumable_data.display_name
	var material_data := material(item_id)
	if material_data != null:
		return material_data.display_name
	return String(item_id)


static func icon(item_id: StringName) -> Texture2D:
	var consumable_data := consumable(item_id)
	if consumable_data != null:
		return consumable_data.icon
	var material_data := material(item_id)
	if material_data != null:
		return material_data.icon
	return null
