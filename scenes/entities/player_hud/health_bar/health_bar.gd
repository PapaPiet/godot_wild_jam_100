class_name HealthBar
extends TextureProgressBar

func _ready() -> void:
	self.process_mode = Node.PROCESS_MODE_ALWAYS

func _process(delta: float) -> void:
	#auto fetch health from player
	var act: float = self.value
	if "max_health" in get_tree().get_first_node_in_group("player"):
		self.max_value = get_tree().get_first_node_in_group("player").max_health
		self.value = act
	if "health" in get_tree().get_first_node_in_group("player"):
		self.value = get_tree().get_first_node_in_group("player").health
		#change color of health bar depending on current value
		if self.value<250:
			self.change_fill_color("red")
		elif self.value<500:
			self.change_fill_color("amber")
		elif self.value<1001:
			self.change_fill_color("green")
		else:
			self.change_fill_color("steel")
	else:
		self.value = 0


	

#change health bar fill color between "steel", "red", "green", "ghost", "amber"
func change_fill_color(color: String) -> void:
	self.set_progress_texture(load("res://assets/textures/healthbar/player_fill_" + color + ".png"))
