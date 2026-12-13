extends Control

func _on_btn_start_pressed() -> void:
	%Main_Menu_Buttons.visible = false
	%Start_Game.visible = true


func _on_btn_leaderboards_pressed() -> void:
	%Main_Menu_Buttons.visible = false
	%LeaderBoard.visible = true


func _on_btn_settings_pressed() -> void:
	%Main_Menu_Buttons.visible = false
	%Settings.visible = true


func _on_btn_about_pressed() -> void:
	%Main_Menu_Buttons.visible = false
	%About.visible = true
