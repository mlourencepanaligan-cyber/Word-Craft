extends Control

# Table for Prefix and Suffix (10 rows)
@onready var affix_table_labels = {
	1: {"prefix": %s1_Affix_Prefix_Row1, "suffix": %s1_Affix_Suffix_Row1},
	2: {"prefix": %s1_Affix_Prefix_Row2, "suffix": %s1_Affix_Suffix_Row2},
	3: {"prefix": %s1_Affix_Prefix_Row3, "suffix": %s1_Affix_Suffix_Row3},
	4: {"prefix": %s1_Affix_Prefix_Row4, "suffix": %s1_Affix_Suffix_Row4},
	5: {"prefix": %s1_Affix_Prefix_Row5, "suffix": %s1_Affix_Suffix_Row5},
	6: {"prefix": %s1_Affix_Prefix_Row6, "suffix": %s1_Affix_Suffix_Row6},
	7: {"prefix": %s1_Affix_Prefix_Row7, "suffix": %s1_Affix_Suffix_Row7},
	8: {"prefix": %s1_Affix_Prefix_Row8, "suffix": %s1_Affix_Suffix_Row8},
	9: {"prefix": %s1_Affix_Prefix_Row9, "suffix": %s1_Affix_Suffix_Row9},
	10: {"prefix": %s1_Affix_Prefix_Row10, "suffix": %s1_Affix_Suffix_Row10}
}

# Track current row index
var affix_row_index := 1

func _ready():
	clear_all_labels()
	load_collected_affixes()
	apply_label_alignment()

func clear_all_labels():
	for row in affix_table_labels.values():
		row["prefix"].text = ""
		row["suffix"].text = ""

func load_collected_affixes():
	if not GameSaveManager or not GameSaveManager.has_loaded_slot():
		return

	affix_row_index = 1
	var collected_items = GameSaveManager.game_data.get("collected_items", {})
	var collected_affixes = []

	for item_id in collected_items.keys():
		var set_ref: Dictionary
		var affix_number := -1

		if item_id.begins_with("set1_affix_"):
			set_ref = WordData.SET1_AFFIXES
			affix_number = int(item_id.substr(11))
		elif item_id.begins_with("set2_affix_"):
			set_ref = WordData.SET2_AFFIXES
			affix_number = int(item_id.substr(11))
		else:
			continue

		if affix_number >= 1 and set_ref.has(affix_number):
			collected_affixes.append({"set": set_ref, "number": affix_number})

	# Sort to keep consistent order
	collected_affixes.sort_custom(func(a, b): return a["number"] < b["number"])

	for entry in collected_affixes:
		add_affix_to_table(entry["set"], entry["number"])

func add_affix_to_table(set_ref: Dictionary, affix_number: int):
	if not set_ref.has(affix_number):
		push_error("Affix number %d not found in set_ref" % affix_number)
		return

	if affix_row_index > 10:
		push_warning("Affix table is full!")
		return

	var affix_data = set_ref[affix_number]
	var row = affix_table_labels[affix_row_index]
	
	row["prefix"].text = affix_data.get("prefix", "")
	row["suffix"].text = affix_data.get("suffix", "")
	
	affix_row_index += 1

func refresh_collection():
	clear_all_labels()
	load_collected_affixes()

# Fix column alignment for all labels
func apply_label_alignment():
	var fixed_width := 180
	for row in affix_table_labels.values():
		for label in row.values():
			label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			label.custom_minimum_size.x = fixed_width
			label.autowrap_mode = TextServer.AUTOWRAP_OFF
			label.clip_text = true  # prevents text from overflowing
