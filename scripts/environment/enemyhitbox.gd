extends Area3D

@onready var anim = $"../AnimationPlayer"
@export var enemy: NodePath

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("Player"):
		if anim and anim.has_animation("Death_A"):
			anim.play("Death_A")

		var enemy_node = get_node_or_null(enemy)
		if enemy_node and enemy_node.has_method("die"):
			enemy_node.die()
