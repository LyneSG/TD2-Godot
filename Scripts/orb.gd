extends Area3D

@export var detection_radius : float = 3.0
@export var speed : float = 10.0

var is_attracted : bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	var player : Node3D = get_tree().get_first_node_in_group("player")
	var direction_player : Vector3 =  player.global_position - global_position
	if direction_player.length() <= detection_radius:
		is_attracted = true
	if is_attracted:
		global_position += speed * direction_player.normalized() * delta


func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		GameManager.add_score(100)
		queue_free()
