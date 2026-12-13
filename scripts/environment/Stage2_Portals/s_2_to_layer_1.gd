extends Area3D

@onready var spawn_position = %Stage2_Level3_Spawn

func _on_body_entered(body: Node3D) -> void:
	if not body:
		return

	if body.is_in_group("Player"):
		body.global_position = spawn_position.global_position

	if body:
		if %s2_enemy1:
			%s2_enemy1.should_patrol = true



func _on_ready() -> void:
	%s2_toLayer1.monitoring = false
