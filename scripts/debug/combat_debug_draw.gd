extends Node2D

## Debug overlay for the Combat Lab. Draws hurtboxes and active hitboxes.

var enabled: bool = true


func _process(_delta: float) -> void:
	if enabled:
		queue_redraw()


func _draw() -> void:
	if not enabled:
		return

	_draw_group("hurtbox", Color(0.25, 0.65, 1.0, 0.8), false)
	_draw_group("hitbox", Color(1.0, 0.25, 0.25, 0.9), true)


func _draw_group(group: StringName, color: Color, only_active: bool) -> void:
	for node in get_tree().get_nodes_in_group(group):
		if only_active and node is Hitbox and not node.active:
			continue
		if not node is Area2D:
			continue

		var shape_node := node.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if shape_node == null or not shape_node.shape is RectangleShape2D:
			continue

		var rect_size: Vector2 = (shape_node.shape as RectangleShape2D).size
		var center: Vector2 = shape_node.global_position
		draw_rect(Rect2(center - rect_size * 0.5, rect_size), color, false, 1.0)
