extends TextureButton

func _on_back_button_pressed() -> void:
	%Settings.visible = !%Settings.visible
	%Main_Menu_Buttons.visible = true
