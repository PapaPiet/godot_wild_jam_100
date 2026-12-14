extends Node
# Spawns Node so we can use were to Spawn them
@export var spawns: Node2D
# Takes the light_unit  
@export var enemies: Array[PackedScene] = [preload("res://scenes/entities/enemy/light_unit/light_unit.tscn")]
# Timer node under waves_manager so we can pause between the waves
@onready var timer: Timer = $Timer

# wave number and how many enemies are left
var wave := 0
var enemies_left := 0


func _ready() -> void:
	timer.one_shot = true # Timer only runs one time at the start
	timer.timeout.connect(next_wave) # When the pause is over it will start the next wave
	next_wave.call_deferred() # Start the wave 1 after the end frame
	
func spawn_enemy() -> void:
	var enemy: Node2D = enemies.pick_random().instantiate() # Picks random enemy from the enemies list
	var position: Node2D = spawns.get_children().pick_random() # Picks a random Spawn from all Markers so far
	get_parent().add_child(enemy) # Adds the enemy to the mains scene lol
	enemy.global_position = position.global_position # Sets enemy to the spawn location wow
	print("Spawned Enemy") # Just a dumb test if it spawns all enemies
	
func next_wave() -> void: 
	wave += 1 # Wave + 1 Math
	enemies_left = 4 # enemies that spawn are 4 because we only have 4 markers so
	# Issue enemies can spawn in the same marker even if there is already an enemy fuck Piet for that
	print("Wave", wave) # just prints at what fucking wave we on
	
	for i in enemies_left: # just spawns all the enemies that are in enemies_left
		spawn_enemy() 
