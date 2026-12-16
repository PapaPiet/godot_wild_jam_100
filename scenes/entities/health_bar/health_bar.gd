class_name HealthBar
extends TextureProgressBar

func _ready() -> void:
	pass
	
func _process(delta: float) -> void:
	self.value = get_tree().get_first_node_in_group("player").health
