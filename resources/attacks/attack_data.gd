class_name AttackData
extends Resource

## Data-driven attack definition. The animation is presentation; this resource
## is the source of truth for combat timing and hit properties.

@export var id: StringName = &"attack"
@export var display_name: String = "Attack"
@export_group("Timing")
@export_range(0, 120) var startup_frames: int = 6
@export_range(1, 120) var active_frames: int = 3
@export_range(0, 120) var recovery_frames: int = 10
@export_group("Damage")
@export var damage: int = 10
@export var poise_damage: int = 10
@export var stamina_cost: float = 15.0
@export var hitstop_frames: int = 4
@export var knockback: Vector2 = Vector2(120.0, -30.0)
@export_group("Hitbox")
@export var hitbox_offset: Vector2 = Vector2(22.0, -22.0)
@export var hitbox_size: Vector2 = Vector2(30.0, 24.0)
@export_group("Projectile")
@export var projectile_scene: PackedScene
@export var projectile_speed: float = 180.0
@export_group("Combo")
@export var combo_next: AttackData
@export_range(0, 120) var combo_window_start: int = 0
@export_range(0, 120) var combo_window_end: int = 0
@export_group("Tags")
@export var tags: Array[StringName] = []


func total_frames() -> int:
	return startup_frames + active_frames + recovery_frames


func phase_at(frame: int) -> StringName:
	if frame < startup_frames:
		return &"startup"
	if frame < startup_frames + active_frames:
		return &"active"
	if frame < total_frames():
		return &"recovery"
	return &"finished"


func is_active_at(frame: int) -> bool:
	return frame >= startup_frames and frame < startup_frames + active_frames


func is_in_combo_window(frame: int) -> bool:
	if combo_next == null or combo_window_end <= combo_window_start:
		return false
	return frame >= combo_window_start and frame <= combo_window_end
