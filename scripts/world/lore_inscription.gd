class_name LoreInscription
extends Interactable

## Readable lore object. Text comes from InscriptionLibrary.

@export var inscription_id: StringName = &"capilla_01"


func _ready() -> void:
	super._ready()
	prompt_text = "E leer inscripción"
	add_to_group("inscription")


func interact(_player: Node) -> void:
	var entry := InscriptionLibrary.get_entry(inscription_id)
	if entry.is_empty():
		return

	var dialogue_ui := get_tree().get_first_node_in_group("dialogue_ui")
	if dialogue_ui != null and dialogue_ui.has_method("start"):
		var lines: Array[String] = []
		for line in entry.get("lines", []) as Array:
			lines.append(str(line))
		dialogue_ui.start(str(entry.get("title", "Inscripción")), lines)

	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		game_state.set_world_flag(StringName("inscription_" + String(inscription_id)), true)
