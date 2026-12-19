extends CanvasLayer

@onready var try_again_button: Button = $DeathScreenControl/PanelContainer/MarginContainer/VBoxContainer/TryAgain
@onready var menu_button: Button = $DeathScreenControl/PanelContainer/MarginContainer/VBoxContainer/Menu

@onready var main_menu: CanvasLayer = $"../MainMenu"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.process_mode = Node.PROCESS_MODE_ALWAYS
	try_again_button.pressed.connect(_try_again_pressed)
	menu_button.pressed.connect(main_menu._to_menu)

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
		get_tree().paused = true

func _try_again_pressed() -> void:
	print("try again - Funktion noch einfügen")
