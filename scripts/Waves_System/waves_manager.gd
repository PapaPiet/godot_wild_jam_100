extends Node
# Player node so we know where the fuck he is
@export var player: Node2D
# Level node so we can grab the floor tiles
@export var level: Node2D
# Min and max spawn distance around the player lol
@export var min_spawn_radius := 1000.0
@export var max_spawn_radius := 1500.0
# Loads all 4 enemy's
@export var light_unit: PackedScene = preload("res://scenes/entities/enemy/light_unit/light_unit.tscn")
@export var medium_unit: PackedScene = preload("res://scenes/entities/enemy/medium_unit/medium_unit.tscn")
@export var heavy_unit: PackedScene = preload("res://scenes/entities/enemy/heavy_unit/heavy_unit.tscn")
@export var hound_unit: PackedScene = preload("res://scenes/entities/enemy/hound_unit/hound_unit.tscn")
# Timer node under waves_manager so we can pause between the waves
@onready var timer: Timer = $Timer
# Control for upgrade pop up
@export var upgrade_menu: Control

# wave number and how many enemies are left
var wave := 0
var enemies_left := 0


func _ready() -> void:
	add_to_group("waves_manager") # wavehud need to be able to find wavemanager so there u go
	timer.one_shot = true # Timer only runs one time at the start
	timer.timeout.connect(next_wave) # When the pause is over it will start the next wave
	await get_tree().physics_frame # wait one fucking frame so the walls load first
	next_wave() # Start wave 1

func spawn_enemy() -> void:
	var enemy: Node2D = pick_enemy_for_wave().instantiate() # Picks random enemy from the enemies list
	get_parent().add_child(enemy) # Adds the enemy to the mains scene lol
	enemy.global_position = get_spawn_position() # Sets enemy to a random spot around player wow
	enemy.tree_exited.connect(on_enemy_died) # triggers when rat head ded
	print("Spawned Enemy") # Just a dumb test if it spawns all enemies

func get_spawn_position() -> Vector2:
	var floor_node := level.get_node("floor") # grabs the floor from first_level
	var space := player.get_world_2d().direct_space_state # physics stuff for wall check

	for attempt in 30: # try 30 times before giving the fuck up
		var angle := randf() * TAU # random 360 degree angle math shit
		var dist := randf_range(min_spawn_radius, max_spawn_radius) # random distance in the ring
		var pos := player.global_position + Vector2.RIGHT.rotated(angle) * dist # actual spawn point around player

		if not has_floor_tile(floor_node, pos): # skip if this shit is outside the map
			continue

		var query := PhysicsPointQueryParameters2D.new() # dumb godot physics query
		query.position = pos # where we check
		query.collision_mask = 1 # only check walls and props on layer 1
		if not space.intersect_point(query, 1).is_empty(): # skip if a fucking wall or house is there
			continue

		return pos # found a good spot finally

	return player.global_position # fallback if all 30 tries failed lol

func has_floor_tile(floor_node: Node2D, world_pos: Vector2) -> bool:
	for layer in floor_node.get_children(): # check every floor tilemap layer
		if layer is TileMapLayer:
			var cell : Vector2i = layer.local_to_map(layer.to_local(world_pos)) # convert world pos to isometric tile coords
			if layer.get_cell_source_id(cell) != -1: # -1 means no fucking tile there
				return true
	return false # nothing here, outside the map

func next_wave() -> void:
	wave += 1 # Wave + 1 Math
	# Upgrade every fifth wave (modulo 5 = 0)
	if wave % 5 == 0 and upgrade_menu != null:
		upgrade_menu.show_upgrades()
	enemies_left = 2 + wave # how many enemies spawn this wave
	print("Wave", wave) # just prints at what fucking wave we on

	for i in enemies_left: # just spawns all the enemies that are in enemies_left
		spawn_enemy()

func on_enemy_died() -> void:
	if not is_inside_tree(): # dont crash when closing the game
		return
	enemies_left -= 1 # one less weird rat head alive
	if enemies_left == 0: # wave cleared = start break timer
		print("Wave", wave, "cleared")
		var wait := 15.0 if wave % 5 == 0 else 5.0 # 15s every 5th wave otherwise 5s
		timer.start(wait) # when timer ends it calls next_wave()

func skip_wave() -> void:
	timer.stop() # stops timer
	for enemy in get_tree().get_nodes_in_group("enemy"): # kills every enemy in the group
		if enemy.tree_exited.is_connected(on_enemy_died):
			enemy.tree_exited.disconnect(on_enemy_died) # doesnt trigger on_enemy_died when skipping
		enemy.queue_free()
	next_wave() # next wave 
	
func pick_enemy_for_wave() -> PackedScene:
	var pool: Array[PackedScene] = [light_unit,light_unit,light_unit] # 3 times means they spawn the most in the pool
	if wave >= 2:
		pool.append([hound_unit, hound_unit]) # adds 2 hounds to the pool
		print("Added hounds")
	if wave >= 2:
		pool.append([medium_unit,medium_unit]) # adds 2 medium to the pool
		print("Added Medium")
	if wave >= 5:
		pool.append(heavy_unit) # adds 1 heavy to the pool
		print("Added Heavy")
	return pool.pick_random() # picks random units from the pool

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"): # space to skip wave for testing
		skip_wave()
