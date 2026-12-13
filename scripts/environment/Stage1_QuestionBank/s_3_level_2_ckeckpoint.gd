extends BaseCheckpoint

@onready var checkpoint_spawn = %Stage3_Level2_Spawn

func _ready():
	stage = 3
	level = 2
	super._ready()
	connect("body_entered", Callable(self, "_on_body_entered"))

func on_checkpoint_reached(body: Node3D):
	# Update respawn position
	var original_spawn = get_node_or_null("%Stage1_Level1_Spawn")
	if original_spawn and checkpoint_spawn:
		original_spawn.global_position = checkpoint_spawn.global_position
