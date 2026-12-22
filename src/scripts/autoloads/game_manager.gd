extends Node

var game_running: bool = true

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
