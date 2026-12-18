extends Enemy

func _physics_process(delta: float) -> void:
	if(is_instance_valid(player) == true):
		if(in_range()):
			move(Vector2.ZERO)
		else:
			walk_to_player(player.global_position)
	else:
		return


func _on_wait_to_shoot_timeout() -> void:
	if(is_instance_valid(player) and in_range()):
		var dir = muzzle.global_position.direction_to(player.global_position)
		spawn_bullet(dir)
	
