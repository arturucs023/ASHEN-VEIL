extends Control

## Main menu for the vertical slice and future builds.

@onready var continue_button: Button = $Center/VBox/ContinueButton
@onready var new_game_button: Button = $Center/VBox/NewGameButton
@onready var quit_button: Button = $Center/VBox/QuitButton


func _ready() -> void:
	var save_manager := get_node_or_null("/root/SaveManager")
	continue_button.disabled = save_manager == null or not save_manager.has_save(1)
	continue_button.pressed.connect(_on_continue_pressed)
	new_game_button.pressed.connect(_on_new_game_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	continue_button.grab_focus()


func _on_continue_pressed() -> void:
	var save_manager := get_node_or_null("/root/SaveManager")
	if save_manager != null and save_manager.load_game(1):
		get_tree().change_scene_to_file("res://scenes/world/level_01.tscn")


func _on_new_game_pressed() -> void:
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		game_state.reset_new_game()
	var save_manager := get_node_or_null("/root/SaveManager")
	if save_manager != null:
		save_manager.delete_save(1)
	get_tree().change_scene_to_file("res://scenes/world/level_01.tscn")


func _on_quit_pressed() -> void:
	get_tree().quit()
