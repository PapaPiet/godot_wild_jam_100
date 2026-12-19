class_name EnemyAnimation
extends Node
## Visual side of an enemy: plays the animations, turns the figure, swaps the damage pictures and shows the
## death. It holds no behaviour: the enemy script decides what happens and calls the methods below.
## Without any call the enemy still looks alive: it faces the rat, plays idle or walk from its velocity,
## shows the damage from health / max_health and leaves a wreck when it dies.
##
## All pictures are drawn facing right. The node `view` sits on the ground point (GROUND below the root,
## like the rat's feet) and is mirrored with scale.x = -1, so weapons, muzzles and effects under it turn too.
##
## For the enemy script:
##   update_animation(&"run")          loop an animation (idle, walk, run, ...); turns auto_move off
##   await play_action(&"slam")        play an animation once and wait for its end; loops run until stop_action()
##   play_action(&"crouch", true)      the same, but the last picture stays until the next action or stop_action()
##   stop_action()                     back to the looped animation
##   face_point(pos) / face(-1.0)      turn towards a point or a side (only with auto_face = NONE)
##   set_injury(0 .. 2)                damage pictures (only with auto_injury off)
## Signals of Enemy it reacts to on its own: `shot` plays the gun, `died` leaves the wreck.

signal action_finished(action: StringName)
signal _action_ended(id: int)

enum Face { PLAYER, VELOCITY, NONE }

const GROUND := Vector2(0, 64)          # ground point below the root, the same as the rat's feet

@export var view: Node2D
@export var body: AnimatedSprite2D
## Body pictures in the order whole, hurt, badly hurt.
@export var levels: Array[SpriteFrames] = []
@export var idle_anim := &"idle"
@export var walk_anim := &"walk"
@export var run_anim := &""             ## auto_move runs above run_above px/s (empty: never)
@export var run_above := 150.0

@export_group("Auto")
@export var auto_face := Face.PLAYER
@export var auto_move := true           ## idle / walk from the velocity while no action plays
@export var auto_injury := true         ## damage pictures follow health / max_health
@export var hurt_below := 0.66
@export var badly_hurt_below := 0.33
@export var moving_above := 8.0         ## px/s from which the enemy counts as moving
## Animation -> ground speed (px/s) its steps fit; the playback follows the real speed.
@export var step_speeds: Dictionary[StringName, float] = {}

@export_group("Death")
@export var wreck_time := 8.0           ## seconds the wreck lies there before it fades out
@export var death_anim := &"death"

var unit: Enemy
var level := 0
var state := &"idle"
var action := &""
var facing := 1.0                       # 1 = right, -1 = left
var dead := false
var _action_id := 0
var _hold := false


func _ready() -> void:
	unit = get_parent() as Enemy
	state = idle_anim
	if not levels.is_empty():
		body.sprite_frames = levels[0]
	body.animation_finished.connect(_on_body_finished)
	body.frame_changed.connect(_on_body_frame)
	if unit:
		unit.shot.connect(_on_shot)
		unit.died.connect(_on_died)
	_play(state)


func _process(_delta: float) -> void:
	if dead or unit == null:
		return
	if auto_injury and unit.max_health > 0.0:
		set_injury(injury_for(unit.health / unit.max_health))
	match auto_face:
		Face.PLAYER:
			if is_instance_valid(unit.player):
				face_point(unit.player.global_position)
		Face.VELOCITY:
			face(unit.velocity.x)
	if auto_move and action.is_empty():
		var v := unit.velocity.length()
		if not run_anim.is_empty() and v > run_above:
			_set_state(run_anim)
		else:
			_set_state(walk_anim if v > moving_above else idle_anim)
	_step_speed()


# --- animations ---------------------------------------------------------------------------------------

## Loops `anim` (idle, walk, run, ...). Called by the enemy script, it takes over: auto_move goes off.
func update_animation(anim: StringName) -> void:
	auto_move = false
	_set_state(anim)


## Plays `anim` once and returns at its end (await it). With `hold` the last picture stays.
func play_action(anim: StringName, hold := false) -> void:
	if dead or not body.sprite_frames.has_animation(anim):
		return
	_end_action()
	_action_id += 1
	var id := _action_id
	action = anim
	_hold = hold
	body.speed_scale = 1.0
	body.play(anim)
	_action_started(anim)
	var ended := -1
	while ended != id:
		ended = await _action_ended


