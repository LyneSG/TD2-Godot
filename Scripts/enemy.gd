class_name Enemy
extends CharacterBody3D

@export var damage : int = 1
@export var speed :  float = 5.0
@export var rotation_speed : float = 5.0
@export var begin_scale : Vector3 = Vector3.ZERO
@export var final_scale : Vector3 = Vector3.ONE
@export var spawn_time  : float = 1.0
@export var can_follow : bool = false
@export var spawn_fx: PackedScene
@export var max_hp : int = 2
@export var orb_scene : PackedScene

@onready var model: KenneyCharacter = $"Model"
@onready var anim_tree : AnimationTree = $"Model/AnimationTree"

var current_hp : int

var player_target: Node3D

func _ready() -> void:
	current_hp = max_hp
	var fx : Node3D = spawn_fx.instantiate()
	fx.global_position = global_position
	get_tree().current_scene.add_child(fx)
	player_target = get_tree().get_first_node_in_group("player")
	var scale_tween : Tween = create_tween()
	model.scale = begin_scale
	scale_tween.tween_property(model, "scale", final_scale, 0.5)
	scale_tween.tween_callback(spawn)

func spawn() -> void:
	can_follow = true

func _physics_process(delta: float) -> void:
	if player_target && can_follow:
		var direction : Vector3 = handle_direction()
		velocity = direction * speed
		handle_rotation(direction, delta)
		handle_anim()
	move_and_slide()

func handle_direction() -> Vector3:
	var direction : Vector3 = player_target.global_position - global_position
	direction.y = 0.0
	direction = direction.normalized()
	return direction

func handle_rotation(direction: Vector3, delta: float) -> void:
	var rotation : float = atan2(direction.x, direction.z)
	model.rotation.y = lerp_angle(model.rotation.y, rotation, rotation_speed * delta)

func handle_anim() -> void:
	var isRunning : bool = velocity != Vector3.ZERO
	anim_tree.set("parameters/conditions/idle", not isRunning)
	anim_tree.set("parameters/conditions/running", isRunning)	

func take_damage(damage : int) -> void:
	current_hp -= damage
	if current_hp <= 0 :
		die()
	

func die() -> void:
	GameManager.add_score(50)
	var orb : Node3D = orb_scene.instantiate()
	orb.global_position = global_position
	orb.position.y = 0.5
	get_tree().current_scene.add_child(orb)
	queue_free()

func _on_hitbox_body_entered(body: Node3D) -> void:
	if body is Player:
		body.take_damage(damage)
		queue_free()
