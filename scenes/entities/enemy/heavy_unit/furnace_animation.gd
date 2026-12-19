class_name FurnaceAnimation
extends EnemyAnimation
## Ofen (heavy unit): slow and armoured. Close up a hammer blow: `await play_action(&"slam")`. Picture 4 holds
## the hammer up (the warning), on picture 6 it hits the ground: shockwave, cracks and the signal `impact`.
## After the blow the furnace door opens to cool down: play_action(&"vent_open"), update_animation(&"vent"),
## play_action(&"vent_close"). The flamethrower sits as a hand on the near arm, turns at the elbow, rides along
## with the body and aims at the rat by itself; flame_on() / flame_off() burn with it.

signal impact(at: Vector2)              ## the hammer hits the ground (picture 6 of "slam")

const HAMMER_HIT := Vector2(68, 0)      # where the hammer meets the ground, from the ground point
const HIT_FRAME := 5                    # picture 6 of "slam"
const SHOCKWAVE_ANCHOR := Vector2(115, 94)
# where the flamethrower sits in every picture, from its resting place: it rides on the elbow of the near arm
const MOUNT_MOVES := {
	"idle": [Vector2(0, 0), Vector2(0, 1), Vector2(0, 1), Vector2(0, 1)],
	"walk": [Vector2(0, 2), Vector2(1, 3), Vector2(0, 1), Vector2(0, 0), Vector2(0, 2), Vector2(1, 3), Vector2(0, 1), Vector2(0, 0)],
	"slam": [Vector2(-3, 1), Vector2(-7, 2), Vector2(-10, 1), Vector2(-11, -1), Vector2(3, 3), Vector2(14, 18), Vector2(14, 20), Vector2(14, 19), Vector2(6, 10), Vector2(0, 2)],
	"vent_open": [Vector2(1, 3), Vector2(2, 6), Vector2(3, 8)],
	"vent": [Vector2(3, 8), Vector2(3, 9), Vector2(3, 8), Vector2(3, 6)],
	"vent_close": [Vector2(2, 6), Vector2(1, 2)],
	"flame": [Vector2(-3, 3), Vector2(-4, 3)],
}

@export var flamer: AnimatedSprite2D
@export var flame: AnimatedSprite2D
@export var flamer_levels: Array[SpriteFrames] = []
@export var auto_aim := true            ## the flamethrower follows the rat; off: set aim_point yourself
@export var flame_reach := 220.0        ## how far the flame burns, for in_flame()
@export var shockwave: SpriteFrames = preload("res://assets/textures/enemies/effects/frames/shockwave.tres")
@export var cracks: Texture2D = preload("res://assets/textures/enemies/effects/ground_cracks.png")

var aim_point := Vector2.ZERO           # global point the flamethrower aims at
var burning := false
var _flamer_rest := Vector2.ZERO


func _ready() -> void:
	super()
	if not flamer_levels.is_empty():
		flamer.sprite_frames = flamer_levels[0]
	flamer.play(&"idle")
	_flamer_rest = flamer.position
	flame.hide()
	flame.animation_finished.connect(_on_flame_finished)


func _process(delta: float) -> void:
	super(delta)
	if dead or unit == null:
		return
	var moves: Array = MOUNT_MOVES.get(String(body.animation), [])
	flamer.position = _flamer_rest + (moves[body.frame] if body.frame < moves.size() else Vector2.ZERO)
	if auto_aim and is_instance_valid(unit.player):
		aim_point = unit.player.global_position
	aim_at(aim_point)


func aim_at(point: Vector2) -> void:
	var local := view.to_local(point) - flamer.position
	flamer.rotation = clampf(local.angle(), -0.35, 0.7)


## Braces itself and burns until flame_off() (or another action).
func flame_on() -> void:
	if dead or burning:
		return
	burning = true
	flamer.play(&"burn")
	flame.show()
	flame.play(&"start")
	play_action(&"flame")


func flame_off() -> void:
	if not burning:
		return
	burning = false
	flamer.play(&"idle")
	flame.play(&"end")
	if action == &"flame":
		stop_action()


## Whether `point` (global) lies inside the flame right now.
func in_flame(point: Vector2) -> bool:
	if not burning:
		return false
	var local := flame.to_local(point)
	return local.x > 0.0 and local.x < flame_reach and absf(local.y) < 10.0 + local.x * 0.2


func _on_flame_finished() -> void:
	if flame.animation == &"start":
		flame.play(&"loop")
	elif flame.animation == &"end":
		flame.hide()


func _action_frame(anim: StringName, frame: int) -> void:
	if anim == &"slam" and frame == HIT_FRAME:
		var at := view.global_position + Vector2(HAMMER_HIT.x * facing, HAMMER_HIT.y)
		effect(shockwave, &"play", at, SHOCKWAVE_ANCHOR)
		decal(cracks, at)
		impact.emit(at)


func _action_stopped(anim: StringName) -> void:
	if anim == &"flame" and burning:
		flame_off()


func _injury_changed(new_level: int) -> void:
	if new_level < flamer_levels.size():
		swap_frames(flamer, flamer_levels[new_level])


func _wreck_built(_wreck: Node2D, wreck_view: Node2D) -> void:
	flame.hide()
	drop(flamer, wreck_view, 0.0)