func stop_action() -> void:
	if action.is_empty():
		return
	_end_action()
	_play(state)


func is_acting() -> bool:
	return not action.is_empty()


func _set_state(anim: StringName) -> void:
	state = anim
	if action.is_empty() and body.animation != _resolve(anim):
		_play(anim)


func _play(anim: StringName) -> void:
	body.play(_resolve(anim))


## Falls back to idle when the body has no such animation (the drone only hovers).
func _resolve(anim: StringName) -> StringName:
	if body.sprite_frames and body.sprite_frames.has_animation(anim):
		return anim
	return idle_anim


func _end_action() -> void:
	if action.is_empty():
		return
	var old := action
	action = &""
	_hold = false
	_action_stopped(old)
	_action_ended.emit(_action_id)


func _on_body_finished() -> void:
	if action.is_empty() or body.animation != action:
		return
	var done := action
	if not _hold:
		action = &""
		_action_stopped(done)
		_play(state)
	# last, because whoever awaited play_action() continues right here and may start the next action
	_action_ended.emit(_action_id)
	action_finished.emit(done)


func _on_body_frame() -> void:
	if not action.is_empty() and body.animation == action:
		_action_frame(action, body.frame)


func _step_speed() -> void:
	if not action.is_empty():
		return
	var step: float = step_speeds.get(body.animation, 0.0)
	body.speed_scale = clampf(unit.velocity.length() / step, 0.4, 3.0) if step > 0.0 else 1.0


## For the enemies: an action starts, reaches a new picture, ends or is cut off.
func _action_started(_anim: StringName) -> void:
	pass


func _action_frame(_anim: StringName, _frame: int) -> void:
	pass


func _action_stopped(_anim: StringName) -> void:
	pass


# --- facing -------------------------------------------------------------------------------------------

func face(direction_x: float) -> void:
	if absf(direction_x) < 0.01:
		return
	var side := signf(direction_x)
	if side == facing:
		return
	facing = side
	view.scale.x = side
	if unit:
		unit.facing = "right" if side > 0.0 else "left"
	_facing_changed()


func face_point(point: Vector2) -> void:
	var dx := point.x - unit.global_position.x
	if absf(dx) > 4.0:           # no flicker while the rat is straight above or below
		face(dx)


func _facing_changed() -> void:
	pass


# --- damage -------------------------------------------------------------------------------------------

func injury_for(share: float) -> int:
	if share < badly_hurt_below:
		return 2
	if share < hurt_below:
		return 1
	return 0


## 0 = whole, 1 = hurt, 2 = badly hurt. Keeps the running animation and its picture.
func set_injury(new_level: int) -> void:
	if levels.is_empty():
		return
	new_level = clampi(new_level, 0, levels.size() - 1)
	if new_level == level:
		return
	level = new_level
	swap_frames(body, levels[level])
	_injury_changed(level)


func _injury_changed(_new_level: int) -> void:
	pass


static func swap_frames(sprite: AnimatedSprite2D, frames: SpriteFrames) -> void:
	var anim := sprite.animation
	var frame := sprite.frame
	var progress := sprite.frame_progress
	var playing := sprite.is_playing()
	sprite.sprite_frames = frames
	if frames.has_animation(anim):
		sprite.animation = anim
		sprite.set_frame_and_progress(frame, progress)
		if playing:
			sprite.play(anim)


# --- shots and death ----------------------------------------------------------------------------------

func _on_shot(_direction: Vector2) -> void:
	pass


func _on_died() -> void:
	if dead:
		return
	dead = true
	_end_action()
	var parent := unit.get_parent()
	if parent == null or not parent.is_inside_tree():
		return
	_leave_wreck(parent)


## Default wreck: the death animation of the badly hurt level, then it lies there and fades out.
func _leave_wreck(parent: Node) -> Node2D:
	var wreck := Node2D.new()
	wreck.name = unit.name + "_wreck"
	parent.add_child(wreck)
	wreck.global_position = unit.global_position
	var wreck_view := Node2D.new()
	wreck_view.position = view.position
	wreck_view.scale = view.scale
	wreck.add_child(wreck_view)
	for child in view.get_children():
		if child is Sprite2D and child.name == &"shadow":
			wreck_view.add_child(child.duplicate())
	var corpse := AnimatedSprite2D.new()
	corpse.sprite_frames = levels[levels.size() - 1] if not levels.is_empty() else body.sprite_frames
	corpse.centered = body.centered
	corpse.offset = body.offset
	corpse.position = body.position
	wreck_view.add_child(corpse)
	var length := 0.0
	if corpse.sprite_frames.has_animation(death_anim):
		corpse.play(death_anim)
		length = animation_length(corpse.sprite_frames, death_anim)
	else:
		corpse.play(body.animation)
		corpse.modulate = Color(0.5, 0.5, 0.5)
	_wreck_built(wreck, wreck_view)
	fade_out(wreck, length + wreck_time)
	return wreck


