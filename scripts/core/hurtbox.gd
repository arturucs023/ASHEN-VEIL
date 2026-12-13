class_name Hurtbox
extends Area2D

## Receives hits and forwards them to the owning entity (or a HealthComponent).

@export var health: HealthComponent
@export var entity_path: NodePath

var entity: Node


func _ready() -> void:
	add_to_group("hurtbox")
	entity = get_node_or_null(entity_path) if not entity_path.is_empty() else owner
	if entity == null:
		entity = owner


func receive_hit(packet: DamagePacket) -> bool:
	if packet == null:
		return false

	if entity != null and entity.has_method("receive_hit"):
		return bool(entity.receive_hit(packet))

	if health != null:
		health.apply_damage(packet.damage)
		return true

	return false
