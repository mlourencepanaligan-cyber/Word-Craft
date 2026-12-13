extends BaseCheckpoint

func _ready():
	stage = 1
	level = 2
	super._ready()

func on_checkpoint_reached(body: Node3D):
	# Show/hide panels based on current stage
	if stage == 1:
		%s1_noCollectedWord_Panel.visible = true
		%s1_noCorrectAns_Panel.visible = false
	elif stage == 2:
		%s2_noCollectedAffix_Panel.visible = true
		%s2_noCorrectAns_Panel.visible = false
	elif stage == 3:
		%s3_noCollectedKey_Panel.visible = true
		%s3_noCorrectAns_Panel.visible = false
