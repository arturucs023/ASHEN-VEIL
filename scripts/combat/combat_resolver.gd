class_name CombatResolver
extends RefCounted

## Pure combat math helpers. Keep this independent from scenes and animation
## so it can be unit-tested in headless mode.


static func build_packet(attack: AttackData, source: Node, facing: int) -> DamagePacket:
	var packet := DamagePacket.new()
	packet.damage = attack.damage
	packet.poise_damage = attack.poise_damage
	packet.stamina_damage = attack.stamina_cost * 0.5
	packet.hitstop_frames = attack.hitstop_frames
	packet.knockback = Vector2(attack.knockback.x * signf(facing), attack.knockback.y)
	packet.source = source
	packet.attack_id = attack.id
	packet.tags = attack.tags.duplicate()
	return packet


static func blocked_damage(incoming: int, stamina_after_block: float) -> int:
	# A block absorbs most damage but not all of it. Guard breaks deal full damage.
	if stamina_after_block <= 0.0:
		return incoming
	return maxi(1, int(round(incoming * 0.2)))


static func parry_window_is_active(elapsed: float, window_start: float, window_end: float) -> bool:
	return elapsed >= window_start and elapsed <= window_end
