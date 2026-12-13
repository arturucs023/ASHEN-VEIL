extends SceneTree

## Phase 0 test harness.
## Discovers every test_* method in tests/unit/*.gd and runs it.
## Run with:
##   godot --headless --path . --script res://tests/test_runner.gd

const TEST_DIR := "res://tests/unit"


func _initialize() -> void:
	var total := 0
	var failed := 0
	var details: Array[String] = []
	var dir := DirAccess.open(TEST_DIR)

	if dir == null:
		printerr("No se pudo abrir el directorio de tests: %s" % TEST_DIR)
		quit(1)
		return

	for file in dir.get_files():
		if not file.ends_with(".gd"):
			continue

		var script := load(TEST_DIR.path_join(file)) as Script
		if script == null or not script.can_instantiate():
			failed += 1
			details.append("%s -> no se pudo cargar el script" % file)
			continue

		var suite: TestCase = script.new()
		if suite == null:
			failed += 1
			details.append("%s -> no se pudo instanciar la suite" % file)
			continue

		for method in suite.get_method_list():
			var method_name: String = method["name"]
			if not method_name.begins_with("test_"):
				continue

			total += 1
			suite.failures.clear()
			suite.call(method_name)

			if suite.failures.is_empty():
				print("  PASS  %s::%s" % [file, method_name])
			else:
				failed += 1
				for failure in suite.failures:
					details.append("%s::%s -> %s" % [file, method_name, failure])

	print("")
	print("Tests ejecutados: %d | Fallidos: %d" % [total, failed])

	for detail in details:
		printerr("  FAIL  " + detail)

	quit(1 if failed > 0 else 0)
