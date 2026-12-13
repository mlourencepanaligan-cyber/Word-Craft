extends Area3D

@onready var spawn_position = %s3_spawns_level3_layer4
@onready var player := get_tree().get_first_node_in_group("Player")

func _ready() -> void:
	connect("body_entered", Callable(self, "_on_body_entered"))
	%s3_toLayer4.monitoring = false

func _on_body_entered(body: Node3D) -> void:
	if not body:
		return

	if body.is_in_group("Player"):
		player.global_position = spawn_position.global_position

	if body == %player_naomi:
		if %s3_enemy3:
			%s3_enemy3.die()
		if %s3_enemy4:
			%s3_enemy4.should_patrol = true
