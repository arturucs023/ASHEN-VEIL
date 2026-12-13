extends CanvasLayer

## Modal settings overlay used by the main menu.

@onready var root: Control = $Root
@onready var close_button: Button = $Root/Panel/Margin/VBox/CloseButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 50
	root.visible = false
	close_button.pressed.connect(close)


func open() -> void:
	root.visible = true


func close() -> void:
	root.visible = false
