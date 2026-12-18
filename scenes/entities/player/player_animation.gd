extends Entities_animation

# BOB is used for the walking animation, so that the Body is always on its legs
const BOB := {
	"idle": [0, 0, 1, 1],
	"walk": [0, 1, 0, -1, 0, 1, 0, -1],
	"run": [1, 3, 1, -2, 1, 3, 1, -2],
	"walk_back": [0, 1, 0, -1, 0, 1, 0, -1],
}
# LEAN: running, the upper body leans forward about the waist (degrees per frame, facing right).
# The run frames of the legs lean the coat the same way.
const LEAN := {
	"run": [12.0, 13.0, 14.0, 12.0, 12.0, 13.0, 14.0, 12.0],
}

# Sprite valiables
var head: AnimatedSprite2D
var legs: AnimatedSprite2D

@export var upper: Node2D
@export var blink_timer: Timer
## The point the upper body leans about (the waist), in body space facing right.
@export var waist := Vector2(-1, 4)

@export_group("Injury")
## Sprites that change with the injury but are not in parts (the weapon with the arms).
@export var weapons: Dictionary[String, AnimatedSprite2D]
## Pictures of level 1 (hurt) and 2 (badly hurt) per sprite name (parts and weapons).
## Level 0 is what each sprite shows at the start.
@export var hurt_frames: Dictionary[String, SpriteFrames]
@export var badly_hurt_frames: Dictionary[String, SpriteFrames]

var state := "idle"
var injury := 0
var _healthy_frames: Dictionary[String, SpriteFrames] = {}

func _blink() -> void:
	head.play("blink_" + facing)

func _on_head_finished() -> void:
	if head.animation.begins_with("blink"):
		head.play(current_anim)
		head.set_frame_and_progress(legs.frame, legs.frame_progress)
		blink_timer.start(randf_range(2.0, 5.0))

func _on_legs_frame_changed() -> void:
	_apply_pose()

# Bob and lean of the upper body for the current frame of the legs
func _apply_pose() -> void:
	var frame := legs.frame
	var bob: Array = BOB.get(state, [0])
	var lean: Array = LEAN.get(state, [0.0])
	var _sign := 1.0 if facing == "right" else -1.0
	var angle := deg_to_rad(lean[frame % lean.size()]) * _sign
	var pivot := Vector2(waist.x * _sign, waist.y)
	upper.rotation = angle
	upper.position = pivot - pivot.rotated(angle) + Vector2(0, bob[frame % bob.size()])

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
	var sprites := _injury_sprites()
	for key in sprites:
		_healthy_frames[key] = sprites[key].sprite_frames

func update_animation(new_state: String) -> void:
	state = new_state
	super(new_state)
	_apply_pose()

func on_facing_changed(new_facing: String) -> void:
	super(new_facing)
	# switch the pictures to the new side right away (same frame), else one frame shows the old side mirrored
	if current_anim != "":
		var frame := legs.frame
		var progress := legs.frame_progress
		play_all(state + "_" + facing)
		for p in parts.values():
			p.set_frame_and_progress(frame, progress)
	_apply_pose()

# 0 normal, 1 hurt, 2 badly hurt: swaps the pictures, the animations keep running
func set_injury(level: int) -> void:
	level = clampi(level, 0, 2)
	if level == injury:
		return
	injury = level
	var sprites := _injury_sprites()
	for key in sprites:
		var frames: SpriteFrames = _healthy_frames[key]
		if level == 1:
			frames = hurt_frames.get(key, frames)
		elif level == 2:
			frames = badly_hurt_frames.get(key, frames)
		_swap_frames(sprites[key], frames)

func _injury_sprites() -> Dictionary[String, AnimatedSprite2D]:
	var sprites: Dictionary[String, AnimatedSprite2D] = parts.duplicate()
	sprites.merge(weapons)
	return sprites

func _swap_frames(sprite: AnimatedSprite2D, frames: SpriteFrames) -> void:
	var frame := sprite.frame
	var progress := sprite.frame_progress
	sprite.sprite_frames = frames
	sprite.set_frame_and_progress(frame, progress)