## For the enemies: put dropped weapons and other parts into the wreck.
func _wreck_built(_wreck: Node2D, _wreck_view: Node2D) -> void:
	pass


# --- helpers ------------------------------------------------------------------------------------------

static func animation_length(frames: SpriteFrames, anim: StringName) -> float:
	var total := 0.0
	for i in frames.get_frame_count(anim):
		total += frames.get_frame_duration(anim, i)
	return total / maxf(frames.get_animation_speed(anim), 0.001)


## Waits `seconds`, fades `node` out in one second and frees it.
static func fade_out(node: CanvasItem, seconds: float) -> void:
	var t := node.create_tween()
	t.tween_interval(seconds)
	t.tween_property(node, "modulate:a", 0.0, 1.0)
	t.tween_callback(node.queue_free)


## A one-shot effect (SpriteFrames, animation `anim`): the pixel `anchor` of its picture lands on `at`.
## It frees itself at its end.
func effect(frames: SpriteFrames, anim: StringName, at: Vector2, anchor: Vector2, parent: Node = null) -> AnimatedSprite2D:
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = frames
	sprite.centered = false
	sprite.offset = -anchor
	if parent == null:
		parent = unit.get_parent()
	parent.add_child(sprite)
	sprite.global_position = at
	sprite.play(anim)
	sprite.animation_finished.connect(sprite.queue_free)
	return sprite


## A picture that lies on the ground under everything and fades out.
func decal(texture: Texture2D, at: Vector2, seconds := 6.0) -> void:
	var s := Sprite2D.new()
	s.texture = texture
	s.z_index = -1
	unit.get_parent().add_child(s)
	s.global_position = at
	fade_out(s, seconds)


## A weapon or shield (a direct child of `view`) comes off: a copy drops to the ground in front of the
## figure and the part is hidden. `into` is a mirrored holder on the ground point, like the wreck's view;
## without it the copy lies next to the enemy and fades out after `fade_after` seconds. `lie` turns it
## over on the way (PI / 2: falls forward flat).
func drop(part: Node2D, into: Node2D = null, fade_after := 6.0, lie := 0.0) -> void:
	if not part.visible:
		return
	var copy := Sprite2D.new()
	if part is AnimatedSprite2D:
		var a := part as AnimatedSprite2D
		copy.texture = a.sprite_frames.get_frame_texture(a.animation, a.frame)
		copy.centered = a.centered
		copy.offset = a.offset
	else:
		var s := part as Sprite2D
		copy.texture = s.texture
		copy.centered = s.centered
		copy.offset = s.offset
	copy.position = part.position
	copy.rotation = part.rotation
	var holder := into
	if holder == null:
		holder = Node2D.new()
		unit.get_parent().add_child(holder)
		holder.global_position = view.global_position
		holder.scale.x = facing
		if fade_after > 0.0:
			fade_out(holder, fade_after + 0.45)
	holder.add_child(copy)
	part.hide()
	# it comes to rest with its lowest opaque pixel on the ground
	var turn := lie + randf_range(-0.12, 0.12)
	var used := copy.texture.get_image().get_used_rect()
	var top_left := copy.offset - (copy.texture.get_size() / 2.0 if copy.centered else Vector2.ZERO) + Vector2(used.position)
	var lowest := -INF
	for corner in [top_left, top_left + Vector2(used.size.x, 0), top_left + Vector2(0, used.size.y), top_left + Vector2(used.size)]:
		lowest = maxf(lowest, (corner as Vector2).rotated(turn).y)
	var rest := Vector2(copy.position.x + randf_range(18.0, 34.0), -lowest + randf_range(-1.0, 4.0))
	var t := copy.create_tween().set_parallel()
	t.tween_property(copy, "position", rest, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(copy, "rotation", turn, 0.45)
