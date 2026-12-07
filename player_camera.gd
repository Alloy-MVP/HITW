extends Camera3D

@onready var Player = $".."
@onready var fps = $CanvasLayer/GUI/FPS
@onready var Collision_Shape = $"../CollisionShape3D"
@onready var Sea: MeshInstance3D = $"../../Sea/MeshInstance3D"
@onready var Sun = $"../../Sun"
@onready var game_sky = $"../../WorldEnvironment"
@onready var Overlays = $CanvasLayer/Overlays
@onready var Blur_Overlay = $"CanvasLayer/Pause Menu/Blur Overlay"


var config = ConfigFile.new()
var config_path = "user://Config.cfg"
var sensitivity: float = 0.2
var options
var completed: bool = false
var crouching: bool = false
var sliding: bool = false
var crouch_tween: Tween
var camera_y: float
var animated_sea = preload("res://textures/animated_sea.tres")
#var sea = preload("res://textures/test_sea_v1.tres")
var cloud_sky = preload("res://textures/sky.tres")
var saved_sky
var Realistic_Texture = preload("res://textures/Slime Realistic.tres")
var Red = preload("res://textures/Slime Red.tres")
var Orange = preload("res://textures/Slime Orange.tres")
var Yellow = preload("res://textures/Slime Yellow.tres")
var Green = preload("res://textures/Slime Green.tres")
var Light_Blue = preload("res://textures/Slime Light Blue.tres")
var Blue = preload("res://textures/Slime Blue.tres")
var Purple = preload("res://textures/Slime Purple.tres")
var Magenta = preload("res://textures/Slime Magenta.tres")
var Slime_Textures = []

var initial_best_score = 0
var walls
var mouse_disabled: bool = false
var master_volume
var total_walls = 0
var total_runs = 0
var best_score = 0
var traps_survived = 0
var platforms_broken = 0
var times_jumped = 0
var distance_travelled = 0
var initial_distance_travelled = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	camera_y = self.position.y
	mouse_disabled = false
	saved_sky = cloud_sky
	walls = get_tree().get_nodes_in_group("Walls")
	update()
	
	
func update():
	config.load(config_path)
	
	Slime_Textures = [Realistic_Texture,Red,Orange,Yellow,Green,Light_Blue,Blue,Purple,Magenta]
	
	var animated = config.get_value("GRAPHICS", "animated_sea", true)
	if Sea:
		if animated == true:
			Sea.material_override = animated_sea
		else:
			#Sea.material_override = sea
			pass
	
	var shadows = config.get_value("GRAPHICS", "shadows", true)
	if Sun:
		if shadows == true:
			Sun.shadow_enabled = true
		else:
			Sun.shadow_enabled = false
	
	var show_sun = config.get_value("GRAPHICS", "show_sun", true)
	if Sun:
		if show_sun == true:
			Sun.visible = true
		else:
			Sun.visible = false
	
	var show_sky = config.get_value("GRAPHICS", "show_sky", true)
	if game_sky:
		if show_sky == true:
			game_sky.environment.sky = saved_sky
		else:
			game_sky.environment.sky = null
	
	var show_sea = config.get_value("GRAPHICS", "show_sea", true)
	if Sea:
		if show_sea == true:
			Sea.visible = true
		else:
			Sea.visible = false
	
	var better_reflections = config.get_value("GRAPHICS", "better_reflections", true)
	if game_sky:
		if better_reflections == true:
			game_sky.environment.glow_enabled = true
		else:
			game_sky.environment.glow_enabled = false
	
	var show_fog = config.get_value("GRAPHICS", "show_fog", true)
	if game_sky:
		if show_fog == true:
			game_sky.environment.fog_enabled = true
		else:
			game_sky.environment.fog_enabled = false
	
	var sun_strength = config.get_value("GRAPHICS", "sun_strength", true)
	if Sun:
		if 4.0 <= sun_strength and sun_strength <= 16.0:
			Sun.light_energy = sun_strength
	
	sensitivity = config.get_value("INPUTS", "sensitivity", 0.2)
	
	var wall_texture = config.get_value("GRAPHICS", "wall_texture", 0)
	if wall_texture != null and wall_texture >= 0 and wall_texture <= 8:
		for i in walls:
			i.mesh_library.set_item_mesh(8, Slime_Textures[wall_texture])
			if int(wall_texture) != 0:
				i.mesh_library.set_item_mesh_transform(8, Transform3D().scaled(Vector3(0.5, 0.5, 0.5)))
			else:
				i.mesh_library.set_item_mesh_transform(8, Transform3D().scaled(Vector3(1.0, 1.0, 1.0)))
	
	var camera_fov = config.get_value("GRAPHICS", "fov", 75.0)
	if camera_fov:
		if camera_fov >= 30.0 and camera_fov <= 120.0:
			self.fov = camera_fov
	
	var overlays = config.get_value("GRAPHICS", "overlays", true)
	if overlays:
		Overlays.visible = true
	else:
		Overlays.visible = false
		
	var background_blur = config.get_value("GRAPHICS", "blur", 0.0)
	if background_blur >= 0.0 and background_blur <= 5.0:
		Blur_Overlay.material.set_shader_parameter("blur_strength", background_blur)
		print(Blur_Overlay.material.get_shader_parameter("blur_strength"))
	
	master_volume = config.get_value("AUDIO", "master_volume", 100.0)
	
	total_walls = config.get_value("STATS", "total_walls", 0)
	total_runs = config.get_value("STATS", "total_runs", 0)
	initial_best_score = config.get_value("STATS", "best_score", 0)
	traps_survived = config.get_value("STATS", "traps_survived", 0)
	platforms_broken = config.get_value("STATS", "platforms_broken", 0)
	times_jumped = config.get_value("STATS", "times_jumped", 0)
	initial_distance_travelled = config.get_value("STATS", "distance_travelled", 0)
	
	
	
