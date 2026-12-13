class_name RegionArt
extends RefCounted

## Per-region art direction: tile palette, background, fog and ambient particles.

const PARTICLE_TEXTURE := preload("res://assets/art/vfx/particle_spark__placeholder.png")

const MIDGROUNDS := {
	&"hub": preload("res://assets/art/environment/bg_hub_mid__placeholder.png"),
	&"marchitas": preload("res://assets/art/environment/bg_marchitas_mid__placeholder.png"),
	&"catedral": preload("res://assets/art/environment/bg_catedral_mid__placeholder.png"),
	&"catacumbas": preload("res://assets/art/environment/bg_catacumbas_mid__placeholder.png"),
	&"bosque": preload("res://assets/art/environment/bg_bosque_mid__placeholder.png"),
	&"fortaleza": preload("res://assets/art/environment/bg_fortaleza_mid__placeholder.png"),
	&"reino_sumergido": preload("res://assets/art/environment/bg_reino_mid__placeholder.png"),
	&"santuario": preload("res://assets/art/environment/bg_santuario_mid__placeholder.png"),
}

const PROPS := {
	&"hub": [
		preload("res://assets/art/environment/prop_candle__placeholder.png"),
		preload("res://assets/art/environment/prop_statue__placeholder.png"),
	],
	&"marchitas": [
		preload("res://assets/art/environment/prop_candle__placeholder.png"),
		preload("res://assets/art/environment/prop_statue__placeholder.png"),
		preload("res://assets/art/environment/prop_skull_pile__placeholder.png"),
	],
	&"catedral": [
		preload("res://assets/art/environment/prop_candle__placeholder.png"),
		preload("res://assets/art/environment/prop_banner__placeholder.png"),
		preload("res://assets/art/environment/prop_statue__placeholder.png"),
	],
	&"catacumbas": [
		preload("res://assets/art/environment/prop_skull_pile__placeholder.png"),
		preload("res://assets/art/environment/prop_candle__placeholder.png"),
		preload("res://assets/art/environment/prop_chain__placeholder.png"),
	],
	&"bosque": [
		preload("res://assets/art/environment/prop_crystal__placeholder.png"),
		preload("res://assets/art/environment/prop_candle__placeholder.png"),
	],
	&"fortaleza": [
		preload("res://assets/art/environment/prop_banner__placeholder.png"),
		preload("res://assets/art/environment/prop_chain__placeholder.png"),
		preload("res://assets/art/environment/prop_skull_pile__placeholder.png"),
	],
	&"reino_sumergido": [
		preload("res://assets/art/environment/prop_crystal__placeholder.png"),
		preload("res://assets/art/environment/prop_chain__placeholder.png"),
	],
	&"santuario": [
		preload("res://assets/art/environment/prop_candle__placeholder.png"),
		preload("res://assets/art/environment/prop_crystal__placeholder.png"),
		preload("res://assets/art/environment/prop_statue__placeholder.png"),
	],
}

