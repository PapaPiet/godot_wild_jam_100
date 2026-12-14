extends Entity

# inherited from Entity.parts
@onready var head: AnimatedSprite2D = parts["head"]
@onready var torso: AnimatedSprite2D = parts["torso"]
@onready var tail: AnimatedSprite2D = parts["tail"]
@onready var legs: AnimatedSprite2D = parts["legs"]

#player specific
@onready var blink_timer: Timer = $blink_timer


const BOB := {
	"idle": [0, 0, 1, 1],
	"walk": [0, 1, 0, -1, 0, 1, 0, -1]
}

func _ready() -> void:
	get_sprite_position() # inherited from Entity
	blink_timer.start(randf_range(2.0, 5.0))
	head.sprite_frames.set_animation_loop("blink_right", false)
	head.sprite_frames.set_animation_loop("blink_left", false)
	
func _physics_process(delta: float) -> void:
	var input: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	move(input) # inherited from Entity
	
	# animation
	var state := "walk" if velocity.length() > 1.0 else "idle"
