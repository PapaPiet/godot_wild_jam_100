class_name HealthBar
extends TextureProgressBar

func _ready() -> void:
	pass

func add_health(value: int) -> void:
	var new_value = self.value+value
	self.value = new_value
	
func reduce_health(value: int) -> void:
	var new_value = self.value-value
	self.value = new_value
	
func add_max_health(value: int):
	var new_value = self.max_value+value
	self.max_value = new_value
	
func reduce_max_health(value: int):
	var new_value = self.max_value-value
	self.max_value = new_value

func set_health(value: int) -> void:
	self.max_value = value
	
func set_max_health(value: int) -> void:
	self.value = value
