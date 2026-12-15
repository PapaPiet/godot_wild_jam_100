extends Entity

@onready var aim: Node = $aim
@onready var animation: Entities_animation = $animation


func _ready() -> void: 
	animation.setup(parts)
	aim.facing_changed.connect(animation.on_facing_changed) # waits on changes and changes the sprite 
		
func _physics_process(delta: float) -> void:
	# Player input WASD and Arrow Keys
	var input: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	move(input) # inherited from Entity
	
	var state := "walk" if velocity.length() > 1.0 else "idle"
	# Automaticly updates all Animations of the charecter
	animation.update_animation(state)
