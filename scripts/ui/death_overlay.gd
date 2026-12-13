extends CanvasLayer

## Death overlay. Visibility is controlled by the level manager.

@onready var root: Control = $Root


func _ready() -> void:
	hide_death()


func show_death() -> void:
	root.visible = true


func hide_death() -> void:
	root.visible = false
