class_name Player
extends CharacterBody3D


@export var speed: float = 7.0
@export var rotation_speed : float = 5.0
@export var max_hp : int = 3
@export var attack_fx : PackedScene

@onready var anim_tree : AnimationTree = $"Model/AnimationTree"
@onready var model: KenneyCharacter = $"Model"
@onready var joystick: TouchJoystick = $"../HUD/Joystick"

var current_hp : int

func _ready() -> void:
	current_hp = max_hp

func _physics_process(delta: float) -> void:
	var move_input : Vector2 = read_direction()
	handle_rotation(move_input, delta)
	velocity = Vector3(move_input.x, 0.0, move_input.y) * speed
	handle_anim()
	move_and_slide()	

func read_direction() -> Vector2:
	var input_dir : Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if joystick and joystick.direction != Vector2.ZERO:
		input_dir = joystick.direction
	return input_dir

func handle_rotation(direction: Vector2, delta: float) -> void:
	var rotation : float = atan2(direction.x, direction.y)
	model.rotation.y = lerp_angle(model.rotation.y, rotation, rotation_speed * delta)

func handle_anim() -> void:
	var isRunning : bool = velocity != Vector3.ZERO
	anim_tree.set("parameters/conditions/idle", not isRunning)
	anim_tree.set("parameters/conditions/running", isRunning)	

func take_damage(damage : int) -> void:
	current_hp -= damage
	GameManager.player_life_changed.emit(current_hp)
	if current_hp <= 0:
		get_tree().reload_current_scene.call_deferred()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch && event.pressed:
		var camera : Camera3D = get_viewport().get_camera_3d()
		var ray_origin : Vector3 = camera.project_ray_origin(event.position)
		var ray_direction : Vector3 = camera.project_ray_normal(event.position)
		
		var ray_end : Vector3 = ray_origin + (ray_direction * 100.0)
		
		var ray_request : PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_origin, ray_end, 1 | 4)
		
		var hits : Dictionary = get_world_3d().direct_space_state.intersect_ray(ray_request)
		if !hits.is_empty():
			var hit_position : Vector3 = hits["position"]
			if hits["collider"] is Enemy:
				hit_position = hits["collider"].global_position
			
			var atk_fx_instance : Node3D = attack_fx.instantiate()
			atk_fx_instance.global_position = hit_position
			get_tree().current_scene.add_child(atk_fx_instance)
