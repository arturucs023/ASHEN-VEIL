extends Node2D

## Short-lived pixel spark burst on hits.

@onready var particles: CPUParticles2D = $CPUParticles2D


func _ready() -> void:
	particles.emitting = true
	await get_tree().create_timer(0.6).timeout
	queue_free()


func set_color(color: Color) -> void:
	particles.color = color
