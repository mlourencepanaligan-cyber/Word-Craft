extends Control

@onready var spawn_position = %Stage2_Level1_Spawn

func _on_proceed_btn_pressed() -> void:
	var players = get_tree().get_nodes_in_group("Player")
	for player in players:
		player.global_position = spawn_position.global_position
	%ProgressionPanelToStage2.visible = false
