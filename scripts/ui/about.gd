extends Control


func _on_exit_btn_pressed() -> void:
	%About.visible = !%About.visible
	%Main_Menu_Buttons.visible = true
