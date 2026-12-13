extends TestCase

## Verifies the Phase 0 bootstrap contract: pixel-art display settings,
## fixed physics tick, input map, main scene and project structure.

const CORE_ACTIONS: Array[String] = [
	"move_left",
	"move_right",
	"move_up",
	"move_down",
	"jump",
	"dodge",
	"light_attack",
	"heavy_attack",
	"block",
	"parry",
	"interact",
	"use_item",
	"pause",
	"inventory",
	"map",
]


func test_internal_resolution_is_640x360() -> void:
	assert_eq(ProjectSettings.get_setting("display/window/size/viewport_width"), 640, "Ancho interno:")
	assert_eq(ProjectSettings.get_setting("display/window/size/viewport_height"), 360, "Alto interno:")


func test_integer_scaling_and_keep_aspect() -> void:
	assert_eq(ProjectSettings.get_setting("display/window/stretch/scale_mode"), "integer", "Modo de escala:")
	assert_eq(ProjectSettings.get_setting("display/window/stretch/aspect"), "keep", "Aspecto:")
	assert_eq(ProjectSettings.get_setting("display/window/stretch/mode"), "canvas_items", "Modo de stretch:")


func test_nearest_filter_and_pixel_snap() -> void:
	assert_eq(ProjectSettings.get_setting("rendering/textures/canvas_textures/default_texture_filter"), 0, "Filtro de textura:")
	assert_true(ProjectSettings.get_setting("rendering/2d/snap/snap_2d_transforms_to_pixel"), "Snap de transforms:")
	assert_true(ProjectSettings.get_setting("rendering/2d/snap/snap_2d_vertices_to_pixel"), "Snap de vértices:")


func test_physics_tick_is_60_hz() -> void:
	assert_eq(ProjectSettings.get_setting("physics/common/physics_ticks_per_second"), 60, "Tick de física:")


func test_main_scene_is_configured_and_loads() -> void:
	var main_scene: String = ProjectSettings.get_setting("application/run/main_scene")
	assert_true(main_scene != "", "No hay escena principal configurada.")
	assert_true(ResourceLoader.exists(main_scene), "La escena principal no existe: %s" % main_scene)

	var packed := load(main_scene) as PackedScene
	assert_not_null(packed, "No se pudo cargar la escena principal.")
	if packed == null:
		return

	var instance := packed.instantiate()
	assert_not_null(instance, "No se pudo instanciar la escena principal.")
	if instance != null:
		instance.free()


func test_core_input_actions_exist() -> void:
	for action in CORE_ACTIONS:
		assert_true(InputMap.has_action(action), "Falta la acción de input: %s" % action)


func test_core_actions_have_keyboard_and_xbox_bindings() -> void:
	for action in CORE_ACTIONS:
		if not InputMap.has_action(action):
			continue

		var has_keyboard := false
		var has_joypad := false

		for event in InputMap.action_get_events(action):
			if event is InputEventKey or event is InputEventMouseButton:
				has_keyboard = true
			elif event is InputEventJoypadButton or event is InputEventJoypadMotion:
				has_joypad = true

		assert_true(has_keyboard, "La acción %s no tiene binding de teclado/ratón." % action)
		assert_true(has_joypad, "La acción %s no tiene binding de mando Xbox." % action)


func test_required_directories_exist() -> void:
	var required: Array[String] = [
		"res://assets/art",
		"res://assets/audio",
		"res://docs",
		"res://resources",
		"res://scenes",
		"res://scripts",
		"res://tests",
		"res://tools",
	]

	for path in required:
		assert_true(DirAccess.dir_exists_absolute(path), "Falta el directorio: %s" % path)
