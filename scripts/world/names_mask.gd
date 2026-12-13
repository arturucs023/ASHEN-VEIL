class_name NamesMask
extends Interactable

## The player's dropped Nombres. Interacting with it recovers the lost currency.


func _ready() -> void:
	super._ready()
	prompt_text = "E recuperar tus Nombres"
	add_to_group("names_mask")


func interact(_player: Node) -> void:
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		game_state.recover_lost_names()
	queue_free()
