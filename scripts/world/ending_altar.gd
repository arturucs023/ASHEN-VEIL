class_name EndingAltar
extends Interactable

## Final choice object. It appears after the last boss is defeated.


func _ready() -> void:
	super._ready()
	prompt_text = "E contemplar la Campana Hueca"
	add_to_group("ending_altar")


func interact(_player: Node) -> void:
	var ending_ui := get_tree().get_first_node_in_group("ending_ui")
	if ending_ui != null and ending_ui.has_method("open"):
		ending_ui.open()
