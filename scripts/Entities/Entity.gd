@abstract class_name Entity
extends CharacterBody2D

# Base variables für Entitis
@export var entity_name: String
@export var description: String
@export var health: float = 100
@export var max_health: float = 100
@export var speed: int = 100
@export var facing: String = "right"
@export var current_anim: String
@export var boni: Array[String]
@export var parts: Dictionary [String, AnimatedSprite2D]
@export var base_x: Dictionary
@export var base_offset_x: Dictionary

func move(input: Vector2):
	# move needs velocity * speed to move the 2D Object. 
	# Example 2D velocity = (0.0, 0.0) movement with WASD W = (0.0, -1.0) A = (-1.0, 0.0) S = (0.0, 1.0) D = (1.0, 0.0)
	# function move_and_slide() automaticly takes velocity and moves the CharecterBody2D according to the velocity vector
	velocity = input * speed # Velocity type Vector2
	move_and_slide()

func die() -> void:
	queue_free()
	
# Mutate base variables
func add_health(value: float):
	self.health += value
	
func reduce_health(value: float):
	self.health -= value
	modulate = Color.RED
	create_tween().tween_property(self, "modulate", Color.WHITE, 0.15)

	if(self.health <= 0):
		self.die()
	
func add_max_health(value: float):
	self.max_health += value
	
func reduce_max_health(value: float):
	self.max_health -= value
	
func increase_speed(value: int):
	self.speed += value
	
func reduce_speed(value: int):
	self.speed -= value	
