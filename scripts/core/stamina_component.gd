class_name StaminaComponent
extends Node

## Stamina pool with delayed regeneration. Used by the player and, later,
## by enemies that rely on stamina-gated attacks.

signal changed(current: float, maximum: float)
signal depleted
signal restored

@export var max_stamina: float = 100.0
@export var regen_per_second: float = 28.0
@export var regen_delay: float = 0.55

var current_stamina: float
var _regen_block: float = 0.0


func _ready() -> void:
	current_stamina = max_stamina


func _process(delta: float) -> void:
	if _regen_block > 0.0:
		_regen_block = maxf(_regen_block - delta, 0.0)
		return

	if current_stamina < max_stamina:
		current_stamina = minf(current_stamina + regen_per_second * delta, max_stamina)
		changed.emit(current_stamina, max_stamina)


func can_spend(amount: float) -> bool:
	return current_stamina >= amount


func spend(amount: float) -> bool:
	if amount <= 0.0:
		return true
	if not can_spend(amount):
		return false

	current_stamina -= amount
	_regen_block = regen_delay
	changed.emit(current_stamina, max_stamina)
	if current_stamina <= 0.0:
		depleted.emit()
	return true


func drain(amount: float) -> void:
	if amount <= 0.0:
		return

	current_stamina = maxf(current_stamina - amount, 0.0)
	_regen_block = regen_delay
	changed.emit(current_stamina, max_stamina)
	if current_stamina <= 0.0:
		depleted.emit()


func reset() -> void:
	current_stamina = max_stamina
	_regen_block = 0.0
	changed.emit(current_stamina, max_stamina)
	restored.emit()