func _input(event: InputEvent) -> void:
	if Input.is_action_pressed("crouch") and not crouching:
		Collision_Shape.position.y -= 0.2
		Collision_Shape.shape.size = Vector3(0.8, 1.4, 0.8)
		if crouch_tween:
			crouch_tween.kill()
		
		crouch_tween = create_tween()
		crouch_tween.set_ease(crouch_tween.EASE_OUT)
		crouch_tween.tween_property(self, "position:y", camera_y - 0.5, 0.3)
		crouching = true
	
	elif Input.is_action_just_released("crouch") and crouching:
		Collision_Shape.position.y += 0.2
		Collision_Shape.shape.size = Vector3(0.8, 1.8, 0.8)
		if crouch_tween:
			crouch_tween.kill()
		
		crouch_tween = create_tween()
		crouch_tween.set_ease(crouch_tween.EASE_IN)
		crouch_tween.tween_property(self, "position:y", camera_y, 0.3)
		crouching = false
	
	if Input.is_action_just_pressed("slide") and not sliding:
		Collision_Shape.shape.size = Vector3(0.5, 1.4, 0.5)
		Collision_Shape.position.y -= 0.2
		if crouch_tween:
			crouch_tween.kill()
		
		crouch_tween = create_tween()
		crouch_tween.set_ease(crouch_tween.EASE_OUT)
		crouch_tween.tween_property(self, "position:y", camera_y - 0.5, 0.3)
		sliding = true
		
		await get_tree().create_timer(0.65).timeout
		
		Collision_Shape.position.y += 0.2
		Collision_Shape.shape.size = Vector3(0.5, 1.8, 0.5)
		if crouch_tween:
			crouch_tween.kill()
		
		crouch_tween = create_tween()
		crouch_tween.set_ease(crouch_tween.EASE_IN)
		crouch_tween.tween_property(self, "position:y", camera_y, 0.3)
		sliding = false


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not mouse_disabled:
		Player.rotate_y(deg_to_rad(-event.relative.x * sensitivity))
		rotate_x(deg_to_rad(-event.relative.y * sensitivity))
		rotation.x = clamp(rotation.x, deg_to_rad(-90), deg_to_rad(90))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	fps.text = "FPS: " + str(Engine.get_frames_per_second())
	
	if ($"../..".won or Player.falling) and not completed:
		completed = true
		config.load(config_path)
		config.set_value("STATS", "total_walls", total_walls)
		config.set_value("STATS", "total_runs", total_runs)
		if best_score > initial_best_score:
			config.set_value("STATS", "best_score", best_score)
		config.set_value("STATS", "traps_survived", traps_survived)
		config.set_value("STATS", "platforms_broken", platforms_broken)
		config.set_value("STATS", "times_jumped", times_jumped)
		config.set_value("STATS", "distance_travelled", float(distance_travelled) + float(initial_distance_travelled))
		config.save(config_path)
	
