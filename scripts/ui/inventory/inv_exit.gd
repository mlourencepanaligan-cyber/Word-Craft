extends TouchScreenButton

func _on_pressed() -> void:
	Popups.HideWord1()
	Popups.HideWord2()
	%inv_exit.visible = false
