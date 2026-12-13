class_name EnemyData
extends Resource

## Data-driven enemy archetype. Shared by normal enemies and bosses.

@export var id: StringName = &"enemy"
@export var display_name: String = "Enemy"
@export_group("Stats")
@export var max_health: int = 60
@export var poise: int = 20
@export var currency_drop: int = 20
@export_group("Movement")
@export var move_speed: float = 45.0
@export var chase_speed: float = 70.0
@export var detection_range: float = 180.0
@export var attack_range: float = 46.0
@export var is_flying: bool = false
@export var patrol_distance: float = 56.0
@export_group("Combat")
@export var attack_data: AttackData
@export var second_attack: AttackData
@export var third_attack: AttackData
@export var attack_cooldown: float = 1.1
@export var stagger_time: float = 0.35
@export_group("Presentation")
@export var sprite_texture: Texture2D
@export var sprite_texture_alt: Texture2D
@export var sprite_attack_texture: Texture2D
@export var sprite_scale: Vector2 = Vector2.ONE
@export var tint: Color = Color.WHITE
