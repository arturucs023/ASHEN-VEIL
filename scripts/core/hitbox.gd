class_name Hitbox
extends Area2D

## Active hit volume. It only damages each Hurtbox once per activation.

signal hit_landed(hurtbox: Hurtbox, packet: DamagePacket)

var active: bool = false
var packet: DamagePacket

var _already_hit: Array[Hurtbox] = []


func _ready() -> void:
	add_to_group("hitbox")
	monitoring = false


func _physics_process(_delta: float) -> void:
	if not active or packet == null:
		return

	for area in get_overlapping_areas():
		if area is Hurtbox:
			var hurtbox := area as Hurtbox
			if _already_hit.has(hurtbox):
				continue
			if hurtbox.receive_hit(packet):
				_already_hit.append(hurtbox)
				hit_landed.emit(hurtbox, packet)


func activate(new_packet: DamagePacket) -> void:
	packet = new_packet
	_already_hit.clear()
	active = true
	monitoring = true
	set_physics_process(true)


func deactivate() -> void:
	active = false
	monitoring = false
	packet = null
