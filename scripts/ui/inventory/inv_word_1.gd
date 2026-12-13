extends TouchScreenButton

func _on_pressed() -> void:
	%inv_exit.visible = true
	Popups.ShowWord1()
	
