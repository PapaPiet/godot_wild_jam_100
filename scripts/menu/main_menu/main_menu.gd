extends CanvasLayer

@onready var play_button: Button =  $Control/PanelContainer/MarginContainer/VBoxContainer/Play
@onready var settings_button: Button = $Control/PanelContainer/MarginContainer/VBoxContainer/Settings
@onready var desktop_button: Button = $Control/PanelContainer/MarginContainer/VBoxContainer/BackToDesktop

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.process_mode = Node.PROCESS_MODE_ALWAYS
	play_button.pressed.connect(_start_game)
	#settings_button.pressed.connect()
	desktop_button.pressed.connect(get_tree().quit)
	self.visible = true

func _toggle_main_menu_show() -> void:
	self.visible = not self.visible

func _to_menu() -> void:
	_toggle_main_menu_show()
	get_tree().paused = true
	get_tree().reload_current_scene()

func _start_game() -> void:
	get_tree().paused = false
	_toggle_main_menu_show()
