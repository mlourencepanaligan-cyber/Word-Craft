extends Control

# UI Labels
@onready var points = %Points_Label
@onready var s1_noCollectedWords = %s1_noCollectedWords_Label
@onready var s2_noCollectedAffix = %s2_noCollectedAffix_Label
@onready var s3_noCollectedKey = %s3_noCollectedKey_Label
@onready var s1_noCorrectAns_Label = %s1_noCorrectAns_Label
@onready var s2_noCorrectAns_Label = %s2_noCorrectAns_Label
@onready var s3_noCorrectAns_Label = %s3_noCorrectAns_Label

# Checkpoints/Portals
@onready var checkpoint_Stage1_level1 = %s1_level1_checkpoint
@onready var checkpoint_Stage1_level2 = %s1_level2_checkpoint
@onready var checkpoint_Stage2_level1 = %s2_level1_checkpoint
@onready var checkpoint_Stage2_level2 = %s2_level2_checkpoint
@onready var checkpoint_Stage3_level1 = %s3_level1_checkpoint
@onready var checkpoint_Stage3_level2 = %s3_level2_checkpoint

# Stage 2 Layer Portals
@onready var s2_toLayer2 = %s2_toLayer2
@onready var s2_toLayer3 = %s2_toLayer3
@onready var s2_toLayer4 = %s2_toLayer4
@onready var s2_toLayer5 = %s2_toLayer5
@onready var s2_toLayer6 = %s2_toLayer6

# Stage 3 Layer Portals
@onready var s3_toLayer2 = %s3_toLayer2
@onready var s3_toLayer3 = %s3_toLayer3
@onready var s3_toLayer4 = %s3_toLayer4
@onready var s3_toLayer5 = %s3_toLayer5
@onready var s3_toLayer6 = %s3_toLayer6

# Targets
var stage1_collectible_targets = [10, 20]
var stage2_collectible_targets = [10, 20]
var stage3_collectible_targets = [10, 20]

# Unlock States
var stage1_levels_unlocked = [false, false]
var stage2_levels_unlocked = [false, false]
var stage3_levels_unlocked = [false, false]
var s1_portal_unlocked = [false, false]
var s2_portal_unlocked = [false, false]
var s3_portal_unlocked = [false, false]

func _ready():
	# Initialize all checkpoints as disabled
	disable_checkpoint(checkpoint_Stage1_level1, "Collision_toLevel2")
	disable_checkpoint(checkpoint_Stage1_level2, "Collision_toLevel3")
	disable_checkpoint(checkpoint_Stage2_level1, "Stage2_Collision_toLevel2")
	disable_checkpoint(checkpoint_Stage2_level2, "Stage2_Collision_toLevel3")
	disable_checkpoint(checkpoint_Stage3_level1, "Stage3_Collision_toLevel2")
	disable_checkpoint(checkpoint_Stage3_level2, "Stage3_Collision_toLevel3")
	
	# Connect to save system
	if GameSaveManager:
		GameSaveManager.load_completed.connect(_on_save_loaded)
	
	# Connect checkpoint signals
	if checkpoint_Stage1_level1:
		checkpoint_Stage1_level1.player_reached_checkpoint.connect(_on_checkpoint_reached)
	if checkpoint_Stage1_level2:
		checkpoint_Stage1_level2.player_reached_checkpoint.connect(_on_checkpoint_reached)
	
	_on_save_loaded()

func _process(_delta):
	update_labels()
	handle_stage_unlocks()
	handle_portal_unlocks()

# =============================================================================
# SAVE SYSTEM
# =============================================================================
func _on_save_loaded():
	var portal_data = GameSaveManager.load_portal_unlocks()
	s1_portal_unlocked = portal_data["s1"]
	s2_portal_unlocked = portal_data["s2"]
	s3_portal_unlocked = portal_data["s3"]
	
	apply_portal_states()
	update_labels()

func _on_checkpoint_reached(_checkpoint_name: String) -> void:
	update_labels()

func save_portal_states():
	GameSaveManager.save_portal_unlocks(s1_portal_unlocked, s2_portal_unlocked, s3_portal_unlocked)

# =============================================================================
# UI UPDATES
# =============================================================================
func update_labels():
	# --- include bonus points in total ---
	var total_points = (
		GameManager.s1_wordPoints
		+ GameManager.s2_affixPoints
		+ GameManager.s3_keyPoints
		+ GameManager.s1_questionPoints
		+ GameManager.s2_questionPoints
		+ GameManager.s3_questionPoints
		+ GameManager.bonus_points   # ✅ added bonus
	)
	
	if points:
		points.text = "%d" % total_points
	
	update_stage1_labels()
	update_stage2_labels()
	update_stage3_labels()


