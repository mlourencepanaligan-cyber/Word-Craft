extends BaseCheckpoint

func _ready():
	monitoring = false
	stage = 1
	level = 1
	super._ready()

func on_checkpoint_reached(body: Node3D):
	%LabelTexture.update_label_visibility()
