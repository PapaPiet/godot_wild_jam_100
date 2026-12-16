extends Enemy

@onready var player: Node2D = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	var input: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	#move(input) # inherited from Entity


func _on_wait_to_shoot_timeout() -> void:
	var distance = global_position.distance_to(player.global_position)
	if(distance <= attack_range):
		var dir = muzzle.global_position.direction_to(player.global_position)
		spawn_bullet(dir)
	else:
		walk_to_player(player.global_position)
	