func update_stage1_labels():
	if s1_noCollectedWords:
		var target = stage1_collectible_targets[1] if stage1_levels_unlocked[0] else stage1_collectible_targets[0]
		s1_noCollectedWords.text = "%d / %d" % [GameManager.s1_noCollectedWord, target]
		s1_noCollectedWords.add_theme_color_override("font_color", Color(0, 1, 0) if GameManager.s1_noCollectedWord >= target else Color(1, 1, 1))
	
	if s1_noCorrectAns_Label:
		s1_noCorrectAns_Label.text = "%d / 10" % GameManager.s1_noCorrectAns
		s1_noCorrectAns_Label.add_theme_color_override("font_color", Color(0, 1, 0) if GameManager.s1_noCorrectAns >= 10 else Color(1, 1, 1))


func update_stage2_labels():
	if s2_noCollectedAffix:
		var target = stage2_collectible_targets[1] if stage2_levels_unlocked[0] else stage2_collectible_targets[0]
		s2_noCollectedAffix.text = "%d / %d" % [GameManager.s2_noCollectedAffix, target]
		s2_noCollectedAffix.add_theme_color_override("font_color", Color(0, 1, 0) if GameManager.s2_noCollectedAffix >= target else Color(1, 1, 1))
	
	if s2_noCorrectAns_Label:
		s2_noCorrectAns_Label.text = "%d / 10" % GameManager.s2_noCorrectAns
		s2_noCorrectAns_Label.add_theme_color_override("font_color", Color(0, 1, 0) if GameManager.s2_noCorrectAns >= 10 else Color(1, 1, 1))


func update_stage3_labels():
	if s3_noCollectedKey:
		var target = stage3_collectible_targets[1] if stage3_levels_unlocked[0] else stage3_collectible_targets[0]
		s3_noCollectedKey.text = "%d / %d" % [GameManager.s3_noCollectedKey, target]
		s3_noCollectedKey.add_theme_color_override("font_color", Color(0, 1, 0) if GameManager.s3_noCollectedKey >= target else Color(1, 1, 1))
	
	if s3_noCorrectAns_Label:
		s3_noCorrectAns_Label.text = "%d / 20" % GameManager.s3_noCorrectAns
		s3_noCorrectAns_Label.add_theme_color_override("font_color", Color(0, 1, 0) if GameManager.s3_noCorrectAns >= 20 else Color(1, 1, 1))

# =============================================================================
# PORTAL UNLOCKING
# =============================================================================
func handle_portal_unlocks():
	# Stage 1 Portals
	if GameManager.s1_noCollectedWord >= stage1_collectible_targets[0] and not s1_portal_unlocked[0]:
		unlock_portal(checkpoint_Stage1_level1, "Stage 1 Level 1 Portal")
		s1_portal_unlocked[0] = true
		save_portal_states()
	
	if GameManager.s1_noCollectedWord >= stage1_collectible_targets[1] and not s1_portal_unlocked[1]:
		unlock_portal(checkpoint_Stage1_level2, "Stage 1 Level 2 Portal")
		s1_portal_unlocked[1] = true
		save_portal_states()
	
	# Stage 2 Portals
	if GameManager.s2_noCollectedAffix >= stage2_collectible_targets[0] and not s2_portal_unlocked[0]:
		unlock_portal(checkpoint_Stage2_level1, "Stage 2 Level 1 Portal")
		s2_portal_unlocked[0] = true
		save_portal_states()
	
	if GameManager.s2_noCollectedAffix >= stage2_collectible_targets[1] and not s2_portal_unlocked[1]:
		unlock_portal(checkpoint_Stage2_level2, "Stage 2 Level 2 Portal")
		s2_portal_unlocked[1] = true
		save_portal_states()
	
	# Stage 3 Portals
	if GameManager.s3_noCollectedKey >= stage3_collectible_targets[0] and not s3_portal_unlocked[0]:
		unlock_portal(checkpoint_Stage3_level1, "Stage 3 Level 1 Portal")
		s3_portal_unlocked[0] = true
		save_portal_states()
	
	if GameManager.s3_noCollectedKey >= stage3_collectible_targets[1] and not s3_portal_unlocked[1]:
		unlock_portal(checkpoint_Stage3_level2, "Stage 3 Level 2 Portal")
		s3_portal_unlocked[1] = true
		save_portal_states()

