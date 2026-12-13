class_name ShortcutGate
extends Interactable

## One-way shortcut gate. The interactable volume is above the barrier, so it
## can only be opened from the far side of the loop.

@export var shortcut_id: StringName = &"shortcut"

@onready var barrier: StaticBody2D = $Barrier
@onready var gate_sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	super._ready()
	prompt_text = "E abrir el atajo"
	add_to_group("shortcut_gate")
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null and game_state.is_shortcut_open(shortcut_id):
		_open(false)


func interact(_player: Node) -> void:
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		game_state.open_shortcut(shortcut_id)
	_open(true)


func _open(with_feedback: bool) -> void:
	if with_feedback:
		GameServices.play_sfx(self, &"gate")
	barrier.collision_layer = 0
	barrier.visible = false
	gate_sprite.visible = false
	monitorable = false
