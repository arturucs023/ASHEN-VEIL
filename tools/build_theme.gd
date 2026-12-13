extends SceneTree

## Generates the shared dark-fantasy UI theme. Run with:
##   godot --headless --path . --script res://tools/build_theme.gd

const OUTPUT := "res://assets/ui/ashen_theme.tres"


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute("res://assets/ui")

	var theme := Theme.new()
	theme.default_font_size = 12

	theme.set_stylebox("panel", "Panel", _style(Color("#141216"), Color("#4a4238")))
	theme.set_stylebox("panel", "PopupPanel", _style(Color("#141216"), Color("#4a4238")))

	theme.set_stylebox("normal", "Button", _style(Color("#1b181c"), Color("#5a5146")))
	theme.set_stylebox("hover", "Button", _style(Color("#262126"), Color("#b08a4a")))
	theme.set_stylebox("pressed", "Button", _style(Color("#0f0d10"), Color("#d8b36a")))
	theme.set_stylebox("disabled", "Button", _style(Color("#141215"), Color("#35302c")))
	theme.set_stylebox("focus", "Button", _style(Color(0, 0, 0, 0), Color("#d8b36a")))

	theme.set_color("font_color", "Button", Color("#d8cfc0"))
	theme.set_color("font_hover_color", "Button", Color("#f1d27a"))
	theme.set_color("font_pressed_color", "Button", Color("#f7e8a8"))
	theme.set_color("font_disabled_color", "Button", Color("#5a554e"))
	theme.set_font_size("font_size", "Button", 12)

	theme.set_color("font_color", "Label", Color("#d8cfc0"))
	theme.set_color("font_color", "CheckButton", Color("#d8cfc0"))
	theme.set_color("font_color", "CheckBox", Color("#d8cfc0"))
	theme.set_color("font_color", "HSlider", Color("#d8cfc0"))

	theme.set_stylebox("slider", "HSlider", _style(Color("#0f0d10"), Color("#4a4238"), 2))
	theme.set_stylebox("grabber_area", "HSlider", _style(Color("#8a6a32"), Color("#b08a4a"), 0))
	theme.set_stylebox("grabber_area_highlight", "HSlider", _style(Color("#b08a4a"), Color("#d8b36a"), 0))

	theme.set_stylebox("panel", "ProgressBar", _style(Color("#0f0d10"), Color("#4a4238")))
	theme.set_color("font_color", "ProgressBar", Color("#d8cfc0"))

	var error := ResourceSaver.save(theme, OUTPUT)
	if error != OK:
		printerr("No se pudo guardar el tema: %d" % error)
		quit(1)
		return
	print("Theme generated: ", OUTPUT)
	quit(0)


func _style(background: Color, border: Color, border_width: int = 1) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(0)
	style.content_margin_left = 5
	style.content_margin_right = 5
	style.content_margin_top = 3
	style.content_margin_bottom = 3
	return style
