extends Control

## Main menu for the vertical slice and future builds.

@onready var continue_button: Button = $Center/VBox/ContinueButton
@onready var new_game_button: Button = $Center/VBox/NewGameButton
@onready var options_button: Button = $Center/VBox/OptionsButton
@onready var quit_button: Button = $Center/VBox/QuitButton
@onready var settings_overlay: CanvasLayer = $SettingsOverlay
@onready var title: Label = $Title
@onready var icon: TextureRect = $BellIcon


func _ready() -> void:
	var save_manager := get_node_or_null("/root/SaveManager")
	continue_button.disabled = save_manager == null or not save_manager.has_save(1)
	continue_button.pressed.connect(_on_continue_pressed)
	new_game_button.pressed.connect(_on_new_game_pressed)
	options_button.pressed.connect(_on_options_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	continue_button.grab_focus()
	_start_pulse()
	GameServices.play_menu_music(self)


func _start_pulse() -> void:
	var tween := create_tween().set_loops()
	tween.tween_property(title, "modulate:a", 0.62, 2.6).set_trans(Tween.TRANS_SINE)
	tween.parallel().tween_property(icon, "modulate:a", 0.65, 2.6)
	tween.tween_property(title, "modulate:a", 1.0, 2.6).set_trans(Tween.TRANS_SINE)
	tween.parallel().tween_property(icon, "modulate:a", 1.0, 2.6)


func _on_continue_pressed() -> void:
	var save_manager := get_node_or_null("/root/SaveManager")
	if save_manager != null and save_manager.load_game(1):
		var game_state := get_node_or_null("/root/GameState")
		var region_id: StringName = game_state.current_region if game_state != null else RegionLibrary.DEFAULT_REGION
		get_tree().change_scene_to_file(RegionLibrary.scene_for(region_id))


func _on_new_game_pressed() -> void:
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		game_state.reset_new_game()
	var save_manager := get_node_or_null("/root/SaveManager")
	if save_manager != null:
		save_manager.delete_save(1)
	get_tree().change_scene_to_file(RegionLibrary.scene_for(RegionLibrary.DEFAULT_REGION))


func _on_quit_pressed() -> void:
	get_tree().quit()


func _on_options_pressed() -> void:
	if settings_overlay != null and settings_overlay.has_method("open"):
		settings_overlay.open()
