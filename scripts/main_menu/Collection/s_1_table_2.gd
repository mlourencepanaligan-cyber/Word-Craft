extends TextureRect

@onready var rows = [
	[%s1_Table2_Past_Row1, %s1_Table2_Present_Row1, %s1_Table2_Future_Row1],
	[%s1_Table2_Past_Row2, %s1_Table2_Present_Row2, %s1_Table2_Future_Row2],
	[%s1_Table2_Past_Row3, %s1_Table2_Present_Row3, %s1_Table2_Future_Row3],
	[%s1_Table2_Past_Row4, %s1_Table2_Present_Row4, %s1_Table2_Future_Row4],
	[%s1_Table2_Past_Row5, %s1_Table2_Present_Row5, %s1_Table2_Future_Row5],
]

@onready var locks = [
	%s1_Table2_Lock_Row1, %s1_Table2_Lock_Row2, %s1_Table2_Lock_Row3,
	%s1_Table2_Lock_Row4, %s1_Table2_Lock_Row5
]

func update_table_from_collection():
	# Reset all cells and lock icons
	for i in range(rows.size()):
		for c in range(3):
			rows[i][c].text = ""
		locks[i].visible = true

	# Get collected words from save
	var collected_items = GameSaveManager.get_all_collected_items()
	var irregular := []

	for id in collected_items:
		if id.begins_with("set1_word_"):
			var num = int(id.substr(10))
			if WordData.SET1_WORDS.has(num) and WordData.SET1_WORDS[num]["type"] == "irregular":
				irregular.append(WordData.SET1_WORDS[num])

	# Fill rows with data
	for i in range(min(irregular.size(), rows.size())):
		var d = irregular[i]
		rows[i][0].text = d["past"]
		rows[i][1].text = d["present"]
		rows[i][2].text = d["future"]
		locks[i].visible = false
