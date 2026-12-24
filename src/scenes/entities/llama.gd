class_name Llama extends Node3D

@onready var armature: Node3D = $Armature
@onready var animation: AnimationPlayer = $AnimationPlayer

var move_speed: float = 1.5
var rotation_speed: float = 5.0
var wander_radius: float = 5.0
var idle_time: float = 3.4

var default_scale: float = 38.0
var baby_scale: float = 0.6

var age: int = 0
var hunger: int = 10

var target_position: Vector3
var is_moving: bool = false
var idle_timer: float = 0.0

func _ready() -> void:
	armature.scale = Vector3(default_scale * baby_scale, default_scale * baby_scale, default_scale * baby_scale)
	pick_random_position()
	animation.play("idle")

func _process(delta: float) -> void:
	if is_moving:
		move_towards(delta)
	else:
		idle_timer -= delta
		
		if idle_timer <= 0.0:
			pick_random_position()

func pick_random_position() -> void:
	var random_angle: float = randf_range(0, TAU)
	var random_distance: float = randf_range(1.0, wander_radius)
	
	var offset: Vector3 = Vector3(cos(random_angle) * random_distance, 0.0, sin(random_angle) * random_distance)
	
	target_position = global_position + offset
	is_moving = true

func move_towards(delta: float) -> void:
	var direction: Vector3 = target_position - global_position
	direction.y = 0.0
	
	if direction.length() < 0.1:
		is_moving = false
		idle_timer = randf_range(1.0, idle_time)
		
		await animation.animation_finished
		animation.play("idle")
		return
	
	direction = direction.normalized()
	global_position += direction * move_speed * delta
	var target_rotation: float = atan2(direction.x, direction.z)
	
	rotation.y = lerp_angle(rotation.y, target_rotation, rotation_speed * delta)
	animation.play("jump")
