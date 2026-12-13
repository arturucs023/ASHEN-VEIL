extends Node

## Persistence service. Registered as an autoload named "SaveManager".
## Saves are versioned, checksummed and written atomically with a backup.

const SLOT_FORMAT := "slot_%02d.json"
const SAVE_VERSION := 1

var save_dir: String = "user://saves"
var game_state: Node
var last_loaded_player: Dictionary = {}
var last_error: String = ""


func _ready() -> void:
	game_state = get_node_or_null("/root/GameState")
	DirAccess.make_dir_recursive_absolute(save_dir)


func save_game(slot: int = 1) -> bool:
	if game_state == null:
		last_error = "GameState no disponible."
		return false

	var payload := {
		"save_version": SAVE_VERSION,
		"saved_at": Time.get_datetime_string_from_system(),
		"game": game_state.to_dict(),
		"player": _player_snapshot(),
	}
	var text := SaveCodec.encode(payload)
	var path := slot_path(slot)
	var temp_path := path + ".tmp"

	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		last_error = "No se pudo escribir el guardado temporal."
		return false
	file.store_string(text)
	file.close()

	var dir := DirAccess.open(ProjectSettings.globalize_path(save_dir))
	if dir == null:
		last_error = "No se pudo abrir el directorio de guardados."
		return false

	var file_name := SLOT_FORMAT % slot
	if FileAccess.file_exists(path):
		var old_file := FileAccess.open(path, FileAccess.READ)
		if old_file != null:
			var backup := FileAccess.open(path + ".bak", FileAccess.WRITE)
			if backup != null:
				backup.store_buffer(old_file.get_buffer(old_file.get_length()))
				backup.close()
			old_file.close()
		dir.remove(file_name)

	if dir.rename(file_name + ".tmp", file_name) != OK:
		last_error = "No se pudo confirmar el guardado."
		return false

	last_error = ""
	return true


func load_game(slot: int = 1) -> bool:
	if game_state == null:
		game_state = get_node_or_null("/root/GameState")
	if game_state == null:
		last_error = "GameState no disponible."
		return false

	var result := _read_slot(slot_path(slot))
	if not bool(result.get("ok", false)):
		var backup_path := slot_path(slot) + ".bak"
		if FileAccess.file_exists(backup_path):
			result = _read_slot(backup_path)

	if not bool(result.get("ok", false)):
		last_error = str(result.get("error", "Guardado no válido."))
		return false

	var data := result.get("data", {}) as Dictionary
	var game_data := data.get("game", {}) as Dictionary
	game_state.from_dict(game_data)
	last_loaded_player = data.get("player", {}) as Dictionary
	last_error = ""
	return true


func has_save(slot: int = 1) -> bool:
	return FileAccess.file_exists(slot_path(slot))


func delete_save(slot: int = 1) -> void:
	var path := slot_path(slot)
	for candidate in [path, path + ".bak", path + ".tmp"]:
		if FileAccess.file_exists(candidate):
			DirAccess.remove_absolute(candidate)
	last_loaded_player.clear()


func slot_path(slot: int) -> String:
	return save_dir.path_join(SLOT_FORMAT % slot)


func _read_slot(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"ok": false, "error": "No existe el guardado."}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"ok": false, "error": "No se pudo leer el guardado."}
	var text := file.get_as_text()
	file.close()
	return SaveCodec.decode(text)


func _player_snapshot() -> Dictionary:
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return {}
	return {
		"position": [player.global_position.x, player.global_position.y],
	}
