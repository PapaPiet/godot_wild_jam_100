class_name DroneCrash
extends Node2D

signal exploded(at: Vector2)            ## the hull hits the ground: for damage, camera shake and sound

const MOUNT := Vector2(0, 29)           # gun mount, from the hull centre
const IMPACT_HEIGHT := 30.0             # hull centre above the ground when it hits
const BLAST_MS: Array[int] = [40, 50, 60, 70, 80, 90, 100, 110, 120, 130, 140]

@export var smoke_texture: Texture2D    ## drone_smoke.png, 6 pictures
@export var parts_texture: Texture2D    ## drone_parts.png, 6 single parts
@export var gravity := 620.0
@export var stall_time := 0.55          ## shakes in the air before it drops
@export var spin := 5.0                 ## how fast it tumbles at the end
@export var smoulder_time := 6.0        ## seconds the wreck keeps glowing and smoking
@export var remove_after := 12.0        ## seconds after the blast until the wreck fades out (0 = stays)

var _time := 0.0
var _height := 90.0
var _fall_speed := 0.0
var _drift := 0.0
var _spin_speed := 0.0
var _side := 1.0                        # 1 = the drone looks right, -1 = left
var _next_puff := 0.0
var _hit_time := -1.0
var _puffs: Array[Dictionary] = []
var _parts: Array[Dictionary] = []

@onready var shadow: Sprite2D = $shadow
@onready var wreck: Sprite2D = $wreck
@onready var wreck_glow: Sprite2D = $wreck/glow
@onready var body: Node2D = $body
@onready var hull: Sprite2D = $body/hull
@onready var glow: Sprite2D = $body/glow
@onready var gun: Sprite2D = $gun
@onready var fire: Sprite2D = $fire
@onready var explosion: Sprite2D = $explosion


## Call after add_child; the values come from the living drone.
func start(height: float, velocity_x: float, looks_left: bool, gun_rotation: float) -> void:
	_height = height
	_drift = clampf(velocity_x, -120.0, 120.0)
	_side = -1.0 if looks_left else 1.0
	for sprite: Sprite2D in [hull, glow, gun, wreck, wreck_glow]:
		sprite.flip_h = looks_left
	gun.rotation = gun_rotation
	body.position.y = -_height
	_place_gun()
	fire.position = body.position + Vector2(_side * -2.0, -18.0)


func _physics_process(delta: float) -> void:
	_time += delta
	if _hit_time < 0.0:
		_fall(delta)
	else:
		_burn_out(delta)
	_move_puffs(delta)
	_move_parts(delta)


func _fall(delta: float) -> void:
	var shake := 0.0
	if _time < stall_time:
		# the engine stutters: it shakes, sags a little and starts to lean
		shake = sin(_time * 55.0) * 1.5
		_fall_speed = 25.0
		_spin_speed = lerpf(_spin_speed, 0.5, 4.0 * delta)
	else:
		_fall_speed += gravity * delta
		_spin_speed = lerpf(_spin_speed, spin, 3.0 * delta)
		_drift = lerpf(_drift, _side * 70.0, 2.0 * delta)
	_height -= _fall_speed * delta
	position.x += _drift * delta
	body.position = Vector2(shake, -_height)
	body.rotation += _side * _spin_speed * delta
	hull.frame = int(_time / 0.05) % 4
	glow.visible = randf() < 0.45       # the eye flickers out
	gun.rotation = lerp_angle(gun.rotation, _side * -0.5 + sin(_time * 14.0) * 0.25, 6.0 * delta)
	_place_gun()
	# the flame always burns upwards, whichever way the hull turns
	fire.position = body.position + Vector2(_side * -2.0, -18.0)
	fire.frame = int(_time / 0.09) % 4
	_next_puff -= delta
	if _next_puff <= 0.0:
		_next_puff = 0.055
		_add_puff(body.position + Vector2(randf_range(-9, 9), -20), Vector2(randf_range(-10, 10), -28))
	if _height <= IMPACT_HEIGHT:
		_explode()


func _place_gun() -> void:
	gun.position = body.position + MOUNT.rotated(body.rotation)


func _explode() -> void:
	_hit_time = _time
	body.hide()
	gun.hide()
	fire.hide()
	explosion.position = Vector2(0, -44)
	explosion.show()
	_next_puff = 1.1
	for i in 6:
		var part := Sprite2D.new()
		part.texture = parts_texture
		part.hframes = 6
		part.frame = i
		add_child(part)
		move_child(part, explosion.get_index())
		var way := (i - 2.5) / 2.5      # fans out to both sides
		_parts.append({
			"node": part, "x": way * 10.0, "h": 30.0, "y": randf_range(-4.0, 9.0),
			"vx": way * randf_range(90.0, 150.0), "vh": randf_range(190.0, 330.0),
			"spin": randf_range(6.0, 14.0) * signf(way),
		})
	exploded.emit(global_position)
	if remove_after > 0.0:
		var t := create_tween()
		t.tween_interval(remove_after)
		t.tween_property(self, "modulate:a", 0.0, 1.0)
		t.tween_callback(queue_free)


func _burn_out(delta: float) -> void:
	var t := _time - _hit_time
	var picture := 0
	var end := BLAST_MS[0] / 1000.0
	while picture < BLAST_MS.size() - 1 and t >= end:
		picture += 1
		end += BLAST_MS[picture] / 1000.0
	explosion.frame = picture
	explosion.visible = t < end
	# the wreck appears hidden behind the fireball
	wreck.visible = picture >= 3
	shadow.visible = not wreck.visible
	var cooling := clampf(1.0 - t / smoulder_time, 0.0, 1.0)
	wreck_glow.modulate.a = cooling * (0.65 + 0.35 * sin(_time * 5.0))
	_next_puff -= delta
	if _next_puff <= 0.0 and cooling > 0.0:
		_next_puff = lerpf(0.9, 0.22, cooling)
		_add_puff(Vector2(_side * randf_range(-16, 0), -56), Vector2(randf_range(2, 12), -26))


func _add_puff(at: Vector2, speed: Vector2) -> void:
	var puff := Sprite2D.new()
	puff.texture = smoke_texture
	puff.hframes = 6
	puff.flip_h = randf() < 0.5
	puff.rotation = (randi() % 4) * PI / 2.0
	puff.position = at
	add_child(puff)
	move_child(puff, body.get_index())
	_puffs.append({"node": puff, "age": 0.0, "speed": speed, "at": global_position + at})


func _move_puffs(delta: float) -> void:
	for puff in _puffs.duplicate():
		puff.age += delta
		puff.at += puff.speed * delta
		var node: Sprite2D = puff.node
		if puff.age >= 0.9:
			node.queue_free()
			_puffs.erase(puff)
			continue
		node.frame = int(puff.age / 0.15)
		node.global_position = puff.at.round()   # stays where it was, the drone falls away from it


func _move_parts(delta: float) -> void:
	for part in _parts:
		var node: Sprite2D = part.node
		if part.vh == 0.0 and part.h == 0.0:
			continue
		part.vh -= gravity * delta
		part.x += part.vx * delta
		part.h += part.vh * delta
		node.rotation += part.spin * delta
		if part.h <= 0.0:
			part.h = 0.0
			part.vx *= 0.45
			part.spin *= 0.4
			# bounces once or twice, then lies still
			part.vh = -part.vh * 0.32 if part.vh < -70.0 else 0.0
		node.position = Vector2(part.x, part.y - part.h - 5.0).round()
