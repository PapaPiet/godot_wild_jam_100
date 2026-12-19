extends CanvasLayer

@onready var resume_button: Button = $Control/PanelContainer/MarginContainer/VBoxContainer/Resume
@onready var menu_button: Button = $Control/PanelContainer/MarginContainer/VBoxContainer/Menu
@onready var main_menu: CanvasLayer = $"../MainMenu"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	resume_button.pressed.connect(_resume_game)
	menu_button.pressed.connect(main_menu._to_menu)
	self.visible = false
	self.process_mode = Node.PROCESS_MODE_ALWAYS

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("ui_cancel"):
		_toggle_pause()
		self.visible = not self.visible

func _toggle_pause() -> void:
	get_tree().paused = not get_tree().paused

func _pause_game() -> void:
	get_tree().paused = true
	self.visible = not self.visible

func _resume_game() -> void:
	get_tree().paused = false
	self.visible = not self.visible
