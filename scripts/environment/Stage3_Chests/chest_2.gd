extends Area3D

@onready var chest_anim = $"../../AnimationPlayer"

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("Player"):
		if body.heldObject and is_instance_valid(body.heldObject) and body.heldObject.name.begins_with("set1_choices_key"):
			%chestBtn2.visible = true
			%Set1_Label_Chest2.visible = true

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("Player"):
		var any_player_inside := false
		for player in get_tree().get_nodes_in_group("Player"):
			if self.get_overlapping_bodies().has(player):
				any_player_inside = true
				break
		
		if not any_player_inside:
			%chestBtn2.visible = false
			%Set1_Label_Chest2.visible = false
