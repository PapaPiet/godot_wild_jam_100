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
## The empty magazine falls out as its own sprite into the world: it does not turn with the weapon and
## stays on the ground where it landed. Strip of pictures, the last one lies on the ground.
@export var magazine_drop: Texture2D = preload("res://assets/textures/player/magazine_drop.png")
@export var magazine_lies := 6.0 # seconds on the ground before it fades out

const MAG_PICTURES := 10 # pictures in magazine_drop.png
const MAG_FALLS_AT := 3 # reload picture in which the magazine leaves the weapon
const MAG_PICTURE_TIME := 0.05 # seconds per picture, like the reload
const MAG_IN_CELL := Vector2(140, 43) # magazine centre in the weapon_front picture (reload_right) when it falls out
const MAG_IN_STRIP := Vector2(16, 14) # the same point in the strip's first picture
const MAG_DRAWN_FALL := 85.0 # the pictures fall this far, from that point down to the ground line
const GROUND := 64.0 # the rat's feet below its origin

var ammo := 0
var shooting := false
var reloading := false
## No shooting (sprinting); reloading still works
var blocked := false
var _mag_dropped := false

func _ready() -> void:
	for w: AnimatedSprite2D in [weapon_back, weapon_front]:
		for a in ["shoot_right", "shoot_left", "reload_right", "reload_left"]:
			w.sprite_frames.set_animation_loop(a, false)
	weapon_front.animation_finished.connect(_on_weapon_finished)
	weapon_front.frame_changed.connect(_on_weapon_frame)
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
	_mag_dropped = false
	_play_weapon("reload")

func _on_weapon_frame() -> void:
	if reloading and not _mag_dropped and weapon_front.is_playing() and weapon_front.frame == MAG_FALLS_AT:
		_mag_dropped = true
		_drop_magazine()

# the magazine falls from where it sits in the (turned) weapon, upright in the world, onto the ground under the rat
func _drop_magazine() -> void:
	var player := get_parent() as Node2D
	if magazine_drop == null or player.get_parent() == null:
		return
	var right: bool = aim.facing == "right"
	var cell_size := weapon_front.sprite_frames.get_frame_texture(weapon_front.animation, weapon_front.frame).get_size()
	var in_cell := MAG_IN_CELL if right else Vector2(cell_size.x - MAG_IN_CELL.x, MAG_IN_CELL.y)
	var start := weapon_front.to_global(in_cell - cell_size / 2.0 + weapon_front.offset).round()
	var ground := player.to_global(Vector2(0, GROUND)).y
	var width := magazine_drop.get_width() / MAG_PICTURES
	var mag := Sprite2D.new()
	mag.texture = magazine_drop
	mag.hframes = MAG_PICTURES
	mag.centered = false
	mag.flip_h = not right
	mag.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mag.offset = -Vector2(MAG_IN_STRIP.x if right else width - MAG_IN_STRIP.x, MAG_IN_STRIP.y)
	mag.z_index = weapon_front.z_index # falls in front of the rat, like the weapon it comes from
	player.get_parent().add_child(mag)
	mag.global_position = start
	# the pictures fall MAG_DRAWN_FALL; the rest (weapon raised or lowered) the sprite itself falls, so it lands on the ground
	var fall := (MAG_PICTURES - 1) * MAG_PICTURE_TIME
	var t := mag.create_tween().set_parallel()
	t.tween_property(mag, "frame", MAG_PICTURES - 1, fall)
	t.tween_property(mag, "global_position:y", ground - MAG_DRAWN_FALL, fall).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.chain().tween_callback(mag.set.bind("z_index", -1)) # on the ground: under everyone walking past
	t.chain().tween_interval(magazine_lies)
	t.chain().tween_property(mag, "modulate:a", 0.0, 1.0)
	t.chain().tween_callback(mag.queue_free)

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
