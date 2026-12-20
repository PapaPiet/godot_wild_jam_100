extends Node

@onready var until_next_wave: Label = self.get_child(0)
@onready var enemies_left: Label = self.get_child(1)
@onready var wave: Label = self.get_child(2)



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.process_mode = Node.PROCESS_MODE_PAUSABLE


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var wavemanager = get_tree().get_first_node_in_group("waves_manager")
	
	change_wave(str(wavemanager.wave))
	change_enemies_left(str(wavemanager.enemies_left))
	if wavemanager.timer.is_stopped():
		until_next_wave.visible = false # While wave is active its gonee
	else:
		until_next_wave.visible = true
		change_until_next_wave(str(ceili(wavemanager.timer.time_left))+"s") # gets the int number 


#functions to change all three labels in wave display
func change_until_next_wave(value: String) -> void:
	until_next_wave.text = value + " until next Wave"

func change_enemies_left(value: String) -> void:
	enemies_left.text = value + " Enemies left"

func change_wave(value: String) -> void:
	wave.text = "Wave: " + value
