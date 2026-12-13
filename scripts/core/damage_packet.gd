class_name DamagePacket
extends RefCounted

## Immutable-ish payload passed from a Hitbox to a Hurtbox.

var damage: int = 0
var poise_damage: int = 0
var stamina_damage: float = 0.0
var hitstop_frames: int = 0
var knockback: Vector2 = Vector2.ZERO
var source: Node = null
var attack_id: StringName = &""
var tags: Array[StringName] = []


func duplicate_packet() -> DamagePacket:
	var copy := DamagePacket.new()
	copy.damage = damage
	copy.poise_damage = poise_damage
	copy.stamina_damage = stamina_damage
	copy.hitstop_frames = hitstop_frames
	copy.knockback = knockback
	copy.source = source
	copy.attack_id = attack_id
	copy.tags = tags.duplicate()
	return copy
