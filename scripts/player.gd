extends CharacterBody2D

var speed = 100.0
var sprint_factor = 2.2

func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")

	var current_speed = speed
	if Input.is_action_pressed("ui_sprint"):
		current_speed = speed * sprint_factor

	velocity = direction * current_speed

	move_and_slide()
	
