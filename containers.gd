extends RigidBody3D



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _physics_process(delta: float) -> void:
	var depth = -24.0 - global_position.y
	if depth > 0.0:
		apply_central_force(Vector3.UP * ((9.81 * depth * 2.0) - (linear_velocity.y * 0.1)))
