extends Area3D

@onready var spawn_position = %s1_spawns_level3_layer3

@onready var s1_to_layer2: Area3D = %s1_toLayer2

func _ready() -> void:
	connect("body_entered", Callable(self, "_on_body_entered"))
	if s1_to_layer2:
		s1_to_layer2.monitoring = false


func _on_body_entered(body: Node3D) -> void:
	if not body:
		return

	if body.is_in_group("Player"):
		body.global_position = spawn_position.global_position

	if body == %player_naomi:
		if %s1_enemy2:
			%s1_enemy2.die()
		if %s1_enemy3:
			%s1_enemy3.should_patrol = true
