extends Area3D

@onready var spawn_position = %Stage3_Level2_Spawn

func _on_body_entered(body):
	if body.is_in_group("Player"):
		body.global_position = spawn_position.global_position


func _on_ready() -> void:
	%s3_level1_checkpoint.monitoring = false
