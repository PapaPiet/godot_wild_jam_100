extends Node

# Enum changes the list into numbers 0, 1, 2
enum window_mode {Windowed,Borderless,Fullscreen}

# set the default window mode to windowed 
var current_window_mode: window_mode = window_mode.Windowed

# Set the window to windowed mode (on start)
func _ready() -> void:
	set_window_mode(window_mode.Windowed)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_toggle_fullscreen"):
		change_window_mode()

# match is basically the same as a switch statement, it checks the value of window_mode and executes the corresponding code block
func set_window_mode(mode: window_mode) -> void:
	current_window_mode = mode
	match mode:
		window_mode.Windowed:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			print("Windowed")
		window_mode.Borderless:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
			print("Borderless")
		window_mode.Fullscreen:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
			print("Fullscreen")

# changes the window mode in a cycle (Windowed -> Borderless -> Fullscreen -> Windowed)
func change_window_mode() -> void:
	var next_mode: int = (current_window_mode + 1) % window_mode.size()
	set_window_mode(next_mode as window_mode)
