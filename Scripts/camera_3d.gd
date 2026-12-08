extends Camera3D

@export var target: Node3D
@export var follow_speed : float = 4.0

var original_direction: Vector3

func _ready() -> void:
	original_direction = global_position - target.global_position


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var target_position : Vector3 = target.global_position + original_direction
	var new_position : Vector3 = lerp(global_position, target_position, follow_speed * delta)
	global_position = new_position
