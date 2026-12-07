extends RigidBody3D

var underwater: bool = false
var delay = 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	linear_velocity.y = randf_range(-5.0, 5.0)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _physics_process(delta: float) -> void:
	var depth = -25.0 - global_position.y
	if depth > 0.0:
		apply_central_force(Vector3.UP * (9.81 * depth / 2))
