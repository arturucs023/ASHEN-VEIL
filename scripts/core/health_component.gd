class_name HealthComponent
extends Node

## Reusable health container for the player, enemies and training dummies.

signal damaged(amount: int, remaining: int)
signal healed(amount: int, remaining: int)
signal died

@export var max_health: int = 100

var current_health: int


func _ready() -> void:
	current_health = max_health


func apply_damage(amount: int) -> int:
	if amount <= 0 or current_health <= 0:
		return 0

	var applied := mini(amount, current_health)
	current_health -= applied
	damaged.emit(applied, current_health)

	if current_health <= 0:
		died.emit()

	return applied


func heal(amount: int) -> int:
	if amount <= 0:
		return 0

	var missing := max_health - current_health
	var applied := mini(amount, missing)
	current_health += applied
	if applied > 0:
		healed.emit(applied, current_health)
	return applied


func is_dead() -> bool:
	return current_health <= 0


func configure(new_max_health: int, refill: bool = true) -> void:
	max_health = new_max_health
	if refill:
		current_health = max_health
	else:
		current_health = mini(current_health, max_health)


func reset() -> void:
	current_health = max_health
