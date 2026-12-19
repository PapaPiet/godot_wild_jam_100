class_name GuardAnimation
extends EnemyAnimation

signal exploded(at: Vector2)            ## explode() went off here: for damage, camera shake and sound

const EXPLOSION_ANCHOR := Vector2(90, 134)   # pixel of the explosion picture that sits on the ground

@export var gun: AnimatedSprite2D
@export var shield: Sprite2D
@export var gun_levels: Array[SpriteFrames] = []
@export var shield_levels: Array[Texture2D] = []
@export var has_shield := false
@export var auto_aim := true            ## the gun arm follows the rat; off: set aim_point yourself
@export var drop_gun_when_badly_hurt := true
@export var explosion: SpriteFrames = preload("res://assets/textures/enemies/drone/frames/drone_explosion.tres")
@export var cracks: Texture2D = preload("res://assets/textures/enemies/effects/ground_cracks.png")

var armless := false
var aim_point := Vector2.ZERO           # global point the gun arm aims at


func _ready() -> void:
	super()
	if not gun_levels.is_empty():
		gun.sprite_frames = gun_levels[0]
	gun.play(&"idle")
	gun.animation_finished.connect(_on_gun_finished)
	shield.visible = has_shield
	if not shield_levels.is_empty():
		shield.texture = shield_levels[0]


func _process(delta: float) -> void:
	super(delta)
	if dead or unit == null or armless:
		return
	if auto_aim and is_instance_valid(unit.player):
		aim_point = unit.player.global_position
	aim_at(aim_point)


func aim_at(point: Vector2) -> void:
	var local := view.to_local(point) - gun.position
	gun.rotation = clampf(local.angle(), -0.6, 0.9)


func _on_shot(_direction: Vector2) -> void:
	if armless:
		return
	gun.stop()
	gun.play(&"shoot")


func _on_gun_finished() -> void:
	if gun.animation == &"shoot":
		gun.play(&"idle")


func _injury_changed(new_level: int) -> void:
	if new_level < gun_levels.size():
		swap_frames(gun, gun_levels[new_level])
	if new_level < shield_levels.size():
		shield.texture = shield_levels[new_level]
	if new_level == 2 and drop_gun_when_badly_hurt and not armless:
		armless = true
		drop(gun)
		drop(shield, null, 6.0, PI / 2.0)
		walk_anim = &"run"              # without its arm it storms at the rat


## The overload's end: it blows itself up. Nothing of it stays but cracks in the ground. Call die() after it.
func explode() -> void:
	if dead:
		return
	dead = true
	_end_action()
	var at := view.global_position
	effect(explosion, &"explode", at, EXPLOSION_ANCHOR)
	decal(cracks, at)
	view.hide()
	exploded.emit(at)


func _wreck_built(_wreck: Node2D, wreck_view: Node2D) -> void:
	drop(gun, wreck_view, 0.0)
	drop(shield, wreck_view, 0.0, PI / 2.0)
