extends Area3D

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("Player"):
		%craftBtn5.visible = true

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("Player"):
		# Check if any player is still inside this area
		var any_player_inside := false
		for player in get_tree().get_nodes_in_group("Player"):
			if self.get_overlapping_bodies().has(player):
				any_player_inside = true
				break

		# Only hide if all players have left the area
		if not any_player_inside:
			%craftBtn5.visible = false
			%L5_RootWord.visible = false
			%L5_Question.visible = false
