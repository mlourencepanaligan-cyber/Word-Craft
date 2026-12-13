extends Area3D
class_name BaseCheckpoint

@export var stage: int = 1
@export var level: int = 1

func _ready():
	connect("body_entered", Callable(self, "_on_body_entered"))
	connect("body_exited", Callable(self, "_on_body_exited"))

# Add this to BaseCheckpoint.gd in the _on_body_entered function
func _on_body_entered(body: Node3D) -> void:
	if not body.is_in_group("Player"):
		return
	
	# Save current stage and level
	GameSaveManager.save_current_stage(stage)
	GameSaveManager.save_current_level(level)
	GameSaveManager.save_game_data()
	
	# Update RespawnButton's current stage/level
	var respawn_button = get_tree().get_first_node_in_group("RespawnButton")
	if respawn_button:
		respawn_button.current_stage = stage
		respawn_button.current_level = level
	
	print("SAVED: Stage %d, Level %d" % [stage, level])
	
	# Call custom logic for each checkpoint
	on_checkpoint_reached(body)

func _on_body_exited(body: Node3D) -> void:
	if not body.is_in_group("Player"):
		return
	on_checkpoint_exited(body)

# Override these in child classes for specific checkpoint behavior
func on_checkpoint_reached(body: Node3D):
	pass

func on_checkpoint_exited(body: Node3D):
	pass
