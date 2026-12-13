class_name DamageNumber
extends Node2D

## Floating damage text.

var text: String = "0"
var number_color: Color = Color.WHITE


func _ready() -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_color_override("font_color", number_color)
	label.position = Vector2(-6, -10)
	add_child(label)

	var target := position + Vector2(randf_range(-6.0, 6.0), -22.0)
	var tween := create_tween()
	tween.tween_property(self, "position", target, 0.45)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.45)
	await get_tree().create_timer(0.5).timeout
	queue_free()
