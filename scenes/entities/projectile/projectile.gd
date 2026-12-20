extends Area2D

var direction: Vector2
@export var speed: float
@export var damage: float

var shooter: Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	position += direction * speed * delta


func _on_timer_timeout() -> void:
	queue_free()


func _on_body_entered(body: Node2D) -> void:
	if (body != shooter and body is Entity):
		body.reduce_health(damage)
		queue_free()
	queue_free()
