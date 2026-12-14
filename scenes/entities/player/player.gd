extends Entity

@onready var aim: Node = $aim
@onready var animation: Entities_animation = $animation

func _ready() -> void:
	animation.setup(parts)
	aim.facing_changed.connect(animation._on_facing_changed)
		
func _physics_process(delta: float) -> void:
	var input: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	move(input) # inherited from Entity
	
	# animation
	var state := "walk" if velocity.length() > 1.0 else "idle"
	animation.update_animation(state)
