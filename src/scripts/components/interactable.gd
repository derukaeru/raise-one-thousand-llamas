class_name InteractableComponent extends Area3D
signal interacted

@onready var tooltip_text: String = "interact"

func interact() -> void:
	interacted.emit()
