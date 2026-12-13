class_name StatBar
extends Control

## Pixel-aligned rectangular bar. Drawn manually to avoid smooth theme
## gradients and keep every edge on the pixel grid.

@export var fill_color: Color = Color("#8a2b2b")
@export var background_color: Color = Color("#1a1518")
@export var border_color: Color = Color("#d8cfc0")

var value: float = 100.0
var max_value: float = 100.0


func set_values(new_value: float, new_max: float) -> void:
	value = new_value
	max_value = maxf(new_max, 1.0)
	queue_redraw()


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	draw_rect(rect, border_color, false, 1.0)
	draw_rect(Rect2(rect.position + Vector2.ONE, rect.size - Vector2(2, 2)), background_color)

	var ratio := clampf(value / max_value, 0.0, 1.0)
	var inner := Rect2(rect.position + Vector2(2, 2), rect.size - Vector2(4, 4))
	if ratio > 0.0:
		draw_rect(Rect2(inner.position, Vector2(floorf(inner.size.x * ratio), inner.size.y)), fill_color)
