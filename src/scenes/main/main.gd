extends Node3D

@onready var sun: DirectionalLight3D = $sun
@onready var env: WorldEnvironment = $env

@onready var llama_manager: Node3D = $llama_manager
@onready var objects: Node3D = $objects

var time: float = 0.0
func _ready() -> void:
	EventManager.add_object.connect(add_object)

func add_object(object: Node) -> void:
	objects.add_child(object)

func _process(delta: float) -> void:
	pass
