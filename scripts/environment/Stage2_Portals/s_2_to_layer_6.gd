extends Area3D

@onready var spawn_position = %s2_spawns_level3_layer6

func _ready() -> void:
	connect("body_entered", Callable(self, "_on_body_entered"))
	%s2_toLayer6.monitoring = false

func _on_body_entered(body: Node3D) -> void:
	if not body:
		return

	if body.is_in_group("Player"):
		body.global_position = spawn_position.global_position

	if body == %player_naomi:
		if %s2_enemy5:
			%s2_enemy5.die()
		if %s2_enemy6:
			%s2_enemy6.should_patrol = true
