extends CanvasLayer

@onready var player: Entity = get_tree().get_first_node_in_group("player")

@onready var try_again_button: Button = $DeathScreenControl/PanelContainer/MarginContainer/VBoxContainer/TryAgain
@onready var menu_button: Button = $DeathScreenControl/PanelContainer/MarginContainer/VBoxContainer/Menu

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	try_again_button.pressed.connect(_try_again_pressed)
	menu_button.pressed.connect(_menu_pressed)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#hide/show dealth screen
	if "health" in get_tree().get_first_node_in_group("player"):
		try_again_button.hide()
		menu_button.hide()
		self.hide()
	else:
		menu_button.show()
		try_again_button.show()
		self.show()

func _try_again_pressed() -> void:
		print("try again - Funktion noch einfügen")
	
func _menu_pressed() -> void:
		print("menu - Funktion noch einfügen")
