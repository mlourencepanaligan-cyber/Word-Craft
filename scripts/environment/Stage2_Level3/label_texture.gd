extends TextureRect

func _ready() -> void:
	update_label_visibility()

# Call this whenever stage or level changes
func update_label_visibility() -> void:
	var stage = GameSaveManager.load_current_stage()
	var level = GameSaveManager.load_current_level()

	# Hide all labels first
	hide_all_labels()

	match stage:
		1:
			if level in [1, 2]:
				show_label("%s1_noCollectedWords_Label")
			elif level == 3:
				show_label("%s1_noCorrectAns_Label")

		2:
			if level in [1, 2]:
				show_label("%s2_noCollectedAffix_Label")
			elif level == 3:
				show_label("%s2_noCorrectAns_Label")

		3:
			if level in [1, 2]:
				show_label("%s3_noCollectedKey_Label")
			elif level == 3:
				show_label("%s3_noCorrectAns_Label")

func hide_all_labels() -> void:
	var labels = [
		"%s1_noCollectedWords_Label",
		"%s1_noCorrectAns_Label",
		"%s2_noCollectedAffix_Label",
		"%s2_noCorrectAns_Label",
		"%s3_noCollectedKey_Label",
		"%s3_noCorrectAns_Label"
	]

	for label_path in labels:
		var label = get_node_or_null(label_path)
		if label:
			label.visible = false

func show_label(label_path: String) -> void:
	var label = get_node_or_null(label_path)
	if label:
		label.visible = true
