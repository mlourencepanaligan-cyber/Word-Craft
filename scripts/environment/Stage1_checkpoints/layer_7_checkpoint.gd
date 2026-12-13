extends Area3D

@onready var popup_manager := get_node("%Popups")
@onready var spawn_position = %s1_spawns_level3_layer8

func _ready() -> void:
	connect("body_entered", Callable(self, "_on_body_entered"))
	%s1_toLayer7.monitoring = false

func _on_body_entered(body: Node3D) -> void:
	if not body:
		return
	# Teleport player
	if body.is_in_group("Player"):
		body.global_position = spawn_position.global_position
	# Naomi enters → kill enemy6, start patrol for enemy7
	if body == %player_naomi:
		if %s1_enemy6:
			%s1_enemy6.die()
		if %s1_enemy7:
			%s1_enemy7.should_patrol = true
	# Show progression popup
	if body.is_in_group("Player"):
		popup_manager.HideQuestion(7)
		popup_manager.HideAnswer(7)
