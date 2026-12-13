extends TestCase

## Every gameplay clip must exist, contain real distinct frames and expose the
## hitbox-aligned events the debug overlays and feedback rely on.


func _sets() -> Array[AnimationSet]:
	return [
		AnimClipLibrary.player(),
		AnimClipLibrary.peregrino(),
		AnimClipLibrary.cuervo(),
		AnimClipLibrary.sepulturero(),
	]


func _requirements() -> Array[Array]:
	return [
		AnimClipLibrary.REQUIRED_PLAYER,
		AnimClipLibrary.REQUIRED_ENEMY,
		AnimClipLibrary.REQUIRED_ENEMY,
		AnimClipLibrary.REQUIRED_BOSS,
	]


func test_every_required_clip_has_frames() -> void:
	var sets := _sets()
	var requirements := _requirements()
	for index in range(sets.size()):
		var set: AnimationSet = sets[index]
		var missing: Array[StringName] = set.missing(requirements[index])
		assert_true(missing.is_empty(), "Faltan clips: %s" % str(missing))
		for clip in set.clips:
			assert_true(clip.is_valid(), "Clip vacío: %s" % clip.id)
			assert_true(clip.frame_count() >= 1, "Clip sin frames: %s" % clip.id)


func test_clips_have_no_consecutive_duplicate_frames() -> void:
	for set in _sets():
		for clip in set.clips:
			for frame in range(1, clip.frame_count()):
				var previous := clip.frames[frame - 1]
				var current := clip.frames[frame]
				assert_false(
					previous.get_instance_id() == current.get_instance_id(),
					"Frames consecutivos idénticos en %s:%d" % [clip.id, frame]
				)


func test_attack_clips_align_hitbox_events() -> void:
	var attack_ids: Array[StringName] = [&"light_attack", &"heavy_attack", &"attack", &"attack_1", &"attack_2"]
	for set in _sets():
		for clip in set.clips:
			if not attack_ids.has(clip.id):
				continue
			var has_on := false
			var has_off := false
			for frame in range(clip.frame_count()):
				var event := clip.event_at(frame)
				if event == &"hitbox_on":
					has_on = true
				elif event == &"hitbox_off":
					has_off = true
			assert_true(has_on, "%s no tiene hitbox_on" % clip.id)
			assert_true(has_off, "%s no tiene hitbox_off" % clip.id)


func test_boss_has_phase_transition_and_distinct_sweeps() -> void:
	var boss := AnimClipLibrary.sepulturero()
	assert_true(boss.has_clip(&"phase_transition"))
	assert_true(boss.has_clip(&"attack_1"))
	assert_true(boss.has_clip(&"attack_2"))
	var slam := boss.get_clip(&"attack_1")
	var sweep := boss.get_clip(&"attack_2")
	assert_false(
		slam.frames[0].get_instance_id() == sweep.frames[0].get_instance_id(),
		"El golpe y el barrido no deben compartir el mismo frame."
	)


func test_play_state_locks_reactions() -> void:
	var sprite := AnimatedSprite2D.new()
	var animator := CharacterAnimator.new()
	animator.animated_sprite = sprite
	animator.set_animation_set(AnimClipLibrary.player())

	assert_true(animator.play_state(&"run"))
	assert_true(animator.play_state(&"hurt"))
	assert_true(animator.is_locked())
	assert_false(animator.play_state(&"idle"))
	assert_true(animator.play_state(&"death"))

	animator.free()
	sprite.free()
