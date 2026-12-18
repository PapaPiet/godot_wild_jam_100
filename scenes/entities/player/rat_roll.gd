class_name RatRoll
extends Node
# Dodge roll of the rat. Hides the normal rig, shows the roll sheet, moves the body.

signal started
signal finished

const PICTURES := 8
const TIMES: Array[float] = [0.05, 0.05, 0.055, 0.055, 0.055, 0.055, 0.06, 0.07] # 0.45 s

@export var body: CharacterBody2D
## Everything that is normally visible of the rat (hidden while rolling)
@export var rig: Array[CanvasItem]
## The roll: Hframes 8, Vframes 2 (row 1 right, row 2 left), hidden
@export var sprite: Sprite2D
## rat_roll, rat_roll_hurt, rat_roll_badly_hurt
@export var sheets: Array[Texture2D]
@export var dust: Texture2D
## From the body's origin to the ground under the feet
@export var ground := Vector2(0, 64)
@export var distance := 170.0 # px sideways
## 1: up and down as far as sideways (like walking), 0.5: half (2:1 view)
@export var vertical_scale := 1.0
@export var cooldown := 0.6 # pause after the roll

var rolling := false
var invulnerable := false # pictures 2 to 6: the rat takes no damage
var _ready_again := 0.0
var _time := 0.0
var _direction := Vector2.RIGHT
var _looks_right := true

func can_roll() -> bool:
	return not rolling and _ready_again <= 0.0

# direction: where the rat moves (zero: where it looks); injury: 0 normal, 1 hurt, 2 badly hurt
func start(direction: Vector2, looks_right: bool, injury := 0) -> bool:
	if not can_roll():
		return false
	if direction.is_zero_approx():
		direction = Vector2.RIGHT if looks_right else Vector2.LEFT
	_direction = direction.normalized()
	_looks_right = looks_right if absf(_direction.x) < 0.1 else _direction.x > 0.0
	_time = 0.0
	rolling = true
	sprite.texture = sheets[clampi(injury, 0, sheets.size() - 1)]
	_show_picture(0)
	for part in rig:
		part.hide()
	sprite.show()
	_puff()
	started.emit()
	return true

func _physics_process(delta: float) -> void:
	_ready_again = maxf(_ready_again - delta, 0.0)
	if not rolling:
		return
	_time += delta
	var picture := 0
	var end := TIMES[0]
	while _time >= end and picture < PICTURES:
		picture += 1
		if picture < PICTURES:
			end += TIMES[picture]
	if picture >= PICTURES:
		_stop()
		return
	if picture == 5 and sprite.frame % PICTURES < 5:
		_puff() # back hits the ground
	_show_picture(picture)
	invulnerable = picture >= 1 and picture <= 5
	# fast start, slower while getting up; the mean of the curve is 1
	var part := _time / 0.45
	var speed := distance / 0.45 * lerpf(1.5, 0.5, part)
	body.velocity = _direction * Vector2(1.0, vertical_scale) * speed
	body.move_and_slide()

func _stop() -> void:
	rolling = false
	invulnerable = false
	_ready_again = cooldown
	body.velocity = Vector2.ZERO
	sprite.hide()
	for part in rig:
		part.show()
	finished.emit()

func _show_picture(i: int) -> void:
	sprite.frame = i + (0 if _looks_right else PICTURES)

func _puff() -> void:
	if dust == null or body.get_parent() == null:
		return
	var s := Sprite2D.new()
	s.texture = dust
	s.hframes = 10
	s.centered = false
	s.offset = Vector2(-56, -44)
	s.position = (body.position + ground).round() + Vector2.DOWN
	body.get_parent().add_child(s)
	var t := s.create_tween()
	t.tween_property(s, "frame", 9, 0.45)
	t.tween_callback(s.queue_free)
