extends TestCase

## Unit coverage for the frame-based animation core.


func _texture() -> Texture2D:
	var texture := PlaceholderTexture2D.new()
	texture.size = Vector2i(16, 16)
	return texture


func test_clip_metadata_and_events() -> void:
	var frames: Array[Texture2D] = [_texture(), _texture(), _texture()]
	var clip := AnimationClip.create(&"attack", frames, 24.0, false, 10, true)
	clip.events = {1: &"hitbox_on", "2": &"hitbox_off"}

	assert_eq(clip.frame_count(), 3)
	assert_true(clip.is_valid())
	assert_false(clip.loop)
	assert_eq(clip.priority, 10)
	assert_true(clip.provisional)
	assert_eq(clip.event_at(1), &"hitbox_on")
	assert_eq(clip.event_at(2), &"hitbox_off")
	assert_eq(clip.event_at(0), &"")


func test_animation_set_lookup_and_missing() -> void:
	var set := AnimationSet.new()
	set.add_clip(AnimationClip.create(&"idle", [_texture()]))
	set.add_clip(AnimationClip.create(&"run", [_texture(), _texture()]))

	assert_true(set.has_clip(&"idle"))
	assert_eq(set.get_clip(&"run").frame_count(), 2)
	var missing := set.missing([&"idle", &"attack", &"run"])
	assert_eq(missing.size(), 1)
	assert_eq(missing[0], &"attack")


func test_animator_plays_clips_and_respects_priority() -> void:
	var sprite := AnimatedSprite2D.new()
	var animator := CharacterAnimator.new()
	animator.animated_sprite = sprite

	var set := AnimationSet.new()
	set.add_clip(AnimationClip.create(&"idle", [_texture()], 8.0, true, 0))
	set.add_clip(AnimationClip.create(&"hurt", [_texture()], 12.0, false, 20))
	animator.set_animation_set(set)

	assert_true(animator.play(&"idle"))
	assert_eq(animator.current_id(), &"idle")
	assert_true(animator.play(&"hurt"))
	assert_eq(animator.current_id(), &"hurt")
	assert_false(animator.play(&"idle"), "Una animación de menor prioridad no debe interrumpir hurt.")
	assert_true(animator.play(&"idle", true), "Force debe permitir el cambio.")

	animator.free()
	sprite.free()


func test_animator_reports_missing_clip() -> void:
	var sprite := AnimatedSprite2D.new()
	var animator := CharacterAnimator.new()
	animator.animated_sprite = sprite
	animator.set_animation_set(AnimationSet.new())

	assert_false(animator.play(&"does_not_exist"))
	assert_eq(animator.current_id(), &"")

	animator.free()
	sprite.free()
