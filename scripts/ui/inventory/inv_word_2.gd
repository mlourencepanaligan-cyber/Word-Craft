extends TouchScreenButton


func _on_pressed() -> void:
	Popups.ShowWord2()
	%inv_exit.visible = true