func unlock_portal(portal: Node, portal_name: String):
	if portal:
		await get_tree().create_timer(4.0).timeout
		portal.monitoring = true
		portal.visible = true
		show_unlock_notification(portal_name)

func apply_portal_states():
	if s1_portal_unlocked[0] and checkpoint_Stage1_level1:
		checkpoint_Stage1_level1.monitoring = true
		checkpoint_Stage1_level1.visible = true
	if s1_portal_unlocked[1] and checkpoint_Stage1_level2:
		checkpoint_Stage1_level2.monitoring = true
		checkpoint_Stage1_level2.visible = true
	
	if s2_portal_unlocked[0] and checkpoint_Stage2_level1:
		checkpoint_Stage2_level1.monitoring = true
		checkpoint_Stage2_level1.visible = true
	if s2_portal_unlocked[1] and checkpoint_Stage2_level2:
		checkpoint_Stage2_level2.monitoring = true
		checkpoint_Stage2_level2.visible = true
	
	if s3_portal_unlocked[0] and checkpoint_Stage3_level1:
		checkpoint_Stage3_level1.monitoring = true
		checkpoint_Stage3_level1.visible = true
	if s3_portal_unlocked[1] and checkpoint_Stage3_level2:
		checkpoint_Stage3_level2.monitoring = true
		checkpoint_Stage3_level2.visible = true

# =============================================================================
# STAGE UNLOCKING
# =============================================================================
func handle_stage_unlocks():
	handle_stage2_layers()
	handle_stage3_layers()
	handle_level_unlocks()

func handle_stage2_layers():
	if GameManager.s2_noCorrectAns >= 2:
		if s2_toLayer2:
			s2_toLayer2.monitoring = true
			s2_toLayer2.visible = true
		await get_tree().create_timer(4.0).timeout
		var layer1 = get_node_or_null("%Layer1")
		if layer1:
			layer1.visible = false
	
	if GameManager.s2_noCorrectAns >= 4:
		if s2_toLayer3:
			s2_toLayer3.monitoring = true
			s2_toLayer3.visible = true
		await get_tree().create_timer(4.0).timeout
		var layer2 = get_node_or_null("%Layer2")
		if layer2:
			layer2.visible = false
	
	if GameManager.s2_noCorrectAns >= 6:
		if s2_toLayer4:
			s2_toLayer4.monitoring = true
			s2_toLayer4.visible = true
		await get_tree().create_timer(4.0).timeout
		var layer3 = get_node_or_null("%Layer3")
		if layer3:
			layer3.visible = false
	
	if GameManager.s2_noCorrectAns >= 8:
		if s2_toLayer5:
			s2_toLayer5.monitoring = true
			s2_toLayer5.visible = true
		await get_tree().create_timer(4.0).timeout
		var layer4 = get_node_or_null("%Layer4")
		if layer4:
			layer4.visible = false
	
	if GameManager.s2_noCorrectAns >= 10:
		if s2_toLayer6:
			s2_toLayer6.monitoring = true
			s2_toLayer6.visible = true
		await get_tree().create_timer(4.0).timeout
		var layer5 = get_node_or_null("%Layer5")
		if layer5:
			layer5.visible = false


func handle_stage3_layers():
	if GameManager.s3_noCorrectAns >= 4 and s3_toLayer2:
		s3_toLayer2.monitoring = true
		s3_toLayer2.visible = true
	
	if GameManager.s3_noCorrectAns >= 8 and s3_toLayer3:
		s3_toLayer3.monitoring = true
		s3_toLayer3.visible = true
	
	if GameManager.s3_noCorrectAns >= 12 and s3_toLayer4:
		s3_toLayer4.monitoring = true
		s3_toLayer4.visible = true
	
	if GameManager.s3_noCorrectAns >= 16 and s3_toLayer5:
		s3_toLayer5.monitoring = true
		s3_toLayer5.visible = true
	
	if GameManager.s3_noCorrectAns >= 20 and s3_toLayer6:
		s3_toLayer6.monitoring = true
		s3_toLayer6.visible = true

