class_name Player extends CharacterBody3D

@onready var ui: CanvasLayer = $ui
@onready var camera: Camera3D = $Camera3D
@onready var raycast: RayCast3D = $Camera3D/RayCast3D
@export var gravity: float = 9.8

var mouse_sensitivity: float = 0.001
var default_speed: float = 4.2
var speed: float = default_speed
var can_move: bool = true
var running: bool = false

func _ready() -> void:
	Util.mouse_captured()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	var input = Vector2(Input.get_axis("left", "right"), Input.get_axis("forward", "backward"))
	
	if Input.is_action_pressed("run"):
		running = true
	else:
		running = false
	
	if can_move:
		var direction = (camera.global_transform.basis * Vector3(input.x, 0, input.y)).normalized()
		direction.y = 0
		
		if direction.length() > 0.1:
			direction = direction.normalized()
		
		velocity = direction * speed * (1.5 if running else 1.0)
	
	move_and_slide()

func _process(_delta: float) -> void:
	var target := raycast.get_collider()
	if target is InteractableComponent:
		ui.show_tooltip(target)
	else:
		ui.hide_tooltip()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT and event.is_pressed():
			_interact()

func _interact() -> void:
	var target := raycast.get_collider()
	if target is InteractableComponent:
		target.interact()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		camera.global_rotation.x -= event.relative.y * mouse_sensitivity
		camera.global_rotation.x = clamp(camera.global_rotation.x, -1.3, 1)
		camera.global_rotation.y -= event.relative.x * mouse_sensitivity

func stop_movement() -> void:
	can_move = false
	velocity = Vector3.ZERO

func continue_movement() -> void:
	can_move = true
