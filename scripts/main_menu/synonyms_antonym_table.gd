extends Control

# Table 1 - Synonyms (10 rows)
@onready var synonyms_table_labels = {
	1: {"word": %s3_Synonyms_CollectedKey_Column1__Row1, "synonym": %s3_Synonyms_SynonymWord_Column2__Row1},
	2: {"word": %s3_Synonyms_CollectedKey_Column1__Row2, "synonym": %s3_Synonyms_SynonymWord_Column2__Row2},
	3: {"word": %s3_Synonyms_CollectedKey_Column1__Row3, "synonym": %s3_Synonyms_SynonymWord_Column2__Row3},
	4: {"word": %s3_Synonyms_CollectedKey_Column1__Row4, "synonym": %s3_Synonyms_SynonymWord_Column2__Row4},
	5: {"word": %s3_Synonyms_CollectedKey_Column1__Row5, "synonym": %s3_Synonyms_SynonymWord_Column2__Row5},
	6: {"word": %s3_Synonyms_CollectedKey_Column1__Row6, "synonym": %s3_Synonyms_SynonymWord_Column2__Row6},
	7: {"word": %s3_Synonyms_CollectedKey_Column1__Row7, "synonym": %s3_Synonyms_SynonymWord_Column2__Row7},
	8: {"word": %s3_Synonyms_CollectedKey_Column1__Row8, "synonym": %s3_Synonyms_SynonymWord_Column2__Row8},
	9: {"word": %s3_Synonyms_CollectedKey_Column1__Row9, "synonym": %s3_Synonyms_SynonymWord_Column2__Row9},
	10: {"word": %s3_Synonyms_CollectedKey_Column1__Row10, "synonym": %s3_Synonyms_SynonymWord_Column2__Row10}
}

# Table 2 - Antonyms (10 rows)
@onready var antonyms_table_labels = {
	1: {"word": %s3_Synonyms_CollectedKeySet2_Column1__Row1, "antonym": %s3_Synonyms_AntonymWord_Column2__Row1},
	2: {"word": %s3_Synonyms_CollectedKeySet2_Column1__Row2, "antonym": %s3_Synonyms_AntonymWord_Column2__Row2},
	3: {"word": %s3_Synonyms_CollectedKeySet2_Column1__Row3, "antonym": %s3_Synonyms_AntonymWord_Column2__Row3},
	4: {"word": %s3_Synonyms_CollectedKeySet2_Column1__Row4, "antonym": %s3_Synonyms_AntonymWord_Column2__Row4},
	5: {"word": %s3_Synonyms_CollectedKeySet2_Column1__Row5, "antonym": %s3_Synonyms_AntonymWord_Column2__Row5},
	6: {"word": %s3_Synonyms_CollectedKeySet2_Column1__Row6, "antonym": %s3_Synonyms_AntonymWord_Column2__Row6},
	7: {"word": %s3_Synonyms_CollectedKeySet2_Column1__Row7, "antonym": %s3_Synonyms_AntonymWord_Column2__Row7},
	8: {"word": %s3_Synonyms_CollectedKeySet2_Column1__Row8, "antonym": %s3_Synonyms_AntonymWord_Column2__Row8},
	9: {"word": %s3_Synonyms_CollectedKeySet2_Column1__Row9, "antonym": %s3_Synonyms_AntonymWord_Column2__Row9},
	10: {"word": %s3_Synonyms_CollectedKeySet2_Column1__Row10, "antonym": %s3_Synonyms_AntonymWord_Column2__Row10}
}

# Track current row indices for each table
var synonym_row_index := 1
var antonym_row_index := 1

func _ready():
	clear_all_labels()
	load_collected_words()
	apply_label_alignment()

func clear_all_labels():
	for row in synonyms_table_labels.values():
		row["word"].text = ""
		row["synonym"].text = ""
	for row in antonyms_table_labels.values():
		row["word"].text = ""
		row["antonym"].text = ""

func load_collected_words():
	if not GameSaveManager or not GameSaveManager.has_loaded_slot():
		return

	synonym_row_index = 1
	antonym_row_index = 1
	var collected_items = GameSaveManager.game_data.get("collected_items", {})
	var collected_words = []

	for item_id in collected_items.keys():
		var set_ref: Dictionary
		var word_number := -1

		if item_id.begins_with("set1_key_"):
			set_ref = WordData.SET1_SYN_ANT
			word_number = int(item_id.substr(9))
		elif item_id.begins_with("set2_key_"):
			set_ref = WordData.SET2_SYN_ANT
			word_number = int(item_id.substr(9))
		else:
			continue

		if word_number >= 1 and set_ref.has(word_number):
			collected_words.append({"set": set_ref, "number": word_number})

	# Sort to keep consistent order
	collected_words.sort_custom(func(a, b): return a["number"] < b["number"])

	for entry in collected_words:
		add_word_to_table(entry["set"], entry["number"])

func add_word_to_table(set_ref: Dictionary, word_number: int):
	if not set_ref.has(word_number):
		push_error("Word number %d not found in set_ref" % word_number)
		return

	var word_data = set_ref[word_number]
	var word_type = word_data.get("type", "synonym")

	if word_type == "synonym":
		if synonym_row_index > 10:
			push_warning("Synonyms table is full!")
			return
		var row = synonyms_table_labels[synonym_row_index]
		row["word"].text = word_data.get("word", "")
		row["synonym"].text = word_data.get("pair", "")
		synonym_row_index += 1
	elif word_type == "antonym":
		if antonym_row_index > 10:
			push_warning("Antonyms table is full!")
			return
		var row = antonyms_table_labels[antonym_row_index]
		row["word"].text = word_data.get("word", "")
		row["antonym"].text = word_data.get("pair", "")
		antonym_row_index += 1

func refresh_collection(): 
	clear_all_labels()
	load_collected_words()

# Fix column alignment for all labels
func apply_label_alignment():
	var fixed_width := 180
	for row in synonyms_table_labels.values():
		for label in row.values():
			label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			label.custom_minimum_size.x = fixed_width
			label.autowrap_mode = TextServer.AUTOWRAP_OFF
			label.clip_text = true  # prevents text from overflowing
	for row in antonyms_table_labels.values():
		for label in row.values():
			label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			label.custom_minimum_size.x = fixed_width
			label.autowrap_mode = TextServer.AUTOWRAP_OFF
			label.clip_text = true
