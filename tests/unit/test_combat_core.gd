extends TestCase

## Unit coverage for the pure combat core: attack timing, damage packets,
## stamina, health and input buffering.


func test_attack_phases_are_derived_from_frame_data() -> void:
	var attack := AttackData.new()
	attack.startup_frames = 5
	attack.active_frames = 3
	attack.recovery_frames = 10

	assert_eq(attack.total_frames(), 18)
	assert_eq(attack.phase_at(0), &"startup")
	assert_eq(attack.phase_at(4), &"startup")
	assert_eq(attack.phase_at(5), &"active")
	assert_eq(attack.phase_at(7), &"active")
	assert_eq(attack.phase_at(8), &"recovery")
	assert_eq(attack.phase_at(18), &"finished")
	assert_true(attack.is_active_at(6))
	assert_false(attack.is_active_at(8))


func test_combo_window_requires_a_next_attack() -> void:
	var attack := AttackData.new()
	attack.combo_window_start = 10
	attack.combo_window_end = 15

	assert_false(attack.is_in_combo_window(12), "Sin combo_next no hay ventana.")

	attack.combo_next = AttackData.new()
	assert_false(attack.is_in_combo_window(9))
	assert_true(attack.is_in_combo_window(10))
	assert_true(attack.is_in_combo_window(15))
	assert_false(attack.is_in_combo_window(16))


func test_damage_packet_respects_facing() -> void:
	var attack := AttackData.new()
	attack.damage = 20
	attack.stamina_cost = 10.0
	attack.hitstop_frames = 4
	attack.knockback = Vector2(100.0, -10.0)

	var right := CombatResolver.build_packet(attack, null, 1)
	assert_eq(right.damage, 20)
	assert_eq(right.hitstop_frames, 4)
	assert_eq(right.knockback, Vector2(100.0, -10.0))

	var left := CombatResolver.build_packet(attack, null, -1)
	assert_eq(left.knockback, Vector2(-100.0, -10.0))


func test_block_math_and_guard_break() -> void:
	assert_eq(CombatResolver.blocked_damage(20, 50.0), 4)
	assert_eq(CombatResolver.blocked_damage(20, 0.0), 20)
	assert_eq(CombatResolver.blocked_damage(1, 50.0), 1)


func test_parry_window() -> void:
	assert_false(CombatResolver.parry_window_is_active(0.05, 0.06, 0.18))
	assert_true(CombatResolver.parry_window_is_active(0.06, 0.06, 0.18))
	assert_true(CombatResolver.parry_window_is_active(0.12, 0.06, 0.18))
	assert_false(CombatResolver.parry_window_is_active(0.19, 0.06, 0.18))


func test_stamina_spending_regeneration_and_depletion() -> void:
	var stamina := StaminaComponent.new()
	stamina.max_stamina = 100.0
	stamina.regen_per_second = 20.0
	stamina.regen_delay = 0.5
	stamina._ready()

	assert_true(stamina.spend(30.0))
	assert_approx(stamina.current_stamina, 70.0)
	assert_false(stamina.spend(80.0), "No se puede gastar más resistencia de la disponible.")

	stamina._process(0.25)
	assert_approx(stamina.current_stamina, 70.0, 0.001, "La regeneración debe esperar el delay.")

	stamina._process(0.3)
	assert_approx(stamina.current_stamina, 70.0, 0.001, "El delay termina en este frame.")

	stamina._process(0.5)
	assert_approx(stamina.current_stamina, 80.0)

	stamina.drain(100.0)
	assert_approx(stamina.current_stamina, 0.0)
	stamina.free()


func test_health_damage_heal_and_death() -> void:
	var health := HealthComponent.new()
	health.max_health = 30
	health._ready()

	assert_eq(health.apply_damage(10), 10)
	assert_eq(health.current_health, 20)
	assert_eq(health.heal(5), 5)
	assert_eq(health.current_health, 25)
	assert_false(health.is_dead())

	assert_eq(health.apply_damage(100), 25)
	assert_eq(health.current_health, 0)
	assert_true(health.is_dead())

	health.reset()
	assert_eq(health.current_health, 30)
	health.free()


func test_input_buffer_expires_and_consumes() -> void:
	var buffer := InputBuffer.new()
	buffer.press(&"jump", 0.2)

	assert_true(buffer.is_buffered(&"jump"))
	buffer.update(0.1)
	assert_true(buffer.is_buffered(&"jump"))
	buffer.update(0.15)
	assert_false(buffer.is_buffered(&"jump"))

	buffer.press(&"attack", 0.2)
	assert_true(buffer.consume(&"attack"))
	assert_false(buffer.consume(&"attack"), "Una acción consumida no puede repetirse.")
