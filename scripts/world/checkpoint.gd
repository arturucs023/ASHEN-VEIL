class_name Checkpoint
extends Interactable

## Campana de Descanso: heals, sets respawn, resets enemies and saves.

signal rested

@export var checkpoint_id: StringName = &"capilla"
@export var room_id: StringName = &"umbral"


func _ready() -> void:
	super._ready()
	prompt_text = "E descansar en la Campana"
	add_to_group("checkpoint")


func interact(player: Node) -> void:
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		game_state.set_checkpoint(checkpoint_id, global_position, room_id)

	if player != null and player.has_method("heal_full"):
		player.heal_full()

	get_tree().call_group("enemy", "reset")

	var save_manager := get_node_or_null("/root/SaveManager")
	if save_manager != null:
		save_manager.save_game(1)

	GameServices.play_sfx(self, &"checkpoint")
	rested.emit()
