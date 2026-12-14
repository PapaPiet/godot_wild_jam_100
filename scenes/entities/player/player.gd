extends Entity

# inherited from Entity.parts
@onready var head: AnimatedSprite2D = parts[parts.find("head")]
@onready var torso: AnimatedSprite2D = parts[parts.find("torso")]
@onready var tail: AnimatedSprite2D = parts[parts.find("tail")]
@onready var weapon_front: AnimatedSprite2D = parts[parts.find("weapon_front")]
@onready var weapon_back: AnimatedSprite2D = parts[parts.find("weapon_back")]
@onready var legs: AnimatedSprite2D = parts[parts.find("legs")]

#player specific
@onready var upper: Node2D = $body/upper
@onready var aim: Node = $aim
@onready var blink_timer: Timer = $blink_timer


const BOB := {
	"idle": [0, 0, 1, 1],
	"walk": [0, 1, 0, -1, 0, 1, 0, -1]
}

var facing := "right"
var current_anim := ""
var base_x := {} # x-pos for every part
var base_offset_x := {} # offset-x for every part

func _ready() -> void:
	for p in parts:
		base_x[p] = p.position.x
		base_offset_x[p] = p.offset.x
	blink_timer.timeout.connect(_blink)
	head.animation_finished.connect(_on_head_finished)
	#blink_timer.start(randf_range(2.0, 5.0))
	#head.sprite_frames.set_animation_loop("blink_right", false)
	#head.sprite_frames.set_animation_loop("blink_left", false)
	#legs.frame_changed.connect(_on_legs_frame_changed)
	#aim.facing_changed.connect(_on_facing_changed)
	
func _physics_process(delta: float) -> void:
	# movement func from Entity
	var input: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	move(input) # inherited from Entity
	
	# animation
	var state := "walk" if velocity.length() > 1.0 else "idle"
	_play_all(state + "_" + facing)

func _play_all(anim: String) -> void:
	if anim == current_anim:
		return
	current_anim = anim
	for p in parts:
		if p == head and head.animation.begins_with("blink"):
			continue # dont interrupt blink
		p.play(anim) # everything starts at frame 0 (sync)

func _mirror_parts() -> void:
	var _sign := 1.0 if facing == "right" else -1.0
	for p in parts:
		p.position.x = base_x[p] * _sign
		p.offset.x = base_offset_x[p] * _sign

func _blink() -> void:
	head.play("blink_" + facing)

func _on_head_finished() -> void:
	if head.animation.begins_with("blink"):
		head.play(current_anim)
		head.set_frame_and_progress(legs.frame, legs.frame_progress)
		blink_timer.start(randf_range(2.0, 5.0))

func _on_legs_frame_changed() -> void:
	var state := legs.animation.get_slice("_", 0)  # "idle_right" gives "idle"
	if BOB.has(state):
		upper.position.y = BOB[state][legs.frame]

func _on_facing_changed(new_facing: String) -> void:
	facing = new_facing
	_mirror_parts()
