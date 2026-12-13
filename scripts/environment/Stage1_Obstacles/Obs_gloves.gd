extends Area3D

@onready var anim = $"../../AnimationPlayer"
var player_was_inside := false  # prevent re-triggering every frame

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	var anim_data = anim.get_animation("Stylized Boxing GloveAction")
	if anim_data:
		anim_data.loop = true
		anim.play("Stylized Boxing GloveAction")

func _on_body_entered(body):
	if body.is_in_group("Player") and not player_was_inside:
		player_was_inside = true
		if body.has_method("apply_slipback"):
			body.apply_slipback(global_position)

func _on_body_exited(body):
	if body.is_in_group("Player"):
		player_was_inside = false
