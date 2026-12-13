class_name CombatFeedback
extends RefCounted

## Spawns hit sparks and damage numbers without coupling combat entities to VFX
## scenes.

const HIT_SPARK_SCENE := preload("res://scenes/vfx/hit_spark.tscn")


static func spawn(context: Node, world_position: Vector2, damage: int, color: Color = Color(0.85, 0.75, 0.55, 1.0)) -> void:
	if context == null:
		return
	var parent := context.get_parent()
	if parent == null:
		return

	var spark := HIT_SPARK_SCENE.instantiate() as Node2D
	parent.add_child(spark)
	spark.global_position = world_position
	if spark.has_method("set_color"):
		spark.set_color(color)

	var number := DamageNumber.new()
	number.text = str(damage)
	number.number_color = color
	parent.add_child(number)
	number.global_position = world_position + Vector2(0.0, -18.0)
