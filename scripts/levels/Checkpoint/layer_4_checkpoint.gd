extends Area3D

@onready var spawn_position = %s1_spawns_level3_layer5

@onready var s1_toLayer4 = %s1_toLayer4

func _ready() -> void:
	connect("body_entered", Callable(self, "_on_body_entered"))
	s1_toLayer4.monitoring = false


func _on_body_entered(body: Node3D) -> void:
	if not body:
		return

	if body.is_in_group("Player"):
		body.global_position = spawn_position.global_position

	if body == %player_naomi:
		if %s1_enemy4:
			%s1_enemy4.die()
		if %s1_enemy5:
			%s1_enemy5.should_patrol = true
