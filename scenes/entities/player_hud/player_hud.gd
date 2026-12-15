class_name PlayerHud
extends HealthBar

@onready var player: Entity = get_parent()
@onready var health_bar: CanvasLayer = $HealthBar
