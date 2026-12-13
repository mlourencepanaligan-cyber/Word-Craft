extends Area3D

@onready var spawn_position = %s2_spawns_level3_layer2

func _ready() -> void:
	connect("body_entered", Callable(self, "_on_body_entered"))
	%s2_toLayer2.monitoring = false

func _on_body_entered(body: Node3D) -> void:
	if not body:
		return

	if body.is_in_group("Player"):
		body.global_position = spawn_position.global_position

	if body:
		if %s2_enemy2:
			%s2_enemy2.should_patrol = true
