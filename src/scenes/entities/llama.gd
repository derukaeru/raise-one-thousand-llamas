class_name Llama extends CharacterBody3D

@onready var armature: Node3D = $Armature
@onready var animation: AnimationPlayer = $AnimationPlayer
@onready var poop_spawn: Marker3D = $poop_spawn
@onready var detection_area: Area3D = $detection_area

var move_speed: float = randf_range(1.5, 2.5)
var rotation_speed: float = 5.0
var wander_radius: float = 5.0
var idle_time: float = 3.4

var default_scale: float = 38.0

var age: float = 0
var growth_duration: float = 120.0
var hunger: float = 0.0

var target_position: Vector3
var is_moving: bool = false
var idle_timer: float = 0.0

var hunger_timer: float = 3.0
var poo_timer: float = 40.0

var push_strength: float = 2.0
var separation_radius: float = 1.4

func _ready() -> void:
	armature.scale = Vector3(default_scale * 0.6, default_scale * 0.6, default_scale * 0.6)
	pick_random_position()
	
	animation.play("idle")
	animation.speed_scale = move_speed / 1.5 * (max((100 - hunger) / 100.0, 0.5) / 1.5)

func _process(delta: float) -> void:
	if hunger_timer <= 0.0:
		hunger += randf_range(1.0, 1.5)
		hunger_timer = 3.0
	else:
		hunger_timer -= delta
	
	if poo_timer <= 0.0 and hunger < 80:
		poop()
		poo_timer = 40.0
	else:
		poo_timer -= delta

func _physics_process(delta: float) -> void:
	var movement := Vector3.ZERO
	
	if is_moving:
		var direction := target_position - global_position
		direction.y = 0.0
	
		if direction.length() < 0.1:
			is_moving = false
			idle_timer = randf_range(1.0, idle_time)
			await animation.animation_finished
			animation.play("idle")
		else:
			direction = direction.normalized()
			var hunger_affect := maxf((100.0 - hunger) / 100.0, 0.5)
			movement = direction * move_speed * hunger_affect
			var target_rotation := atan2(direction.x, direction.z)
			rotation.y = lerp_angle(rotation.y, target_rotation, rotation_speed * delta)
			animation.play("jump")
			
			if get_slide_collision_count() > 0:
				pick_random_position()
	
	else:
		idle_timer -= delta
		if idle_timer <= 0.0:
			pick_random_position()
	
	var separation := get_separation_force() * push_strength
	if separation.length() > 0.1:
		animation.play("jump")
	
	velocity.x = movement.x + separation.x
	velocity.z = movement.z + separation.z
	
	move_and_slide()
	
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

func poop() -> void:
	var poo: Poo = load(Registry.UID["poop"]).instantiate()
	EventManager.add_object.emit(poo)
	poo.global_position = poop_spawn.global_position

func _on_interactable_component_interacted() -> void:
	pass

func apply_separation(_delta: float) -> void:
	var separation := get_separation_force()
	
	if separation.length() < 0.01:
		return
	
	var push := separation * push_strength
	
	velocity.x += push.x
	velocity.z += push.z
	
	move_and_slide()

func get_separation_force() -> Vector3:
	var force := Vector3.ZERO
	
	for other in detection_area.get_overlapping_bodies():
		if other == self:
			continue
	
		if not other is Llama:
			continue
	
		var direction: Vector3 = global_position - other.global_position
		direction.y = 0.0
	
		var distance := direction.length()
	
		if distance > 0.001 and distance < separation_radius:
			var strength := 1.0 - distance / separation_radius
			force += direction.normalized() * strength
			
	return force
