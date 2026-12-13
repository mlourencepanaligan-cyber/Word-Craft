extends Area3D

@onready var spawn_position = %s3_spawns_level3_layer5


func _on_body_entered(body):
	if body.is_in_group("Player"):
		body.global_position = spawn_position.global_position


func _on_ready() -> void:
	%s3_toLayer5.monitoring = false
