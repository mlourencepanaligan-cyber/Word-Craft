extends BaseCheckpoint

@onready var checkpoint_spawn = %Stage2_Level2_Spawn

func _ready():
	stage = 2
	level = 2
	super._ready()

func on_checkpoint_reached(body: Node3D):
	# Panel updates for Stage 2 Level 2
	%ProgressionPanelToStage2.visible = false
	%s1_noCollectedWord_Panel.visible = false
	%s1_noCorrectAns_Panel.visible = false
	%s2_noCollectedAffix_Panel.visible = true
	%s2_noCorrectAns_Panel.visible = false
	%s3_noCollectedKey_Panel.visible = false
	%s3_noCorrectAns_Panel.visible = false
	
	# Inventory Panels for Stage 2 Level 2
	%s1_collected_inv_panel_set1.visible = false
	%s1_collected_inv_panel_set2.visible = false
	%s1_answered_inv_panel_set1.visible = false
	%s1_answered_inv_panel_set2.visible = false
	%s2_collected_inv_panel_set1.visible = true
	%s2_answered_inv_panel_set1.visible = false
	%s2_answered_inv_panel_set2.visible = false
	%s3_collected_inv_panel_set1.visible = false
	%s3_collected_inv_panel_set2.visible = false
	%s3_answered_inv_panel_set1.visible = false
	%s3_answered_inv_panel_set2.visible = false
	
	# Update respawn position
	var original_spawn = get_node_or_null("%Stage1_Level1_Spawn")
	if original_spawn and checkpoint_spawn:
		original_spawn.global_position = checkpoint_spawn.global_position
