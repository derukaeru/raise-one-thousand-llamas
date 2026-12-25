class_name Player extends CharacterBody3D

@onready var ui: CanvasLayer = $ui
@onready var camera: Camera3D = $Camera3D
@onready var raycast: RayCast3D = $Camera3D/RayCast3D

@export var gravity: float = 9.8
var default_fov: float = 75.0

var bob_time: float = 0.0
var bob_frequency: float = 6.0
var bob_h: float = 0.1
var bob_v: float = 0.2

const TILT_STRAFE_AMOUNT: float = 1.4
const TILT_LOOK_AMOUNT: float = 1.5
const TILT_RETURN_SPEED: float = 6.0
var tilt_target: float = 0.0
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
			camera_bob(delta)
		else: 
			camera_reset(delta)
		
		velocity = direction * speed * (1.5 if running else 1.0)
	
	move_and_slide()
	camera_tilt(delta, input)

func camera_tilt(delta: float, input: Vector2) -> void:
	tilt_target += -input.x * TILT_STRAFE_AMOUNT * delta * 10
	
	tilt_target = clamp(tilt_target, -TILT_STRAFE_AMOUNT - TILT_LOOK_AMOUNT, TILT_STRAFE_AMOUNT + TILT_LOOK_AMOUNT)
	tilt_target = lerp(tilt_target, 0.0, TILT_RETURN_SPEED * delta)
	
	camera.rotation_degrees.z = tilt_target

func camera_bob(delta: float) -> void:
	bob_time += delta * bob_frequency * (1.5 if running else 1.0)
	
	var target_h = sin(bob_time) * bob_v
	var target_v = abs(sin(bob_time)) * bob_h * (1.5 if running else 1.0)
	
	camera.h_offset = lerp(camera.h_offset, target_h, 5.0 * delta)
	camera.v_offset = lerp(camera.v_offset, target_v, 5.0 * delta)
	
	if running:
		camera.fov = lerp(camera.fov, default_fov + 5, 0.2)
	else:
		camera.fov = lerp(camera.fov, default_fov, 0.2)

func camera_reset(delta: float) -> void:
	camera.h_offset = lerp(camera.h_offset, 0.0, 8.0 * delta)
	camera.v_offset = lerp(camera.v_offset, 0.0, 8.0 * delta)
	
	camera.fov = lerp(camera.fov, default_fov, 0.2)

func _process(delta: float) -> void:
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
		
		tilt_target += -event.relative.x * mouse_sensitivity * TILT_LOOK_AMOUNT

func stop_movement() -> void:
	can_move = false
	velocity = Vector3.ZERO

func continue_movement() -> void:
	can_move = true
