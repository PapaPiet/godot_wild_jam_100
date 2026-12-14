extends Entities_animation

func _blink(head: AnimatedSprite2D, facing: String) -> void:
	head.play("blink_" + facing)

func _on_head_finished(head: AnimatedSprite2D, legs: AnimatedSprite2D, current_anim: String, blink_timer: Timer) -> void:
	if head.animation.begins_with("blink"):
		head.play(current_anim)
		head.set_frame_and_progress(legs.frame, legs.frame_progress)
		blink_timer.start(randf_range(2.0, 5.0))

func _on_legs_frame_changed(legs: AnimatedSprite2D, BOB: Dictionary, upper: Node2D) -> void:
	var state := legs.animation.get_slice("_", 0)  # "idle_right" gives "idle"
	if BOB.has(state):
		upper.position.y = BOB[state][legs.frame]

func _on_facing_changed(new_facing: String, facing: String, parts: Dictionary, base_x: Dictionary, base_offset_x: Dictionary) -> void:
	facing = new_facing
	mirror_parts(parts, facing, base_x, base_offset_x)

func aufruf(blink_timer: Timer, head: AnimatedSprite2D, legs: AnimatedSprite2D, aim: Node, current_anim: String, state: String, facing: String, parts: Dictionary):
	blink_timer.timeout.connect(_blink)
	head.animation_finished.connect(_on_head_finished)
	legs.frame_changed.connect(_on_legs_frame_changed)
	aim.facing_changed.connect(_on_facing_changed)
	play_all((state + "_" + facing), current_anim, parts)