const THEMES := {
	&"hub": {
		"tile": preload("res://assets/art/environment/tile_hub__placeholder.png"),
		"background": preload("res://assets/art/environment/bg_hub__placeholder.png"),
		"fog": Color(0.16, 0.12, 0.08, 0.18),
		"particle": Color(0.9, 0.74, 0.42, 0.55),
		"particle_direction": Vector2(0, -1),
		"particle_gravity": Vector2(0, -5),
		"particle_speed_min": 5.0,
		"particle_speed_max": 16.0,
	},
	&"marchitas": {
		"tile": preload("res://assets/art/environment/tile_marchitas__placeholder.png"),
		"background": preload("res://assets/art/environment/bg_marchitas__placeholder.png"),
		"fog": Color(0.22, 0.16, 0.12, 0.15),
		"particle": Color(0.72, 0.66, 0.58, 0.5),
		"particle_direction": Vector2(0, 1),
		"particle_gravity": Vector2(0, 4),
		"particle_speed_min": 4.0,
		"particle_speed_max": 12.0,
	},
	&"catedral": {
		"tile": preload("res://assets/art/environment/tile_catedral__placeholder.png"),
		"background": preload("res://assets/art/environment/bg_catedral__placeholder.png"),
		"fog": Color(0.16, 0.12, 0.24, 0.2),
		"particle": Color(0.68, 0.58, 0.86, 0.5),
		"particle_direction": Vector2(0, -1),
		"particle_gravity": Vector2(0, -2),
		"particle_speed_min": 2.0,
		"particle_speed_max": 8.0,
	},
	&"catacumbas": {
		"tile": preload("res://assets/art/environment/tile_catacumbas__placeholder.png"),
		"background": preload("res://assets/art/environment/bg_catacumbas__placeholder.png"),
		"fog": Color(0.10, 0.14, 0.08, 0.26),
		"particle": Color(0.52, 0.62, 0.38, 0.45),
		"particle_direction": Vector2(0, -1),
		"particle_gravity": Vector2(0, -3),
		"particle_speed_min": 2.0,
		"particle_speed_max": 7.0,
	},
	&"bosque": {
		"tile": preload("res://assets/art/environment/tile_bosque__placeholder.png"),
		"background": preload("res://assets/art/environment/bg_bosque__placeholder.png"),
		"fog": Color(0.10, 0.16, 0.09, 0.2),
		"particle": Color(0.62, 0.72, 0.42, 0.5),
		"particle_direction": Vector2(0, 1),
		"particle_gravity": Vector2(0, 5),
		"particle_speed_min": 4.0,
		"particle_speed_max": 14.0,
	},
	&"fortaleza": {
		"tile": preload("res://assets/art/environment/tile_fortaleza__placeholder.png"),
		"background": preload("res://assets/art/environment/bg_fortaleza__placeholder.png"),
		"fog": Color(0.10, 0.11, 0.14, 0.2),
		"particle": Color(0.55, 0.62, 0.72, 0.5),
		"particle_direction": Vector2(0, 1),
		"particle_gravity": Vector2(0, 45),
		"particle_speed_min": 30.0,
		"particle_speed_max": 70.0,
	},
	&"reino_sumergido": {
		"tile": preload("res://assets/art/environment/tile_reino__placeholder.png"),
		"background": preload("res://assets/art/environment/bg_reino__placeholder.png"),
		"fog": Color(0.06, 0.16, 0.16, 0.24),
		"particle": Color(0.45, 0.75, 0.72, 0.5),
		"particle_direction": Vector2(0, -1),
		"particle_gravity": Vector2(0, -8),
		"particle_speed_min": 3.0,
		"particle_speed_max": 10.0,
	},
	&"santuario": {
		"tile": preload("res://assets/art/environment/tile_santuario__placeholder.png"),
		"background": preload("res://assets/art/environment/bg_santuario__placeholder.png"),
		"fog": Color(0.20, 0.16, 0.08, 0.15),
		"particle": Color(0.92, 0.82, 0.52, 0.55),
		"particle_direction": Vector2(0, -1),
		"particle_gravity": Vector2(0, -4),
		"particle_speed_min": 3.0,
		"particle_speed_max": 12.0,
	},
}


static func theme_for(region_id: StringName) -> Dictionary:
	return THEMES.get(region_id, THEMES[&"marchitas"]) as Dictionary


static func tile_for(region_id: StringName) -> Texture2D:
	return theme_for(region_id)["tile"] as Texture2D


static func background_for(region_id: StringName) -> Texture2D:
	return theme_for(region_id)["background"] as Texture2D


static func midground_for(region_id: StringName) -> Texture2D:
	return MIDGROUNDS.get(region_id, MIDGROUNDS[&"marchitas"]) as Texture2D


static func props_for(region_id: StringName) -> Array:
	return PROPS.get(region_id, PROPS[&"marchitas"]) as Array
