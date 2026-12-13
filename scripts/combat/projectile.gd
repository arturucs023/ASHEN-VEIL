class_name Projectile
extends Area2D

## Simple hostile projectile used by ranged enemies and bosses.

@export var speed: float = 180.0
@export var lifetime: float = 3.0

var direction: Vector2 = Vector2.RIGHT
var packet: DamagePacket
var _age: float = 0.0


func _ready() -> void:
	add_to_group("projectile")
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)


func setup(source: Node, travel_direction: Vector2, damage: int, knockback: Vector2, hitstop: int) -> void:
	direction = travel_direction.normalized()
	packet = DamagePacket.new()
	packet.damage = damage
	packet.poise_damage = 4
	packet.stamina_damage = 8.0
	packet.hitstop_frames = hitstop
	packet.knockback = knockback
	packet.source = source


func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	_age += delta
	if _age >= lifetime:
		queue_free()


func _on_area_entered(area: Area2D) -> void:
	if packet == null or not area is Hurtbox:
		return
	if (area as Hurtbox).receive_hit(packet):
		queue_free()


func _on_body_entered(_body: Node2D) -> void:
	queue_free()
