extends Area3D

@onready var popup_manager := get_node("%Popups")
@onready var spawn_position = %s1_spawns_level3_layer10

func _ready() -> void:
	connect("body_entered", Callable(self, "_on_body_entered"))
	%s1_toLayer9.monitoring = false

func _on_body_entered(body: Node3D) -> void:
	if not body:
		return
	# Teleport player
	if body.is_in_group("Player"):
		body.global_position = spawn_position.global_position
	# Naomi enters → kill enemy8, start patrol for enemy9
	if body == %player_naomi:
		if %s1_enemy8:
			%s1_enemy8.die()
		if %s1_enemy9:
			%s1_enemy9.should_patrol = true
	# Show progression popup once
	if body.is_in_group("Player"):
		popup_manager.HideQuestion(9)
		popup_manager.HideAnswer(9)
