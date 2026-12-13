extends Node2D

## Pivot and reference hitbox for the Animation Lab.


func _draw() -> void:
	draw_line(Vector2(-12, 0), Vector2(12, 0), Color(0.2, 1.0, 0.4, 1.0), 1.0)
	draw_line(Vector2(0, -12), Vector2(0, 12), Color(0.2, 1.0, 0.4, 1.0), 1.0)
	draw_rect(Rect2(Vector2(22, -22), Vector2(30, 22)), Color(1.0, 0.25, 0.25, 0.85), false, 1.0)
