extends Area3D

@onready var popup_manager := get_node("%Popups")
@onready var spawn_position = %s1_spawns_level3_layer9

func _ready() -> void:
	connect("body_entered", Callable(self, "_on_body_entered"))
	%s1_toLayer8.monitoring = false

func _on_body_entered(body: Node3D) -> void:
	if not body:
		return
	# Teleport player
	if body.is_in_group("Player"):
		body.global_position = spawn_position.global_position
	# Naomi enters → kill enemy7, start patrol for enemy8
	if body == %player_naomi:
		if %s1_enemy7:
			%s1_enemy7.die()
		if %s1_enemy8:
			%s1_enemy8.should_patrol = true
	# Show progression popup once
	if body.is_in_group("Player"):
		popup_manager.HideQuestion(8)
		popup_manager.HideAnswer(8)
