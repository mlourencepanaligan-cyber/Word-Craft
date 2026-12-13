extends DirectionalLight3D

@export var default_energy := 0.8
@export var default_color := Color(1.0, 1.0, 1.0)
@export var max_shadow_distance := 50.0

func _ready():
	setup_optimized_lighting()
	set_as_top_level(true)

func setup_optimized_lighting():
	light_energy = default_energy
	light_color = default_color
	
	shadow_enabled = false
	
	directional_shadow_mode = SHADOW_ORTHOGONAL
	directional_shadow_max_distance = max_shadow_distance
	directional_shadow_fade_start = 0.8
	
	directional_shadow_split_1 = 0.1
	directional_shadow_split_2 = 0.3
	directional_shadow_split_3 = 0.6
	
	light_angular_distance = 10.0
	light_projector = null
	
	global_rotation_degrees = Vector3(-30, 0, 0)
	
	setup_ambient_lighting()

func setup_ambient_lighting():
	var environment = get_viewport().get_camera_3d().environment
	if environment:
		environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		environment.ambient_light_energy = 0.8
		environment.ambient_light_color = Color(0.9, 0.95, 1.0)

func enable_performance_mode():
	light_energy = 0.8
	shadow_enabled = false
	directional_shadow_max_distance = 25.0

func enable_quality_mode():
	light_energy = 0.8
	shadow_enabled = true
	directional_shadow_max_distance = 100.0

func disable_shadows():
	shadow_enabled = false

func enable_shadows():
	shadow_enabled = true
	directional_shadow_max_distance = max_shadow_distance

func set_light_brightness(brightness: float):
	light_energy = brightness
