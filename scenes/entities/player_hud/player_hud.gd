class_name PlayerHud
extends CanvasLayer

@onready var player: Entity = get_parent()
@onready var health_bar: TextureProgressBar = $HealthBar

func test() -> void:
	
