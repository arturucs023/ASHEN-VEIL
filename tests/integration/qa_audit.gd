extends SceneTree

## Project-wide audit:
## - Every scene, resource and script loads.
## - Every region map assembles and reports its build time.
## - Placeholder inventory is reported.

var _failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var files := _collect_files("res://", [".tscn", ".tres", ".gd", ".png", ".wav"])
	var placeholders := 0
	for path in files:
		if path.contains("__placeholder"):
			placeholders += 1
		var resource: Resource = load(path)
		if resource == null:
			_fail("No se pudo cargar: %s" % path)

	for region_id in RegionLibrary.all_ids():
		var started := Time.get_ticks_usec()
		var rows := LevelMap.build(region_id)
		var elapsed_ms := (Time.get_ticks_usec() - started) / 1000.0
		print("  MAP  %-18s %6.2f ms  %d filas" % [region_id, elapsed_ms, rows.size()])
		if rows.size() != LevelMap.MAP_HEIGHT:
			_fail("Mapa incompleto en %s" % region_id)

	var level_scene := load("res://scenes/world/level_01.tscn") as PackedScene
	if level_scene != null:
		var level_started := Time.get_ticks_usec()
		var level := level_scene.instantiate()
		root.add_child(level)
		await process_frame
		var level_ms := (Time.get_ticks_usec() - level_started) / 1000.0
		print("  LEVEL marchitas      %6.2f ms  (instancia + 1 frame)" % level_ms)
		level.queue_free()
		await process_frame
	else:
		_fail("No se pudo cargar level_01.tscn para el benchmark.")

	print("")
	print("Recursos cargados: %d" % files.size())
	print("Placeholders registrados en el árbol: %d" % placeholders)
	if _failures.is_empty():
		print("QA audit: PASS")
		quit(0)
	else:
		for failure in _failures:
			printerr("  FAIL  " + failure)
		print("QA audit: %d fallos" % _failures.size())
		quit(1)


func _collect_files(root: String, extensions: Array) -> Array[String]:
	var result: Array[String] = []
	_walk(root, extensions, result)
	return result


func _walk(path: String, extensions: Array, result: Array[String]) -> void:
	var dir := DirAccess.open(path)
	if dir == null:
		return
	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		if entry.begins_with("."):
			entry = dir.get_next()
			continue
		var full := path.path_join(entry)
		if dir.current_is_dir():
			if entry != ".godot" and entry != ".git":
				_walk(full, extensions, result)
		else:
			for extension in extensions:
				if entry.ends_with(extension):
					result.append(full)
					break
		entry = dir.get_next()
	dir.list_dir_end()


func _fail(message: String) -> void:
	_failures.append(message)
