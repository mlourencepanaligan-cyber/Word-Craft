extends Area3D

@onready var spawn_position = %Stage1_Level3_Spawn


func _on_body_entered(body):
	if body.is_in_group("Player"):
		body.global_position = spawn_position.global_position
