extends CharacterBody3D

@onready var Player_Camera: Camera3D = $Player_Camera
@onready var crouching: bool = Player_Camera.crouching
@onready var Main_Game = $".."
@onready var Nausea = $Player_Camera/CanvasLayer/Overlays/Nausea
@onready var Pumpking = $Player_Camera/CanvasLayer/Overlays/Pumpking
@onready var Inverted = $Player_Camera/CanvasLayer/Overlays/Inverted
@onready var Blindness = $Player_Camera/CanvasLayer/Overlays/Blindness


var speed = 3
var accelleration: float
var jump_velocity = 7.0
var sprinting: bool = true
var friction = 20
var sliding: bool = false
var fly: bool = false
var falling: bool = false
var random_roll_direction
var shrink: bool = false
var wind_direction_number
var wind_direction

func _ready() -> void:
	Player_Camera.mouse_disabled = false
	Nausea.visible = false
	Pumpking.visible = false
	Inverted.visible = false
	Blindness.visible = false
	wind_direction_number = randi_range(1, 4)
	if wind_direction_number == 1:
		wind_direction = Vector3.FORWARD
	elif wind_direction_number == 2:
		wind_direction = Vector3.LEFT
	elif wind_direction_number == 3:
		wind_direction = Vector3.BACK
	elif wind_direction_number == 4:
		wind_direction = Vector3.RIGHT

func _physics_process(delta: float) -> void:
	crouching = Player_Camera.crouching
	sliding = Player_Camera.sliding
	if Main_Game.rabbit:
		jump_velocity = 12.0
	elif Main_Game.low_gravity:
		jump_velocity = 12
	else:
		jump_velocity = 6.67
	
	var input_dir := Input.get_vector("left", "right", "forward", "backward")
	var direction := (Player_Camera.global_basis * Vector3(input_dir.x, 0, input_dir.y) * Vector3(1.0, 0, 1.0)).normalized()
	
	
	if not is_on_floor() and not fly:
		velocity += get_gravity() * delta
		if Main_Game.low_gravity:
			velocity.y *= 0.98 ** 2
		else:
			velocity.y *= 0.98 ** 0.333
		accelleration = 6
		friction = 3
		
	elif fly:
		speed = 10
		friction = 3
		accelleration = 10
		velocity.y = 0
	else:
		accelleration = 20
		friction = 20

	# Traps
	if Main_Game.ice:
		friction = 2
	
	if Main_Game.nausea:
		Nausea.visible = true
	else:
		Nausea.visible = false
	
	if Main_Game.pumpking:
		Pumpking.visible = true
	else:
		Pumpking.visible = false
	
	if Main_Game.inverted_colors:
		Inverted.visible = true
	else:
		Inverted.visible = false
	
	if not shrink and Main_Game.tiny:
		$CollisionShape3D.shape.size = Vector3(0.1, 1.8, 0.1)
		shrink = true
	elif shrink and not Main_Game.tiny:
		$CollisionShape3D.shape.size = Vector3(0.8, 1.8, 0.8)
		shrink = false
	
	if Main_Game.blindness:
		Blindness.visible = true
	else:
		Blindness.visible = false

	if Input.is_action_just_pressed("jump") and is_on_floor():
		$Player_Camera.times_jumped += 1
	
	
	if Input.is_action_just_pressed("sprint"):
		sprinting = not sprinting

	if Input.is_action_pressed("jump"):
		if is_on_floor() and not fly:
			velocity.y = jump_velocity
	
	if Input.is_action_pressed("jump"):
		if fly:
			velocity.y += 3
	
	if Input.is_action_pressed("crouch"):
		if fly:
			velocity.y -= 3
	
	if Input.is_action_just_pressed("slide"):
		sliding = true
		
	if not fly:
		if sliding and is_on_floor():
			speed = 8
		elif sprinting and crouching:
			speed = 1.4
		elif crouching:
			speed = 1.3
			if Main_Game.super_speed:
				speed = 2.5
			elif Main_Game.leg_day:
				speed = 1
				
		elif sprinting and input_dir.y < 0 and not (input_dir.x > 0 or input_dir.x < 0):
			speed = 5.6
			if Main_Game.super_speed:
				speed = 9
			elif Main_Game.leg_day:
				speed = 3
		else:
			speed = 4.3
			if Main_Game.super_speed:
				speed = 7
			elif Main_Game.leg_day:
				speed = 3
		
		if not is_on_floor():
			speed *= 0.5
	
	var vx = direction.x * speed
	var vz = direction.z * speed
	
	if direction:
		velocity.x = move_toward(velocity.x, vx, delta * accelleration)
		velocity.z = move_toward(velocity.z, vz, delta * accelleration)
	else:
		velocity.x = move_toward(velocity.x, 0, delta * friction)
		velocity.z = move_toward(velocity.z, 0, delta * friction)

	if Main_Game.windy:
		velocity += wind_direction * delta * 5.0

	move_and_slide()
	var distance = get_position_delta()
	distance.y = 0
	$Player_Camera.distance_travelled += float(distance.length())

	for i in get_slide_collision_count():
		var bounce = get_slide_collision(i)
		if bounce:
			var fake_raycast = bounce.get_collider()
			if fake_raycast and fake_raycast.is_in_group("Walls"):
				var wall_direction = bounce.get_normal()
				self.velocity = wall_direction * 7
				self.velocity.y = 3
	
	if self.global_position.y < 0 and not falling and not Main_Game.won:
		falling = true
		print("♬Free Fallin♬")
		random_roll_direction = Vector3(randf_range(-10.0, 10.0),randf_range(-10.0, 10.0),randf_range(-10.0, 10.0))
		Player_Camera.mouse_disabled = true
		
		var camera_roll_tween = create_tween()
		camera_roll_tween.tween_property(Player_Camera, "rotation", Player_Camera.rotation + random_roll_direction, 3.5)
		


func _on_sea_body_entered(body: Node3D) -> void:
	pass # audio splash
