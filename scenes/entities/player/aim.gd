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

@onready var player: Node2D = get_parent()

func _ready() -> void:
	for n in [shoulder, weapon_back, weapon_front]:
		base_x[n] = n.position.x
	_weapon_switch_side()

func _physics_process(_delta: float) -> void:
	var mouse := player.get_global_mouse_position()
	_update_facing(mouse)
	_aim_node(head, mouse, head_max_angle)
	_aim_node(shoulder, mouse, arm_max_angle)

func _update_facing(mouse: Vector2) -> void:
	var new_facing := "right" if mouse.x >= player.global_position.x else "left"
	if new_facing != facing:
		facing = new_facing
		facing_changed.emit(facing)
		_mirror_weapon()
		_weapon_switch_side()

# turns node towards the mouse
func _aim_node(node: Node2D, mouse: Vector2, max_angle: float) -> void:
	var dir := mouse - node.global_position
	if facing == "left":
		dir.x = -dir.x
	var angle := clampf(dir.angle(), -max_angle, max_angle)
	node.rotation = angle if facing == "right" else -angle

func _mirror_weapon() -> void:
	var _sign := 1.0 if facing == "right" else -1.0
	for n in [shoulder, weapon_back, weapon_front]:
		n.position.x = base_x[n] * _sign

# same anim + same frame
func _weapon_switch_side() -> void:
	for w: AnimatedSprite2D in [weapon_back, weapon_front]:
		var f := w.frame
		var action := w.animation.get_slice("_", 0) # "reload_right" gives "reload"
		if w.is_playing():
			w.play(action + "_" + facing)
		else:
			w.animation = action + "_" + facing
		w.frame = f
