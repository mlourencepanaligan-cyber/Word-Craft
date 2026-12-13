extends Area3D

@onready var player := get_tree().get_first_node_in_group("Player")
@onready var popup_manager = get_node("%Popups")

func _on_body_entered(body):
	if body.is_in_group("Player"):
		popup_manager.HideQuestion(8)
		popup_manager.HideAnswer(8)    
		popup_manager.ShowQuestion(9)  
