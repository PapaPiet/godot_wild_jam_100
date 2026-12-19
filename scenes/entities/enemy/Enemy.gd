@abstract class_name Enemy
extends Entity

@export var attack_range := 300.0
@export var nav_agent: NavigationAgent2D
@onready var player: Node2D = get_tree().get_first_node_in_group("player")

func walk_to_player(player_pos: Vector2):
	nav_agent.target_position = player_pos
	var next_point := nav_agent.get_next_path_position()
	move(global_position.direction_to(next_point))

func in_range() -> bool:
	var distance = global_position.distance_to(player.global_position)
	if(distance <= attack_range):
		return true
	else:
		return false


# For the animation (EnemyAnimation listens to these): a shot leaves the muzzle, the enemy dies.
signal shot(direction: Vector2)
signal died

func spawn_bullet(dir: Vector2):
	super(dir)
	shot.emit(dir)

func die() -> void:
	died.emit()
	super()
