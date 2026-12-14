extends Entities_animation

# BOB is used for the walking animation, so that the Body is always on its legs
const BOB := {
	"idle": [0, 0, 1, 1],
	"walk": [0, 1, 0, -1, 0, 1, 0, -1]
}

# Sprite valiables
var head: AnimatedSprite2D
var legs: AnimatedSprite2D

@export var upper: Node2D
@export var blink_timer: Timer

func _blink() -> void:
	head.play("blink_" + facing)

func _on_head_finished() -> void:
	if head.animation.begins_with("blink"):
		head.play(current_anim)
		head.set_frame_and_progress(legs.frame, legs.frame_progress)
		blink_timer.start(randf_range(2.0, 5.0))

func _on_legs_frame_changed() -> void:
	var state := legs.animation.get_slice("_", 0)  # "idle_right" gives "idle"
	if BOB.has(state):
		upper.position.y = BOB[state][legs.frame]

# Setup where the Sprits are saved and the animations are started
func setup(parts: Dictionary [String, AnimatedSprite2D]) -> void:
	super(parts)
	head = parts["head"]
	legs = parts["legs"]
	blink_timer.timeout.connect(_blink)
	head.animation_finished.connect(_on_head_finished)
	legs.frame_changed.connect(_on_legs_frame_changed)
	blink_timer.start(randf_range(2.0, 5.0))
	head.sprite_frames.set_animation_loop("blink_right", false)
	head.sprite_frames.set_animation_loop("blink_left", false)
