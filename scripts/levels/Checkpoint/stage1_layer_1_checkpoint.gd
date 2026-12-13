extends Area3D

@onready var spawn_position = %s1_spawns_level3_layer2

@onready var s1_to_layer2 = %s1_toLayer2

func _ready() -> void:
	connect("body_entered", Callable(self, "_on_body_entered"))
	s1_to_layer2.monitoring = false


func _on_body_entered(body: Node3D) -> void:
	if not body:
		return

	if body.is_in_group("Player"):
		body.global_position = spawn_position.global_position

		if %s1_enemy2:
			%s1_enemy2.should_patrol = true
