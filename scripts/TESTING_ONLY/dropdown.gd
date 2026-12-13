extends Sprite2D

@export var drop_delay: float = 5.0
@export var drop_duration: float = 0.6  # Made faster (was 1.2)
@export var bounce_intensity: float = 0.3
@export var stretch_intensity: float = 0.4

var target_position: Vector2 = Vector2(1486, 456)    # Final position when dropped
var start_position: Vector2  # Position above where it starts unrolling
var initial_scale: Vector2
var has_dropped: bool = false

func _ready() -> void:
	# Add to group for easy reference
	add_to_group("DropdownSprite")
	
	# Store initial scale
	initial_scale = scale
	
	# Set start position above the target (like hanging from above)
	start_position = Vector2(target_position.x, target_position.y - 150)
	
	# Start at the top position with zero height (like rolled up scroll)
	position = start_position
	scale = Vector2(initial_scale.x, 0)  # Keep width, zero height
	
	# Make invisible initially (will be triggered by collectible)
	visible = false
	
	# Don't auto-start animation - wait for trigger
	# await get_tree().create_timer(drop_delay).timeout
	# animate_dropdown()

func animate_dropdown():
	if has_dropped:
		return
		
	has_dropped = true
	
	# Create the main tween
	var tween = get_tree().create_tween()
	tween.set_parallel(true)  # Allow multiple properties to animate simultaneously
	
	# Phase 1: Grow and stretch effect (like unrolling from above)
	tween.tween_method(animate_unroll_with_stretch, 0.0, 1.0, drop_duration)
	
	# Phase 2: Bounce and settle
	tween.tween_callback(animate_bounce_settle).set_delay(drop_duration)

func animate_unroll_with_stretch(progress: float):
	# Smooth easing function for natural unroll
	var eased_progress = ease_out_bounce_custom(progress)
	
	# Position moves from start (above) to target (below) - downstream effect
	var current_pos = start_position.lerp(target_position, eased_progress)
	position = current_pos
	
	# Scale grows vertically (unrolling downward effect)
	var current_scale_y = eased_progress * initial_scale.y
	var current_scale_x = initial_scale.x  # Keep width constant
	
	# Add stretch effect during unroll (like scroll unrolling)
	var stretch_factor = 1.0 + stretch_intensity * sin(progress * PI * 3) * (1.0 - progress)
	
	# Apply the scaling with stretch effects - mainly vertical growth
	scale = Vector2(current_scale_x, current_scale_y * stretch_factor)

func animate_bounce_settle():
	# Create faster bounce effect when it "lands"
	var bounce_tween = get_tree().create_tween()
	bounce_tween.set_parallel(true)
	
	# Bounce scale effect - faster
	bounce_tween.tween_method(animate_bounce_scale, 0.0, 1.0, 0.4)
	
	# Slight position bounce - faster
	bounce_tween.tween_method(animate_bounce_position, 0.0, 1.0, 0.4)

func animate_bounce_scale(progress: float):
	# Multiple bounces that decrease in intensity
	var bounce_count = 3
	var bounce_value = 0.0
	
	for i in range(bounce_count):
		var bounce_freq = (i + 1) * PI * 2
		var bounce_decay = pow(0.5, i)  # Each bounce is half as strong
		bounce_value += sin(progress * bounce_freq) * bounce_decay
	
	bounce_value *= bounce_intensity * (1.0 - progress)  # Fade out over time
	
	var bounce_scale = initial_scale + Vector2(bounce_value * 0.3, -bounce_value * 0.5)
	scale = bounce_scale

func animate_bounce_position(progress: float):
	# Small vertical bounce around the target position
	var bounce_offset = sin(progress * PI * 8) * bounce_intensity * 15 * (1.0 - progress)
	position = target_position + Vector2(0, bounce_offset)

# Custom easing function for natural unroll with slight bounce
func ease_out_bounce_custom(t: float) -> float:
	if t < 0.8:
		# Smooth acceleration for most of the unroll
		return t * t * (3.0 - 2.0 * t)
	else:
		# Small bounce at the end
		var bounce_t = (t - 0.8) / 0.2
		return 0.8 + 0.2 * (1.0 - pow(1.0 - bounce_t, 3))

# Optional: Function to reset the animation
func reset_animation():
	has_dropped = false
	position = start_position
	scale = Vector2(initial_scale.x, 0)
	
	await get_tree().create_timer(drop_delay).timeout
	animate_dropdown()

# Optional: Function to trigger dropdown manually
func trigger_dropdown():
	if not has_dropped:
		animate_dropdown()
