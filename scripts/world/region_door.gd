class_name RegionDoor
extends Interactable

## Travel point between regions. The destination region is resolved through
## RegionLibrary and the next region places the player at its entry point.

@export var door_label: String = "Región"
@export var target_region: StringName = &"marchitas"

@onready var sprite: Sprite2D = $Sprite2D
var _pulse_time: float = 0.0


func _ready() -> void:
	super._ready()
	prompt_text = "E viajar a %s" % door_label
	add_to_group("region_door")


func _process(delta: float) -> void:
	_pulse_time += delta
	if sprite != null:
		sprite.modulate = Color(0.9, 0.82, 1.0, 0.82 + sin(_pulse_time * 2.2) * 0.12)


func interact(_player: Node) -> void:
	var game_state := get_node_or_null("/root/GameState")
	if game_state == null:
		return

	game_state.current_region = target_region
	game_state.pending_entry = target_region

	var save_manager := get_node_or_null("/root/SaveManager")
	if save_manager != null:
		save_manager.save_game(1)

	get_tree().change_scene_to_file(RegionLibrary.scene_for(target_region))
