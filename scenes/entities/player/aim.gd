extends Node

signal facing_changed(facing: String)

@export var head: AnimatedSprite2D
@export var head_max_angle := 0.35 # radiant
@export var shoulder: Node2D
@export var weapon_back: AnimatedSprite2D
@export var weapon_front: AnimatedSprite2D
@export var arm_max_angle := 1.0 # radiant, ca. 57°

var facing := "right"
var base_x := {}
## Set by the player while sprinting: the rat looks where it runs ("right"/"left"), "" = follow the mouse
var forced_facing := ""

@onready var player: Node2D = get_parent()

func _ready() -> void:
	for n in [shoulder, weapon_back, weapon_front]:
		base_x[n] = n.position.x

func _physics_process(_delta: float) -> void:
	if forced_facing != "":
		_set_facing(forced_facing)
		_relax()
		return
	var mouse := player.get_global_mouse_position()
	_update_facing(mouse)
	_aim_node(head, mouse, head_max_angle)
	_aim_node(shoulder, mouse, arm_max_angle)

func _update_facing(mouse: Vector2) -> void:
	_set_facing("right" if mouse.x >= player.global_position.x else "left")

func _set_facing(new_facing: String) -> void:
	if new_facing != facing:
		facing = new_facing
		facing_changed.emit(facing)
		_mirror_weapon()

# turns node towards the mouse
func _aim_node(node: Node2D, mouse: Vector2, max_angle: float) -> void:
	var dir := mouse - node.global_position
	if facing == "left":
		dir.x = -dir.x
	var angle := clampf(dir.angle(), -max_angle, max_angle)
	var world := angle if facing == "right" else -angle
	# the upper body may lean (running): aim in world space
	node.rotation = world - (node.get_parent() as Node2D).global_rotation

# no target (sprinting): rifle held low with the body, head turned back a little against the lean
func _relax() -> void:
	var lean: float = (head.get_parent() as Node2D).rotation
	head.rotation = lerp_angle(head.rotation, -lean * 0.6, 0.3)
	shoulder.rotation = lerp_angle(shoulder.rotation, 0.0, 0.3)

func _mirror_weapon() -> void:
	var _sign := 1.0 if facing == "right" else -1.0
	for n in [shoulder, weapon_back, weapon_front]:
		n.position.x = base_x[n] * _sign
