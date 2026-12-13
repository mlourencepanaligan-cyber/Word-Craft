extends Control

@onready var spawn_position = %Stage3_Level1_Spawn

func _on_proceed_btntolvl_3_pressed() -> void:
	var players = get_tree().get_nodes_in_group("Player")
	for player in players:
		player.global_position = spawn_position.global_position
	%ProgressionPanelToStage3.visible = false
