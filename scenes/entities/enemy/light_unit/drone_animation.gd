class_name DroneAnimation
extends EnemyAnimation

const MOUNT := Vector2(0, 29)           # gun mount, from the hull centre
const MUZZLE := Vector2(26, 18)         # muzzle, from the gun's pivot

@export var hover: Node2D               ## carries hull and glow; bobs and leans
@export var glow: Sprite2D
@export var gun: AnimatedSprite2D
@export var gun_levels: Array[SpriteFrames] = []
@export var glow_levels: Array[Texture2D] = []
@export var crash_scene: PackedScene
@export var hover_height := 90.0        ## hull centre above the ground
@export var auto_aim := true            ## the gun follows the rat; off: set aim_point yourself
@export var turn_speed := 5.0           ## how fast the gun follows
@export var swing_amount := 0.0003      ## how far the gun swings behind; 0 = rigid

var aim_point := Vector2.ZERO           # global point the gun aims at
var _time := 0.0
var _old_velocity := Vector2.ZERO
var _angle := PI / 4.0
var _swing := 0.0
var _swing_speed := 0.0


func _ready() -> void:
	super()
	gun.sprite_frames = gun_levels[0] if not gun_levels.is_empty() else gun.sprite_frames
	gun.play(&"idle")
	gun.animation_finished.connect(_on_gun_finished)


func _process(delta: float) -> void:
	super(delta)
	if dead or unit == null:
		return
	_time += delta
	var velocity := unit.velocity
	var acceleration := (velocity - _old_velocity) / maxf(delta, 0.0001)
	_old_velocity = velocity

	# hull: bob, lean into the movement, pulse the eye (the rotors spin in the animation "hover")
	hover.position = Vector2(0.0, -hover_height + sin(_time * 2.2) * 2.0)
	var lean := clampf(velocity.x * 0.0006, -0.12, 0.12) * facing
	hover.rotation = lerp_angle(hover.rotation, lean, 1.0 - exp(-6.0 * delta))
	glow.modulate.a = 0.5 + 0.5 * sin(_time * 3.0)

	# gun: stays on the mount, aims by itself (in the mirrored view the rat is always ahead)
	gun.position = hover.position + MOUNT.rotated(hover.rotation)
	if auto_aim and is_instance_valid(unit.player):
		aim_point = unit.player.global_position
	var local := view.to_local(aim_point)
	var want := (local - gun.position).angle()
	# the barrel sits below the joint, so it has to point a little higher to hit
	want -= asin(clampf(MUZZLE.y / maxf(local.distance_to(gun.position), 1.0), 0.0, 0.5))
	want = clampf(want, deg_to_rad(-10.0), deg_to_rad(80.0))
	_angle = lerp_angle(_angle, want, 1.0 - exp(-turn_speed * delta))
	var goal := clampf(acceleration.x * swing_amount, -0.35, 0.35)
	_swing_speed += ((goal - _swing) * 60.0 - _swing_speed * 5.0) * delta
	_swing += _swing_speed * delta
	gun.rotation = _angle + _swing * facing + sin(_time * 1.7) * 0.02


func _on_shot(_direction: Vector2) -> void:
	gun.stop()
	gun.play(&"shoot")


func _on_gun_finished() -> void:
	if gun.animation == &"shoot":
		gun.play(&"idle")


func _injury_changed(new_level: int) -> void:
	if new_level < gun_levels.size():
		swap_frames(gun, gun_levels[new_level])
	if new_level < glow_levels.size():
		glow.texture = glow_levels[new_level]


func _leave_wreck(parent: Node) -> Node2D:
	if crash_scene == null:
		return super(parent)
	var crash := crash_scene.instantiate() as DroneCrash
	parent.add_child(crash)
	crash.global_position = view.global_position
	# the crash flips its pictures instead of a mirrored view: a rotation in the mirrored view counts backwards
	crash.start(-hover.position.y, unit.velocity.x, facing < 0.0, gun.rotation * facing)
	return crash
