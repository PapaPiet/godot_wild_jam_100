@abstract class_name Entity
extends CharacterBody2D

@export var entity_name: String
@export var description: String
@export var health: float = 100
@export var speed: int = 100
@export var facing: String = "right"
@export var current_anim: String
@export var boni: Array[String]
@export var parts: Dictionary [String, AnimatedSprite2D]
@export var base_x: Dictionary
@export var base_offset_x: Dictionary

func move(input: Vector2):
	# move needs velocity * speed to move the 2D Object. 
	# Example 2D velocity = (0.0, 0.0) movement with WASD W = (0.0, -1.0) A = (-1.0, 0.0) S = (1.0, 0.0) D = (1.0, 0.0)
	# function move_and_slide() automaticly takes velocity and moves the CharecterBody2D according to the velocity vector
	velocity = input * speed # Velocity type Vector2
	move_and_slide()

func get_sprite_position():
	# Takes all elements from parts (AnimatedSprite2D) and defines they're position
	for p in parts.values():
		base_x[p] = p.position.x
		base_offset_x[p] = p.offset.x
		
