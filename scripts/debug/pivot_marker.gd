extends Node2D

## Pivot, alignment and hitbox/hurtbox guide for the Animation Lab.
## The guide rects are configured per character by animation_lab.gd and the
## hitbox highlight follows the clip's `hitbox_on` / `hitbox_off` events.

var hitbox_rect: Rect2 = Rect2(Vector2(22, -22), Vector2(30, 22))
var hurtbox_rect: Rect2 = Rect2(Vector2(-8, -40), Vector2(16, 40))
var hitbox_active: bool = false


func configure(new_hitbox: Rect2, new_hurtbox: Rect2) -> void:
	hitbox_rect = new_hitbox
	hurtbox_rect = new_hurtbox
	hitbox_active = false
	queue_redraw()


func set_hitbox_active(value: bool) -> void:
	if hitbox_active == value:
		return
	hitbox_active = value
	queue_redraw()


func _draw() -> void:
	# Pivot cross (feet origin used by every rig).
	draw_line(Vector2(-14, 0), Vector2(14, 0), Color(0.2, 1.0, 0.4, 1.0), 1.0)
	draw_line(Vector2(0, -14), Vector2(0, 14), Color(0.2, 1.0, 0.4, 1.0), 1.0)
	draw_circle(Vector2.ZERO, 2.0, Color(0.2, 1.0, 0.4, 1.0))

	# Alignment guides: baseline and character centre line.
	draw_line(Vector2(-40, 0), Vector2(40, 0), Color(0.35, 0.65, 1.0, 0.45), 1.0)
	draw_line(Vector2(0, -56), Vector2(0, 20), Color(0.35, 0.65, 1.0, 0.30), 1.0)

	# Hurtbox (blue) and hitbox (red, bright when active).
	draw_rect(hurtbox_rect, Color(0.3, 0.6, 1.0, 0.9), false, 1.0)
	var hitbox_color := Color(1.0, 0.25, 0.25, 0.95) if hitbox_active else Color(1.0, 0.25, 0.25, 0.35)
	draw_rect(hitbox_rect, hitbox_color, false, 1.0 if hitbox_active else 1.0)
	if hitbox_active:
		draw_rect(hitbox_rect, Color(1.0, 0.25, 0.25, 0.12))
