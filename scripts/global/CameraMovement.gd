extends Node3D

@export var mouse_sensitivity := 0.12
@export var touch_sensitivity := 0.12
@export var max_render_distance := 500.0  # Increased for horizon visibility
@export var near_distance := 0.1
@export var fov := 75.0
@export var camera_distance := 5.0

@onready var camera = $Camera3D

var touch_index := -1
var last_touch_position := Vector2.ZERO

func _ready():
	top_level = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	setup_camera_optimization()

func setup_camera_optimization():
	if camera:
		camera.far = max_render_distance
		camera.near = near_distance
		camera.fov = fov
		camera.position.z = camera_distance
		
		var environment = camera.get_environment()
		if not environment:
			environment = Environment.new()
			camera.environment = environment
		
		# Sky setup for better atmospheric quality
		environment.background_mode = Environment.BG_SKY
		environment.sky = Sky.new()
		var sky_material = ProceduralSkyMaterial.new()
		sky_material.sky_top_color = Color(0.35, 0.65, 0.95)
		sky_material.sky_horizon_color = Color(0.75, 0.85, 0.95)
		sky_material.ground_bottom_color = Color(0.08, 0.08, 0.15)
		sky_material.ground_horizon_color = Color(0.35, 0.35, 0.55)
		sky_material.sun_angle_max = 35.0
		sky_material.sun_curve = 0.2
		environment.sky.sky_material = sky_material
		
		# Optimized fog settings that maintain quality
		environment.fog_enabled = true
		environment.fog_light_color = Color(0.92, 0.96, 1.0)
		environment.fog_light_energy = 0.6  # Higher for better fog visibility
		environment.fog_sun_scatter = 0.12  # Balanced for atmosphere
		environment.fog_density = 0.0008     # Slightly reduced for performance
		environment.fog_sky_affect = 0.2     # Moderate sky interaction
		environment.fog_height = 0.0         # Ground-level fog
		environment.fog_height_density = 0.1 # Fog falloff
		
		# Ambient lighting for quality
		environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
		environment.ambient_light_energy = 0.4  # Balanced lighting
		environment.ambient_light_color = Color(0.82, 0.92, 1.0)
		
		# Performance optimizations - disable heavy effects
		environment.ssao_enabled = false
		environment.ssil_enabled = false
		environment.sdfgi_enabled = false
		environment.volumetric_fog_enabled = false  # Keep disabled for performance
		environment.glow_enabled = false
		environment.adjustment_enabled = false

func _unhandled_input(event):
	if event is InputEventMouseMotion:
		var relative = event.relative * mouse_sensitivity
		rotation_degrees.x -= relative.y
		rotation_degrees.x = clamp(rotation_degrees.x, -60, 20)
		rotation_degrees.y -= relative.x
		rotation_degrees.y = wrapf(rotation_degrees.y, 0, 360)
	elif event is InputEventScreenTouch:
		if event.pressed and touch_index == -1:
			touch_index = event.index
			last_touch_position = event.position
		elif not event.pressed and event.index == touch_index:
			touch_index = -1
	elif event is InputEventScreenDrag:
		if event.index == touch_index:
			var relative = (event.position - last_touch_position)
			handle_camera_rotation(relative)
			last_touch_position = event.position

func handle_camera_rotation(relative_motion: Vector2):
	rotation_degrees.x -= relative_motion.y * touch_sensitivity
	rotation_degrees.x = clamp(rotation_degrees.x, -60, 20)
	rotation_degrees.y -= relative_motion.x * touch_sensitivity
	rotation_degrees.y = wrapf(rotation_degrees.y, 0, 360)

func set_render_distance(distance: float):
	max_render_distance = distance
	if camera:
		camera.far = max_render_distance

func set_camera_distance(distance: float):
	camera_distance = distance
	if camera:
		camera.position.z = camera_distance

func enable_performance_mode():
	max_render_distance = 300.0  # Reduced but still shows horizon
	if camera:
		camera.far = max_render_distance
		camera.fov = 65.0
		var environment = camera.get_environment()
		if environment:
			# Maintain fog quality even in performance mode
			environment.fog_light_energy = 0.5
			environment.fog_sun_scatter = 0.1
			environment.fog_density = 0.001
			environment.ambient_light_energy = 0.35

func enable_quality_mode():
	max_render_distance = 500.0  # Full distance for best quality
	if camera:
		camera.far = max_render_distance
		camera.fov = 75.0
		var environment = camera.get_environment()
		if environment:
			# Enhanced fog for quality mode
			environment.fog_light_energy = 0.7
			environment.fog_sun_scatter = 0.15
			environment.fog_density = 0.0006
			environment.ambient_light_energy = 0.45
			# Optional: Enable subtle glow for atmosphere
			environment.glow_enabled = true
			environment.glow_intensity = 0.3
			environment.glow_strength = 0.8

func enable_balanced_mode():
	"""Balanced preset that maintains fog quality with good performance"""
	max_render_distance = 400.0
	if camera:
		camera.far = max_render_distance
		camera.fov = 70.0
		var environment = camera.get_environment()
		if environment:
			environment.fog_light_energy = 0.6
			environment.fog_sun_scatter = 0.12
			environment.fog_density = 0.0008
			environment.ambient_light_energy = 0.4

func set_fog_intensity(intensity: float):
	"""Dynamically adjust fog intensity (0.0 to 1.0)"""
	if camera and camera.environment:
		var env = camera.environment
		env.fog_density = lerp(0.0002, 0.002, intensity)
		env.fog_light_energy = lerp(0.3, 0.8, intensity)
		env.fog_sun_scatter = lerp(0.05, 0.2, intensity)
