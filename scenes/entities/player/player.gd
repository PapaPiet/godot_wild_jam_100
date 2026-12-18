extends Entity

## Speed factors relative to `speed` (walking). The animations are drawn for walk 65, run 108 and walk_back 50 px/s.
@export var sprint_factor := 1.66
@export var walk_back_factor := 0.77
## While sprinting the rat looks where it runs and holds the rifle down.
@export var shoot_while_sprinting := false
## Injury pictures: below this share of max_health the rat is hurt / badly hurt.
@export_range(0.0, 1.0) var hurt_below := 0.66
@export_range(0.0, 1.0) var badly_hurt_below := 0.33

@onready var aim: Node = $aim
@onready var shoot: Node = $shoot
@onready var roll: RatRoll = $roll
@onready var animation: Entities_animation = $animation
@onready var health_bar: TextureProgressBar = $PlayerHudCanvas/HealthBarCanvas/HealthBarControl/HealthBarContainer/HealthBarCover/HealthBar

var sprinting := false
var injury := 0 # 0 normal, 1 hurt, 2 badly hurt

func _ready() -> void:
	animation.setup(parts)
	health_bar.set_max_health(100)
	aim.facing_changed.connect(animation.on_facing_changed) # waits on changes and changes the sprite
	roll.started.connect(_on_roll_started)
	roll.finished.connect(_on_roll_finished)
	_update_injury()

func _physics_process(_delta: float) -> void:
	# Player input WASD and Arrow Keys
	var input: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if Input.is_action_just_pressed("roll"):
		roll.start(input, aim.facing == "right", injury)
	if roll.rolling:
		return # the roll moves the rat, no walking, aiming or shooting

	sprinting = Input.is_action_pressed("sprint") and not input.is_zero_approx()
	aim.forced_facing = _run_facing(input) if sprinting else ""
	shoot.blocked = sprinting and not shoot_while_sprinting

	var state := "idle"
	var factor := 1.0
	if not input.is_zero_approx():
		if sprinting:
			state = "run"
			factor = sprint_factor
		elif _moves_backwards(input):
			state = "walk_back" # keeps facing the mouse, steps backwards
			factor = walk_back_factor
		else:
			state = "walk"
	move(input * factor) # inherited from Entity
	# Automaticly updates all Animations of the charecter
	animation.update_animation(state)

# sprinting the rat turns where it runs; straight up or down it keeps its side
func _run_facing(input: Vector2) -> String:
	if absf(input.x) < 0.1:
		return aim.facing
	return "right" if input.x > 0.0 else "left"

func _moves_backwards(input: Vector2) -> bool:
	var forward := 1.0 if aim.facing == "right" else -1.0
	return input.x * forward < -0.1

func _on_roll_started() -> void:
	aim.set_physics_process(false)
	shoot.set_physics_process(false)

func _on_roll_finished() -> void:
	aim.set_physics_process(true)
	shoot.set_physics_process(true)

# Health changes also change the injury pictures
func reduce_health(value: float) -> void:
	if roll.invulnerable:
		return
	super(value)
	_update_injury()

func add_health(value: float) -> void:
	super(value)
	_update_injury()

func add_max_health(value: float) -> void:
	super(value)
	_update_injury()

func reduce_max_health(value: float) -> void:
	super(value)
	_update_injury()

func _update_injury() -> void:
	var share := health / maxf(max_health, 1.0)
	injury = 0
	if share < badly_hurt_below:
		injury = 2
	elif share < hurt_below:
		injury = 1
	animation.set_injury(injury)
