class_name NPC
extends Interactable

## Simple dialogue NPC. Lines are intentionally data-driven and fragmentary.

@export var npc_id: StringName = &"npc"
@export var npc_name: String = "NPC"
@export var lines: Array[String] = []
@export var repeat_lines: Array[String] = []
@export var sprite_tint: Color = Color.WHITE

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	super._ready()
	prompt_text = "E hablar con %s" % npc_name
	add_to_group("npc")
	sprite.modulate = sprite_tint


func interact(_player: Node) -> void:
	var dialogue_ui := get_tree().get_first_node_in_group("dialogue_ui")
	if dialogue_ui == null:
		return

	var game_state := get_node_or_null("/root/GameState")
	var entry := NPCLibrary.talk(npc_id, game_state)
	if not entry.is_empty():
		var typed_lines: Array[String] = []
		for line in entry.get("lines", []) as Array:
			typed_lines.append(str(line))
		if dialogue_ui.has_method("start"):
			dialogue_ui.start(str(entry.get("speaker", npc_name)), typed_lines)
		return

	var talked_before := false
	if game_state != null:
		talked_before = game_state.get_npc_state(npc_id) == &"talked"
		game_state.set_npc_state(npc_id, &"talked")

	var active_lines := repeat_lines if talked_before and not repeat_lines.is_empty() else lines
	if dialogue_ui.has_method("start"):
		dialogue_ui.start(npc_name, active_lines)
