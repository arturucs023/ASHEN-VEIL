extends CanvasLayer

## In-game HUD. Reads the current player, GameState and boss each frame.

@onready var health_bar: StatBar = $Root/HealthBar
@onready var stamina_bar: StatBar = $Root/StaminaBar
@onready var names_label: Label = $Root/NamesLabel
@onready var lost_names_label: Label = $Root/LostNamesLabel
@onready var weapon_label: Label = $Root/WeaponLabel
@onready var interaction_label: Label = $Root/InteractionLabel
@onready var boss_container: Control = $Root/BossContainer
@onready var boss_name: Label = $Root/BossContainer/BossName
@onready var boss_bar: StatBar = $Root/BossContainer/BossBar
@onready var room_label: Label = $Root/RoomLabel
@onready var victory_label: Label = $Root/VictoryLabel
@onready var wax_label: Label = $Root/WaxLabel
@onready var level_label: Label = $Root/LevelLabel


func _ready() -> void:
	add_to_group("hud")


func set_room_name(room_name: String) -> void:
	room_label.text = room_name


func show_victory(message: String) -> void:
	victory_label.text = message
	victory_label.visible = true


func hide_victory() -> void:
	victory_label.visible = false


func _process(_delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Player
	if player != null:
		health_bar.set_values(player.health.current_health, player.health.max_health)
		stamina_bar.set_values(player.stamina.current_stamina, player.stamina.max_stamina)
		weapon_label.text = player.get_weapon_name()
		var prompt := player.get_interaction_prompt()
		interaction_label.text = prompt
		interaction_label.visible = not prompt.is_empty()

	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		names_label.text = "NOMBRES  %d" % game_state.player_names
		lost_names_label.visible = game_state.has_lost_names
		wax_label.text = "Cera  ×%d" % game_state.item_count(&"name_wax")
		level_label.text = "Nv. %d" % game_state.stats.level
	else:
		names_label.text = "NOMBRES  0"
		lost_names_label.visible = false
		wax_label.text = "Cera  ×0"
		level_label.text = "Nv. 1"

	var boss := _nearest_boss()
	if boss != null and boss.state != EnemyBase.State.DEAD:
		boss_container.visible = true
		boss_name.text = boss.data.display_name if boss.data != null else "JEFE"
		boss_bar.set_values(boss.health.current_health, boss.health.max_health)
	else:
		boss_container.visible = false


func _nearest_boss() -> EnemyBase:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	var best: EnemyBase
	var best_distance := 420.0
	for node in get_tree().get_nodes_in_group("boss"):
		var boss := node as EnemyBase
		if boss == null or boss.state == EnemyBase.State.DEAD:
			continue
		var distance := 0.0
		if player != null:
			distance = boss.global_position.distance_to(player.global_position)
		if best == null or distance < best_distance:
			best = boss
			best_distance = distance
	return best
