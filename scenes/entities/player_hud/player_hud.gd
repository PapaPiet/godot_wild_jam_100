class_name PlayerHud
extends CanvasLayer

#@onready var player: Entity = get_tree().get_first_node_in_group("player")

func _ready() -> void:
	self.process_mode = Node.PROCESS_MODE_ALWAYS