func handle_level_unlocks():
	if GameManager.s1_noCollectedWord >= stage1_collectible_targets[0] and not stage1_levels_unlocked[0]:
		unlock_level(0, checkpoint_Stage1_level1, "Collision_toLevel2", "Stage 1 Level 2", stage1_levels_unlocked)
	
	if GameManager.s1_noCollectedWord >= stage1_collectible_targets[1] and not stage1_levels_unlocked[1]:
		unlock_level(1, checkpoint_Stage1_level2, "Collision_toLevel3", "Stage 1 Level 3", stage1_levels_unlocked)
	
	if GameManager.s2_noCollectedAffix >= stage2_collectible_targets[0] and not stage2_levels_unlocked[0]:
		unlock_level(0, checkpoint_Stage2_level1, "Stage2_Collision_toLevel2", "Stage 2 Level 2", stage2_levels_unlocked)
	
	if GameManager.s2_noCollectedAffix >= stage2_collectible_targets[1] and not stage2_levels_unlocked[1]:
		unlock_level(1, checkpoint_Stage2_level2, "Stage2_Collision_toLevel3", "Stage 2 Level 3", stage2_levels_unlocked)
	
	if GameManager.s3_noCollectedKey >= stage3_collectible_targets[0] and not stage3_levels_unlocked[0]:
		unlock_level(0, checkpoint_Stage3_level1, "Stage3_Collision_toLevel2", "Stage 3 Level 2", stage3_levels_unlocked)
	
	if GameManager.s3_noCollectedKey >= stage3_collectible_targets[1] and not stage3_levels_unlocked[1]:
		unlock_level(1, checkpoint_Stage3_level2, "Stage3_Collision_toLevel3", "Stage 3 Level 3", stage3_levels_unlocked)

func unlock_level(index: int, checkpoint: Node, collider_name: String, level_name: String, levels_array: Array):
	if checkpoint:
		checkpoint.monitoring = true
		checkpoint.visible = true
		
		var collider = checkpoint.get_node_or_null(collider_name)
		if collider:
			collider.disabled = false
		
		levels_array[index] = true
		show_unlock_notification(level_name)

# =============================================================================
# CHECKPOINT MANAGEMENT
# =============================================================================
func disable_checkpoint(checkpoint: Node, collider_name: String):
	if checkpoint:
		checkpoint.monitoring = false
		checkpoint.visible = false
		
		var collider = checkpoint.get_node_or_null(collider_name)
		if collider:
			collider.disabled = true

func lock_stage1_level2():
	disable_checkpoint(checkpoint_Stage1_level1, "Collision_toLevel2")
	stage1_levels_unlocked[0] = false

func lock_stage1_level3():
	disable_checkpoint(checkpoint_Stage1_level2, "Collision_toLevel3")
	stage1_levels_unlocked[1] = false

func lock_stage2_level2():
	disable_checkpoint(checkpoint_Stage2_level1, "Stage2_Collision_toLevel2")
	stage2_levels_unlocked[0] = false

func lock_stage2_level3():
	disable_checkpoint(checkpoint_Stage2_level2, "Stage2_Collision_toLevel3")
	stage2_levels_unlocked[1] = false

func lock_stage3_level2():
	disable_checkpoint(checkpoint_Stage3_level1, "Stage3_Collision_toLevel2")
	stage3_levels_unlocked[0] = false

func lock_stage3_level3():
	disable_checkpoint(checkpoint_Stage3_level2, "Stage3_Collision_toLevel3")
	stage3_levels_unlocked[1] = false

# =============================================================================
# RESET FUNCTIONS
# =============================================================================
func reset_unlock_states():
	stage1_levels_unlocked = [false, false]
	stage2_levels_unlocked = [false, false]
	stage3_levels_unlocked = [false, false]
	s1_portal_unlocked = [false, false]
	s2_portal_unlocked = [false, false]
	s3_portal_unlocked = [false, false]
	
	disable_checkpoint(checkpoint_Stage1_level1, "Collision_toLevel2")
	disable_checkpoint(checkpoint_Stage1_level2, "Collision_toLevel3")
	disable_checkpoint(checkpoint_Stage2_level1, "Stage2_Collision_toLevel2")
	disable_checkpoint(checkpoint_Stage2_level2, "Stage2_Collision_toLevel3")
	disable_checkpoint(checkpoint_Stage3_level1, "Stage3_Collision_toLevel2")
	disable_checkpoint(checkpoint_Stage3_level2, "Stage3_Collision_toLevel3")
	
	save_portal_states()

# =============================================================================
# NOTIFICATIONS
# =============================================================================
func show_unlock_notification(level_name: String):
	print("Unlocked: " + level_name)
