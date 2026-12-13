extends Area3D

@export var chest_number: int = 1  # Set this in the inspector for each chest

@onready var chest_anim = $"../../AnimationPlayer"

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("Player"):
		if body.heldObject and is_instance_valid(body.heldObject):
			var held_key_name = body.heldObject.name
			
			# Check if holding Set1 key
			if held_key_name.begins_with("set1_choices_key"):
				var chest_btn = get_node_or_null("%chestBtn" + str(chest_number))
				var chest_label = get_node_or_null("%Set1_Label_Chest" + str(chest_number))
				
				if chest_btn:
					chest_btn.visible = true
				if chest_label:
					chest_label.visible = true
			
			# Check if holding Set2 key
			elif held_key_name.begins_with("set2_choices_key"):
				var chest_btn = get_node_or_null("%chestBtn" + str(chest_number))
				var chest_label = get_node_or_null("%Set2_Label_Chest" + str(chest_number))
				
				if chest_btn:
					chest_btn.visible = true
				if chest_label:
					chest_label.visible = true

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("Player"):
		var any_player_inside := false
		for player in get_tree().get_nodes_in_group("Player"):
			if get_overlapping_bodies().has(player):
				any_player_inside = true
				break
		
		if not any_player_inside:
			var chest_btn = get_node_or_null("%chestBtn" + str(chest_number))
			var set1_label = get_node_or_null("%Set1_Label_Chest" + str(chest_number))
			var set2_label = get_node_or_null("%Set2_Label_Chest" + str(chest_number))
			
			if chest_btn:
				chest_btn.visible = false
			if set1_label:
				set1_label.visible = false
			if set2_label:
				set2_label.visible = false
