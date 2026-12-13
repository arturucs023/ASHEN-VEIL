class_name Interactable
extends Area2D

## Base class for world objects the player can interact with.

@export var prompt_text: String = "E interactuar"


func _ready() -> void:
	add_to_group("interactable")
	collision_layer = 128
	monitoring = false
	monitorable = true


func interact(_player: Node) -> void:
	pass
