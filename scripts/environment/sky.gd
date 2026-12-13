extends WorldEnvironment

@export var cloud_coverage := 0.4
@export var cloud_speed := 0.02
@export var sky_brightness := 0.8
@export var animate_clouds := true
@export var time_of_day := 0.5 # 0.0 = dawn, 0.5 = midday, 1.0 = dusk

var time_passed := 0.0

func _ready():
	setup_balanced_sky()

func setup_balanced_sky():
	if not environment:
		environment = Environment.new()
	
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	
	var sky_material = ProceduralSkyMaterial.new()
	
	# Balanced color palette - softer, more natural transitions
	var sky_colors = get_balanced_sky_colors(time_of_day)
	
	sky_material.sky_top_color = sky_colors.top
	sky_material.sky_horizon_color = sky_colors.horizon
	sky_material.sky_curve = 0.25  # Softer transition
	sky_material.sky_energy_multiplier = sky_brightness
	
	# Ground colors that complement the sky
	sky_material.ground_bottom_color = sky_colors.ground_bottom
	sky_material.ground_horizon_color = sky_colors.ground_horizon
	sky_material.ground_curve = 0.08  # Smoother ground transition
	sky_material.ground_energy_multiplier = 0.4
	
	# Sun settings for better lighting
	sky_material.sun_angle_max = 35.0
	sky_material.sun_curve = 0.15
	
	sky_material.use_debanding = true
	
	environment.sky.sky_material = sky_material
	
	setup_atmospheric_effects()

func get_balanced_sky_colors(tod: float) -> Dictionary:
	# Create harmonious color transitions based on time of day
	var colors = {}
	
	if tod < 0.3:  # Dawn/Morning
		colors.top = Color(0.4, 0.6, 0.9)           # Soft morning blue
		colors.horizon = Color(0.8, 0.7, 0.6)       # Warm peachy horizon
		colors.ground_bottom = Color(0.2, 0.15, 0.3) # Deep purple ground
		colors.ground_horizon = Color(0.5, 0.4, 0.35) # Warm brown horizon
	elif tod < 0.7:  # Midday
		colors.top = Color(0.3, 0.5, 0.85)          # Clear blue sky
		colors.horizon = Color(0.65, 0.75, 0.9)     # Light blue horizon
		colors.ground_bottom = Color(0.15, 0.2, 0.25) # Cool dark ground
		colors.ground_horizon = Color(0.4, 0.45, 0.5) # Neutral horizon
	else:  # Evening/Dusk
		colors.top = Color(0.35, 0.4, 0.7)          # Evening blue
		colors.horizon = Color(0.9, 0.6, 0.4)       # Sunset orange
		colors.ground_bottom = Color(0.1, 0.1, 0.2)  # Dark purple ground
		colors.ground_horizon = Color(0.4, 0.3, 0.25) # Warm dark horizon
	
	return colors

func setup_atmospheric_effects():
	# Balanced volumetric fog
	environment.volumetric_fog_enabled = true
	environment.volumetric_fog_density = 0.012
	environment.volumetric_fog_albedo = Color(0.85, 0.9, 0.95)  # Slightly blue-tinted
	environment.volumetric_fog_emission = Color(0.05, 0.08, 0.1)  # Subtle sky glow
	environment.volumetric_fog_emission_energy = 0.2
	environment.volumetric_fog_gi_inject = 0.7
	environment.volumetric_fog_anisotropy = 0.2
	environment.volumetric_fog_length = 150.0
	environment.volumetric_fog_detail_spread = 2.5
	environment.volumetric_fog_ambient_inject = 0.4
	environment.volumetric_fog_sky_affect = 0.3
	
	# Atmospheric fog for depth
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.8, 0.85, 0.95)  # Cool fog color
	environment.fog_light_energy = 0.4
	environment.fog_sun_scatter = 0.08
	environment.fog_density = 0.0008
	environment.fog_sky_affect = 0.15
	environment.fog_height = -5.0
	environment.fog_height_density = 0.3

func _process(delta):
	if animate_clouds and environment and environment.sky and environment.sky.sky_material:
		time_passed += delta
		animate_sky_clouds()

func animate_sky_clouds():
	var sky_mat = environment.sky.sky_material as ProceduralSkyMaterial
	if sky_mat:
		# Subtle cloud movement
		var cloud_offset = sin(time_passed * cloud_speed) * 0.05
		var secondary_offset = cos(time_passed * cloud_speed * 1.3) * 0.03
		sky_mat.sky_curve = 0.25 + cloud_offset + secondary_offset

func set_cloud_coverage(coverage: float):
	cloud_coverage = clamp(coverage, 0.0, 1.0)
	if environment and environment.sky and environment.sky.sky_material:
		var sky_mat = environment.sky.sky_material as ProceduralSkyMaterial
		if sky_mat:
			# More natural cloud color mixing
			var base_horizon = get_balanced_sky_colors(time_of_day).horizon
			var cloudy_tint = Color(0.9, 0.92, 0.95)  # Slight cool tint for clouds
			sky_mat.sky_horizon_color = base_horizon.lerp(cloudy_tint, coverage * 0.6)

func set_time_of_day(tod: float):
	time_of_day = clamp(tod, 0.0, 1.0)
	if environment and environment.sky and environment.sky.sky_material:
		var sky_mat = environment.sky.sky_material as ProceduralSkyMaterial
		if sky_mat:
			var colors = get_balanced_sky_colors(time_of_day)
			sky_mat.sky_top_color = colors.top
			sky_mat.sky_horizon_color = colors.horizon
			sky_mat.ground_bottom_color = colors.ground_bottom
			sky_mat.ground_horizon_color = colors.ground_horizon

func set_weather_clear():
	set_cloud_coverage(0.1)
	environment.volumetric_fog_density = 0.008
	sky_brightness = 1.0
	set_sky_brightness(sky_brightness)
	
func set_weather_cloudy():
	set_cloud_coverage(0.6)
	environment.volumetric_fog_density = 0.025
	sky_brightness = 0.7
	set_sky_brightness(sky_brightness)
	
func set_weather_overcast():
	set_cloud_coverage(0.9)
	environment.volumetric_fog_density = 0.045
	sky_brightness = 0.5
	set_sky_brightness(sky_brightness)

func set_weather_storm():
	set_cloud_coverage(1.0)
	environment.volumetric_fog_density = 0.08
	sky_brightness = 0.3
	set_sky_brightness(sky_brightness)
	# Darker, more dramatic colors for storms
	if environment and environment.sky and environment.sky.sky_material:
		var sky_mat = environment.sky.sky_material as ProceduralSkyMaterial
		if sky_mat:
			sky_mat.sky_top_color = Color(0.2, 0.25, 0.4)
			sky_mat.sky_horizon_color = Color(0.3, 0.35, 0.45)

func enable_cloud_animation(enabled: bool):
	animate_clouds = enabled

func set_sky_brightness(brightness: float):
	sky_brightness = clamp(brightness, 0.1, 2.0)
	if environment and environment.sky and environment.sky.sky_material:
		var sky_mat = environment.sky.sky_material as ProceduralSkyMaterial
		if sky_mat:
			sky_mat.sky_energy_multiplier = brightness

# Additional utility functions for dynamic environments
func transition_to_time(target_time: float, duration: float = 2.0):
	var tween = create_tween()
	tween.tween_method(set_time_of_day, time_of_day, target_time, duration)

func set_atmospheric_density(density: float):
	density = clamp(density, 0.0, 1.0)
	if environment:
		environment.volumetric_fog_density = lerp(0.005, 0.05, density)
		environment.fog_density = lerp(0.0003, 0.003, density)
