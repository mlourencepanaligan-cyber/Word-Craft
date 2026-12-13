extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_to_q_2_btn_pressed() -> void:
	%Layer1_CorrectAns1.visible = !%Layer1_CorrectAns1.visible
	%Layer1_Question2.visible = !%Layer1_Question2.visible
