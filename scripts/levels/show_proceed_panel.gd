extends Area3D

func _on_body_entered(body: Node3D) -> void:
		%ProgressionPanelToStage2.visible = true
		Popups.HideQuestion(10)
		Popups.HideAnswer(10)
		Popups.HideSet2_Question(10)
		Popups.HideSet2_Answer(10)
		Popups.HideAllPopups()
		%Timer_Panel.visible = false
