class_name HealthBar
extends TextureProgressBar

func set_current_value(damageValue: float) -> void:
	print("old: %f" % [self.value])
	var value = (self.value)
	print("new: %f" % [self.value])
