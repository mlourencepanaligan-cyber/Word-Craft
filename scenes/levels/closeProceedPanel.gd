extends BaseCheckpoint

@export var lesson_stage: int = 1
@onready var stage2_spawn = %Stage2_Level1_Spawn
var lesson_unlocked: bool = false

func _ready():
	stage = 2
	level = 1
	super._ready()
	_check_if_unlocked()

func _check_if_unlocked():
	if GameSaveManager and GameSaveManager.is_lesson_unlocked(lesson_stage):
		lesson_unlocked = true
		
func _unlock_lesson():
	var lesson_manager = get_tree().get_first_node_in_group("LessonVideoManager")
	if lesson_manager and lesson_manager.has_method("unlock_lesson"):
		lesson_manager.unlock_lesson(lesson_stage)
		lesson_unlocked = true
		print("Unlocked Lesson %d" % lesson_stage)

func on_checkpoint_reached(body: Node3D):
	%LabelTexture.update_label_visibility()
	%ProgressionPanelToStage2.visible = false
	GameUi.reset_stage2_layers()

	# Update spawn position (if needed for your system)
	var original_spawn = get_node_or_null("%Stage1_Level1_Spawn")
	if original_spawn and stage2_spawn:
		original_spawn.global_position = stage2_spawn.global_position
