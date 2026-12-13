extends Area3D

@onready var anim = $"../AnimationPlayer"
var player_was_inside := false

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	# Duplicate and reverse animation
	if not anim.has_animation("spinnerAction_001_reverse"):
		var original = anim.get_animation("spinnerAction_001")
		if original:
			var reversed = original.duplicate()
			reversed.resource_name = "spinnerAction_001_reverse"
			reverse_animation_tracks(reversed)
			reversed.loop = true
			anim.add_animation("spinnerAction_001_reverse", reversed)

	anim.play("spinnerAction_001")

func _on_body_entered(body):
	if body.is_in_group("Player") and not player_was_inside:
		player_was_inside = true
		anim.play("spinnerAction_001")

		if body.has_method("apply_slipback"):
			body.apply_slipback(global_position)

func _on_body_exited(body):
	if body.is_in_group("Player"):
		player_was_inside = false
		anim.play("spinnerAction_001_reverse")

# Reverse all tracks in the animation
func reverse_animation_tracks(animation: Animation):
	var length = animation.length
	for i in animation.get_track_count():
		var key_count = animation.track_get_key_count(i)
		var times = []
		var values = []
		for k in range(key_count):
			times.append(animation.track_get_key_time(i, k))
			values.append(animation.track_get_key_value(i, k))
		animation.track_remove_keys(i)
		for k in range(key_count):
			var reversed_time = length - times[k]
			animation.track_insert_key(i, reversed_time, values[k])
