extends Area3D

signal player_reached_checkpoint

@onready var spawn_position: Node3D = %Stage1_Level2_Spawn

func _ready() -> void:
	# Disable itself until Control script enables it
	monitoring = false
	visible = false

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("Player"):
		# Emit signal so Control node can update UI and unlock states
		emit_signal("player_reached_checkpoint", self.name)

		# Move player to spawn point
		if spawn_position:
			body.global_position = spawn_position.global_position
