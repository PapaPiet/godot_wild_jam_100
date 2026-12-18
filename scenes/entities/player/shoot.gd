extends Node

signal ammo_changed(ammo: int, mag_size: int)
signal shot_fired(direction: Vector2)

@export var aim: Node
@export var shoulder: Node2D
@export var weapon_back: AnimatedSprite2D
@export var weapon_front: AnimatedSprite2D
@export var mag_size := 30
@export var automatic := true # hold = fire
@export var projectile_scene: PackedScene
@export var muzzle_distance := 20.0

var ammo := 0
var shooting := false
var reloading := false
## No shooting (sprinting); reloading still works
var blocked := false

func _ready() -> void:
	for w: AnimatedSprite2D in [weapon_back, weapon_front]:
		for a in ["shoot_right", "shoot_left", "reload_right", "reload_left"]:
			w.sprite_frames.set_animation_loop(a, false)
	weapon_front.animation_finished.connect(_on_weapon_finished)
	aim.facing_changed.connect(_on_facing_changed)
	ammo = mag_size
	ammo_changed.emit(ammo, mag_size)
	_weapon_hold()

func _physics_process(_delta: float) -> void:
	if reloading:
		return
	if Input.is_action_just_pressed("reload") and ammo < mag_size:
		_start_reload()
	elif blocked:
		return
	elif _wants_to_shoot() and not shooting:
		if ammo > 0:
			_shoot()
		elif Input.is_action_just_pressed("shoot"):
			_start_reload() # empty mag reload

func _wants_to_shoot() -> bool:
	if automatic:
		return Input.is_action_pressed("shoot")
	return Input.is_action_just_pressed("shoot")

func _shoot() -> void:
	var dir := _aim_direction()
	shooting = true
	ammo -= 1
	ammo_changed.emit(ammo, mag_size)
	shot_fired.emit(_aim_direction())
	var bullet := projectile_scene.instantiate()
	bullet.direction = dir
	bullet.rotation = dir.angle()
	get_tree().current_scene.add_child(bullet)
	bullet.global_position = shoulder.global_position + dir * muzzle_distance
	_play_weapon("shoot")
	print("Schuss! Munition: ", ammo, "/", mag_size) # test TODO!! delete me

func _start_reload() -> void:
	reloading = true
	_play_weapon("reload")

func _play_weapon(action: String) -> void:
	for w: AnimatedSprite2D in [weapon_back, weapon_front]:
		w.play(action + "_" + aim.facing)

func _on_weapon_finished() -> void:
	if reloading:
		ammo = mag_size
		ammo_changed.emit(ammo, mag_size)
		print("Nachgeladen: ", ammo, "/", mag_size) # test TODO!! delete me
	shooting = false
	reloading = false
	_weapon_hold()

# sleep frame befor reload
func _weapon_hold() -> void:
	for w: AnimatedSprite2D in [weapon_back, weapon_front]:
		w.stop()
		w.animation = "reload_" + aim.facing
		w.frame = 0

# switch side
func _on_facing_changed(new_facing: String) -> void:
	for w: AnimatedSprite2D in [weapon_back, weapon_front]:
		var f := w.frame
		var action := w.animation.get_slice("_", 0) # "reload_right" gives "reload"
		if w.is_playing():
			w.play(action + "_" + new_facing)
		else:
			w.animation = action + "_" + new_facing
		w.frame = f

# barrel direction
func _aim_direction() -> Vector2:
	var forward := Vector2.RIGHT if aim.facing == "right" else Vector2.LEFT
	return forward.rotated(shoulder.global_rotation)
