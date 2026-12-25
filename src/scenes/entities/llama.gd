class_name Llama extends CharacterBody3D

@onready var armature: Node3D = $Armature
@onready var animation: AnimationPlayer = $AnimationPlayer
@onready var poop_spawn: Marker3D = $poop_spawn

var move_speed: float = randf_range(1.5, 2.5)
var rotation_speed: float = 5.0
var wander_radius: float = 5.0
var idle_time: float = 3.4

var default_scale: float = 38.0

var age: float = 0
var growth_duration: float = 120.0
var hunger: int = 0

var target_position: Vector3
var is_moving: bool = false
var idle_timer: float = 0.0

func _ready() -> void:
	armature.scale = Vector3(default_scale * 0.6, default_scale * 0.6, default_scale * 0.6)
	pick_random_position()
	
	animation.play("idle")
	animation.speed_scale = move_speed / 1.5 * max((100 - hunger) / 100.0, 0.5)

func _physics_process(delta: float) -> void:
	if is_moving:
		move_towards(delta)
	else:
		idle_timer -= delta
		
		if idle_timer <= 0.0:
			pick_random_position()
	
	if age < growth_duration:
		age = minf(age + delta, growth_duration)

		var growth := age / growth_duration
		var body_scale := default_scale * lerpf(0.6, 1.0, growth)

		armature.scale = Vector3.ONE * body_scale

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
	var target_rotation: float = atan2(direction.x, direction.z)
	
	rotation.y = lerp_angle(rotation.y, target_rotation, rotation_speed * delta)
	animation.play("jump")
	
	if get_slide_collision_count() > 0:
		pick_random_position()
	
	velocity = direction * move_speed * max((100 - hunger) / 100.0, 0.5)
	move_and_slide()

func poop() -> void:
	pass

func _on_interactable_component_interacted() -> void:
	pass
