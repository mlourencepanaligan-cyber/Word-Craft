extends Control

func _on_new_game_btn_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/new_game_screen.tscn")

func _on_continue_btn_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/Stage1_Gameplay.tscn")

func _on_leaderboards_btn_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/leader_boards_screen.tscn")

func _on_settings_btn_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/settings_screen.tscn")

func _on_about_btn_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/about_screen.tscn")

func _on_exit_button_pressed() -> void:
	get_tree().quit()
