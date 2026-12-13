extends Area3D

@onready var popup_manager = get_node("%Popups")

func _on_body_entered(body):
	if body.is_in_group("Player"):
		popup_manager.HideSet2_Question(9)
		popup_manager.HideSet2_Answer(9)    
		popup_manager.ShowSet2_Question(10)  
