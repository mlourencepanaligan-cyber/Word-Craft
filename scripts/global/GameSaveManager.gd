extends Node

var loaded := false
var force_new_save: bool = false

var default_game_data := {
	"player_data": {"currentHealth": 5, "maxHealth": 5},
	"collected_items": {},
	"s1_portal_unlocked": [false, false],
	"s2_portal_unlocked": [false, false],
	"s3_portal_unlocked": [false, false],
	"player_progress": {},
	"game_settings": {},
	"game_manager_data": {
		"s1_wordPoints": 0,
		"s2_affixPoints": 0,
		"s3_keyPoints": 0,
		"s1_questionPoints": 0,
		"s2_questionPoints": 0,
		"s3_questionPoints": 0,
		"stage1_target": 10,
		"stage2_target": 10,
		"stage3_target": 10
	}
}

var game_data: Dictionary = {}

signal save_completed
signal load_completed

func _ready():
	load_game_data()

func get_profile_file() -> String:
	return "user://profiles.dat"

func get_save_file(slot: int) -> String:
	return "user://game_save_slot_%d.dat" % slot

func save_profile(slot: int, username: String, character: String) -> bool:
	var profiles = _load_profiles()
	profiles[str(slot)] = {
		"username": username,
		"character": character,
		"created_at": Time.get_unix_time_from_system()
	}
	profiles["current_slot"] = slot
	return _save_profiles(profiles)

func load_profile(slot: int) -> Dictionary:
	var profiles = _load_profiles()
	if profiles.has(str(slot)):
		return profiles[str(slot)]
	return {}

func get_all_profiles() -> Dictionary:
	return _load_profiles()

func has_profile(slot: int) -> bool:
	var profiles = _load_profiles()
	return profiles.has(str(slot))

func delete_profile(slot: int) -> bool:
	var profiles = _load_profiles()
	if profiles.has(str(slot)):
		profiles.erase(str(slot))
		
		var save_file_path = get_save_file(slot)
		if FileAccess.file_exists(save_file_path):
			var dir = DirAccess.open("user://")
			if dir:
				var file_name = save_file_path.get_file()
				var error = dir.remove(file_name)
				if error != OK:
					print("⚠️ Failed to delete save file: ", file_name)
		
		if profiles.get("current_slot", -1) == slot:
			profiles["current_slot"] = -1
		
		var success = _save_profiles(profiles)
		
		if success:
			print("✅ Deleted profile in slot %d and its save data" % slot)
		
		return success
	
	return false

func get_current_slot() -> int:
	var profiles = _load_profiles()
	return int(profiles.get("current_slot", -1))

func save_current_slot(slot: int) -> void:
	var profiles = _load_profiles()
	profiles["current_slot"] = slot
	_save_profiles(profiles)

func get_profile_username(slot: int) -> String:
	var p = load_profile(slot)
	return str(p.get("username", ""))

func get_profile_character(slot: int) -> String:
	var p = load_profile(slot)
	return str(p.get("character", ""))

func _load_profiles() -> Dictionary:
	if not FileAccess.file_exists(get_profile_file()):
		return {}
	var file = FileAccess.open(get_profile_file(), FileAccess.READ)
	if not file: return {}
	var content = file.get_as_text()
	file.close()
	var json = JSON.new()
	if json.parse(content) == OK and typeof(json.data) == TYPE_DICTIONARY:
		return json.data
	return {}

func _save_profiles(profiles: Dictionary) -> bool:
	var file = FileAccess.open(get_profile_file(), FileAccess.WRITE)
	if not file: return false
	var json = JSON.new()
	file.store_string(json.stringify(profiles, "\t"))
	file.close()
	return true

func save_game_data(slot: int = -1) -> bool:
	if slot == -1:
		slot = get_current_slot()
	if slot <= 0:
		return false

	if force_new_save or not FileAccess.file_exists(get_save_file(slot)):
		game_data = default_game_data.duplicate(true)
		force_new_save = false

	save_gamemanager_data()
	game_data["last_saved"] = Time.get_unix_time_from_system()

	var file = FileAccess.open(get_save_file(slot), FileAccess.WRITE)
	if not file: return false
	var json = JSON.new()
	file.store_string(json.stringify(game_data, "\t"))
	file.close()
	save_completed.emit()

	if Engine.has_singleton("FirebaseManager"):
		GameFirebaseManager.check_internet_and_upload()

	return true

func set_force_new_save():
	force_new_save = true

func load_game_data(slot: int = -1):
	if slot == -1:
		slot = get_current_slot()
	if slot <= 0:
		slot = 1

	var file_path = get_save_file(slot)
	if not FileAccess.file_exists(file_path):
		game_data = default_game_data.duplicate(true)
		loaded = true
		load_completed.emit()
		return

	var file = FileAccess.open(file_path, FileAccess.READ)
	if not file:
		return
	var content = file.get_as_text()
	file.close()
	var json = JSON.new()
	if json.parse(content) == OK and typeof(json.data) == TYPE_DICTIONARY:
		game_data = json.data
		load_gamemanager_data()

	for node in get_tree().get_nodes_in_group("CollectibleWords"):
		if node.has_method("unmark_as_collected"):
			node.unmark_as_collected()

	mark_inventory()

	loaded = true
	load_completed.emit()

func save_player_health(currentHealth: int, maxHealth: int):
	game_data["player_data"]["currentHealth"] = currentHealth
	game_data["player_data"]["maxHealth"] = maxHealth
	return save_game_data()

func load_player_health() -> Dictionary:
	var pdata = game_data.get("player_data", {"currentHealth": 5, "maxHealth": 5})
	return {
		"currentHealth": int(pdata.get("currentHealth", 5)),
		"maxHealth": int(pdata.get("maxHealth", 5))
	}

func save_gamemanager_data():
	if GameManager:
		game_data["game_manager_data"] = {
			"s1_wordPoints": GameManager.s1_wordPoints,
			"s1_noCollectedWord": GameManager.s1_noCollectedWord,
			"s1_questionPoints": GameManager.s1_questionPoints,
			"s1_noCorrectAns": GameManager.s1_noCorrectAns,
			"s2_affixPoints": GameManager.s2_affixPoints,
			"s2_noCollectedAffix": GameManager.s2_noCollectedAffix,
			"s2_questionPoints": GameManager.s2_questionPoints,
			"s2_noCorrectAns": GameManager.s2_noCorrectAns,
			"s3_keyPoints": GameManager.s3_keyPoints,
			"s3_noCollectedKey": GameManager.s3_noCollectedKey,
			"s3_questionPoints": GameManager.s3_questionPoints,
			"s3_noCorrectAns": GameManager.s3_noCorrectAns,
			"total_points": GameManager.get_total_points(),
			"bonus_points": GameManager.bonus_points,
			"reset_count": GameManager.reset_count
		}

func load_gamemanager_data():
	if GameManager and game_data.has("game_manager_data"):
		var gm_data = game_data["game_manager_data"]
		GameManager.s1_wordPoints = gm_data.get("s1_wordPoints", 0)
		GameManager.s1_noCollectedWord = gm_data.get("s1_noCollectedWord", 0)
		GameManager.s1_questionPoints = gm_data.get("s1_questionPoints", 0)
		GameManager.s1_noCorrectAns = gm_data.get("s1_noCorrectAns", 0)
		GameManager.s2_affixPoints = gm_data.get("s2_affixPoints", 0)
		GameManager.s2_noCollectedAffix = gm_data.get("s2_noCollectedAffix", 0)
		GameManager.s2_questionPoints = gm_data.get("s2_questionPoints", 0)
		GameManager.s2_noCorrectAns = gm_data.get("s2_noCorrectAns", 0)
		GameManager.s3_keyPoints = gm_data.get("s3_keyPoints", 0)
		GameManager.s3_noCollectedKey = gm_data.get("s3_noCollectedKey", 0)
		GameManager.s3_questionPoints = gm_data.get("s3_questionPoints", 0)
		GameManager.s3_noCorrectAns = gm_data.get("s3_noCorrectAns", 0)

func has_loaded_slot() -> bool:
	return game_data.size() > 0

func add_collected_item(item_id: String, item_data: Dictionary = {}):
	if not is_item_collected(item_id):
		game_data["collected_items"][item_id] = {
			"timestamp": Time.get_unix_time_from_system(),
			"data": item_data
		}
		save_game_data()
		return true
	return false

func is_item_collected(item_id: String) -> bool:
	return game_data["collected_items"].has(item_id)

func remove_collected_item(item_id: String):
	if game_data["collected_items"].has(item_id):
		game_data["collected_items"].erase(item_id)
		save_game_data()

func mark_inventory():
	for node in get_tree().get_nodes_in_group("CollectibleWords"):
		if node.has_method("mark_as_collected") and is_item_collected(node.item_id):
			node.mark_as_collected()

func save_current_set(set: int, slot: int = -1) -> void:
	game_data["current_set"] = set
	save_game_data(slot)

func load_current_set() -> int:
	return int(game_data.get("current_set", 1))

func save_current_choices(choices: int, slot: int = -1) -> void:
	game_data["current_choices"] = choices
	save_game_data(slot)

func load_current_choices() -> int:
	return int(game_data.get("current_choices", 1))

func save_current_stage(stage: int, slot: int = -1) -> void:
	game_data["current_stage"] = stage
	save_game_data(slot)

func load_current_stage() -> int:
	return int(game_data.get("current_stage", 1))

func save_current_level(level: int, slot: int = -1) -> void:
	game_data["current_level"] = level
	save_game_data(slot)

func load_current_level() -> int:
	return int(game_data.get("current_level", 1))

func save_timer_state(time_left: float, timer_active: bool, timer_completed: bool, slot: int = -1) -> void:
	if slot == -1:
		slot = get_current_slot()
	if slot <= 0:
		return
	
	if not game_data.has("timer_data"):
		game_data["timer_data"] = {}
	
	game_data["timer_data"] = {
		"time_left": time_left,
		"timer_active": timer_active,
		"timer_completed": timer_completed,
		"countdown_seconds": 480.0,
		"timestamp": Time.get_unix_time_from_system()
	}
	
	save_game_data(slot)
	print("⏱️ Saved timer: %.1fs remaining, active: %s, completed: %s" % [time_left, timer_active, timer_completed])

func load_timer_state(slot: int = -1) -> Dictionary:
	if game_data.has("timer_data"):
		print("⏱️ Found saved timer data: %s" % str(game_data["timer_data"]))
		return game_data["timer_data"]
	
	print("⏱️ No saved timer data found, returning defaults")
	return {
		"time_left": 480.0,
		"timer_active": false,
		"timer_completed": false,
		"countdown_seconds": 480.0
	}

func has_saved_timer_state(slot: int = -1) -> bool:
	var has_timer = game_data.has("timer_data")
	print("⏱️ Checking for saved timer: %s" % str(has_timer))
	return has_timer

func clear_timer_data(slot: int = -1) -> void:
	if slot == -1:
		slot = get_current_slot()
	if slot <= 0:
		return
	
	if game_data.has("timer_data"):
		game_data.erase("timer_data")
		save_game_data(slot)
		print("🗑️ Cleared timer data")

func get_stage_level1_spawn(stage: int) -> Node3D:
	match stage:
		1: return get_tree().get_root().get_node("%Stage1_Level1_Spawn")
		2: return get_tree().get_root().get_node("%Stage2_Level1_Spawn")
		3: return get_tree().get_root().get_node("%Stage3_Level1_Spawn")
		_: return get_tree().get_root().get_node("%Stage1_Level1_Spawn")

func get_full_profile(slot: int) -> Dictionary:
	var profile = load_profile(slot)
	if profile.is_empty():
		return {}

	load_game_data(slot)
	var stage = load_current_stage()
	var level = load_current_level()
	var gm_data = game_data.get("game_manager_data", {})
	var points = int(gm_data.get("total_points", 0))

	profile["stage"] = stage
	profile["level"] = level
	profile["points"] = points
	return profile

func save_stage3_chest_state(chest_number: int, is_opened: bool, set_number: int = 1, slot: int = -1) -> void:
	if slot == -1:
		slot = get_current_slot()
	if slot <= 0:
		return

	if not game_data.has("stage3_chests_set1"):
		game_data["stage3_chests_set1"] = {}
	if not game_data.has("stage3_chests_set2"):
		game_data["stage3_chests_set2"] = {}

	if set_number == 1:
		game_data["stage3_chests_set1"][str(chest_number)] = is_opened
	else:
		game_data["stage3_chests_set2"][str(chest_number)] = is_opened

	save_game_data(slot)

func is_chest_opened(chest_number: int, set_number: int = 1, slot: int = -1) -> bool:
	if slot != -1:
		load_game_data(slot)

	if set_number == 1:
		if game_data.has("stage3_chests_set1"):
			return game_data["stage3_chests_set1"].get(str(chest_number), false)
	else:
		if game_data.has("stage3_chests_set2"):
			return game_data["stage3_chests_set2"].get(str(chest_number), false)

	return false

func save_stage3_key_used(key_number: int, set_number: int = 1, slot: int = -1) -> void:
	if slot == -1:
		slot = get_current_slot()
	if slot <= 0:
		return

	if not game_data.has("stage3_used_keys_set1"):
		game_data["stage3_used_keys_set1"] = {}
	if not game_data.has("stage3_used_keys_set2"):
		game_data["stage3_used_keys_set2"] = {}

	var key_id = "set%d_choices_key%d" % [set_number, key_number]

	if set_number == 1:
		game_data["stage3_used_keys_set1"][key_id] = true
	else:
		game_data["stage3_used_keys_set2"][key_id] = true

	save_game_data(slot)

func is_key_used(key_number: int, set_number: int = 1, slot: int = -1) -> bool:
	if slot != -1:
		load_game_data(slot)

	var key_id = "set%d_choices_key%d" % [set_number, key_number]

	if set_number == 1:
		if game_data.has("stage3_used_keys_set1"):
			return game_data["stage3_used_keys_set1"].get(key_id, false)
	else:
		if game_data.has("stage3_used_keys_set2"):
			return game_data["stage3_used_keys_set2"].get(key_id, false)

	return false

func clear_stage3_progress(slot: int = -1) -> void:
	if slot == -1:
		slot = get_current_slot()
	if slot <= 0:
		return

	game_data["stage3_chests_set1"] = {}
	game_data["stage3_chests_set2"] = {}
	game_data["stage3_used_keys_set1"] = {}
	game_data["stage3_used_keys_set2"] = {}
	save_game_data(slot)

func load_stage3_chest_states(set_number: int = 1, slot: int = -1) -> Dictionary:
	if slot != -1:
		load_game_data(slot)

	if set_number == 1:
		return game_data.get("stage3_chests_set1", {})
	else:
		return game_data.get("stage3_chests_set2", {})

func load_stage3_used_keys(set_number: int = 1, slot: int = -1) -> Dictionary:
	if slot != -1:
		load_game_data(slot)

	if set_number == 1:
		return game_data.get("stage3_used_keys_set1", {})
	else:
		return game_data.get("stage3_used_keys_set2", {})

func init_stage3_for_new_profile(slot: int) -> void:
	if slot <= 0:
		return

	game_data["stage3_chests_set1"] = {}
	game_data["stage3_chests_set2"] = {}
	game_data["stage3_used_keys_set1"] = {}
	game_data["stage3_used_keys_set2"] = {}

	if not game_data.has("game_manager_data"):
		game_data["game_manager_data"] = {}

	game_data["game_manager_data"]["s3_keyPoints"] = 0
	game_data["game_manager_data"]["s3_noCollectedKey"] = 0
	game_data["game_manager_data"]["s3_questionPoints"] = 0
	game_data["game_manager_data"]["s3_noCorrectAns"] = 0

	save_game_data(slot)

func init_all_portal_states(slot: int) -> void:
	if slot <= 0:
		return

	load_game_data(slot)

	game_data["s1_portal_unlocked"] = [false, false]
	game_data["s2_portal_unlocked"] = [false, false]
	game_data["s3_portal_unlocked"] = [false, false]

	save_game_data(slot)

func save_portal_unlocks(s1_portals: Array, s2_portals: Array, s3_portals: Array, slot: int = -1) -> void:
	if slot == -1:
		slot = get_current_slot()
	if slot <= 0:
		return

	game_data["s1_portal_unlocked"] = s1_portals.duplicate()
	game_data["s2_portal_unlocked"] = s2_portals.duplicate()
	game_data["s3_portal_unlocked"] = s3_portals.duplicate()

	save_game_data(slot)

func load_portal_unlocks(slot: int = -1) -> Dictionary:
	if slot != -1:
		load_game_data(slot)

	return {
		"s1": game_data.get("s1_portal_unlocked", [false, false]),
		"s2": game_data.get("s2_portal_unlocked", [false, false]),
		"s3": game_data.get("s3_portal_unlocked", [false, false])
	}

func clear_portal_unlocks(slot: int = -1) -> void:
	if slot != -1:
		load_game_data(slot)

	game_data["s1_portal_unlocked"] = [false, false]
	game_data["s2_portal_unlocked"] = [false, false]
	game_data["s3_portal_unlocked"] = [false, false]
	save_game_data(slot)

func unlock_portal_by_stage(stage: int, level_index: int, slot: int = -1) -> void:
	if slot == -1:
		slot = get_current_slot()
	if slot <= 0:
		return

	load_game_data(slot)

	match stage:
		1:
			if level_index < game_data["s1_portal_unlocked"].size():
				game_data["s1_portal_unlocked"][level_index] = true
		2:
			if level_index < game_data["s2_portal_unlocked"].size():
				game_data["s2_portal_unlocked"][level_index] = true
		3:
			if level_index < game_data["s3_portal_unlocked"].size():
				game_data["s3_portal_unlocked"][level_index] = true

	save_game_data(slot)

func lock_portal_by_stage(stage: int, level_index: int, slot: int = -1) -> void:
	if slot == -1:
		slot = get_current_slot()
	if slot <= 0:
		return

	load_game_data(slot)

	match stage:
		1:
			if level_index < game_data["s1_portal_unlocked"].size():
				game_data["s1_portal_unlocked"][level_index] = false
		2:
			if level_index < game_data["s2_portal_unlocked"].size():
				game_data["s2_portal_unlocked"][level_index] = false
		3:
			if level_index < game_data["s3_portal_unlocked"].size():
				game_data["s3_portal_unlocked"][level_index] = false

	save_game_data(slot)

func is_portal_unlocked(stage: int, level_index: int, slot: int = -1) -> bool:
	if slot != -1:
		load_game_data(slot)

	match stage:
		1:
			var s1_portals = game_data.get("s1_portal_unlocked", [false, false])
			return s1_portals[level_index] if level_index < s1_portals.size() else false
		2:
			var s2_portals = game_data.get("s2_portal_unlocked", [false, false])
			return s2_portals[level_index] if level_index < s2_portals.size() else false
		3:
			var s3_portals = game_data.get("s3_portal_unlocked", [false, false])
			return s3_portals[level_index] if level_index < s3_portals.size() else false
		_:
			return false

func reset_stage_portals(stage: int, slot: int = -1) -> void:
	if slot == -1:
		slot = get_current_slot()
	if slot <= 0:
		return

	load_game_data(slot)

	match stage:
		1:
			game_data["s1_portal_unlocked"] = [false, false]
		2:
			game_data["s2_portal_unlocked"] = [false, false]
		3:
			game_data["s3_portal_unlocked"] = [false, false]

	save_game_data(slot)

func clear_all_portal_progress(slot: int = -1) -> void:
	if slot == -1:
		slot = get_current_slot()
	if slot <= 0:
		return

	game_data["s1_portal_unlocked"] = [false, false]
	game_data["s2_portal_unlocked"] = [false, false]
	game_data["s3_portal_unlocked"] = [false, false]

	save_game_data(slot)

func get_stage_portal_states(stage: int, slot: int = -1) -> Array:
	if slot != -1:
		load_game_data(slot)

	match stage:
		1:
			return game_data.get("s1_portal_unlocked", [false, false])
		2:
			return game_data.get("s2_portal_unlocked", [false, false])
		3:
			return game_data.get("s3_portal_unlocked", [false, false])
		_:
			return [false, false]

func save_last_shuffle(set_number: int, word_positions: Array, affix_positions: Array, key_positions: Array, slot: int = -1) -> void:
	if slot == -1:
		slot = get_current_slot()
	if slot <= 0:
		return
	
	if not game_data.has("shuffle_data"):
		game_data["shuffle_data"] = {}
	
	var set_key = "set_%d" % set_number
	game_data["shuffle_data"][set_key] = {
		"word_positions": word_positions.duplicate(),
		"affix_positions": affix_positions.duplicate(),
		"key_positions": key_positions.duplicate(),
		"timestamp": Time.get_unix_time_from_system()
	}
	
	save_game_data(slot)
	print("💾 Saved shuffle state for Set %d" % set_number)

func save_last_shuffle_markers(set_number: int, word_marker_indices: Array, affix_marker_indices: Array, key_marker_indices: Array, slot: int = -1) -> void:
	if slot == -1:
		slot = get_current_slot()
	if slot <= 0:
		return
	
	if not game_data.has("shuffle_data"):
		game_data["shuffle_data"] = {}
	
	var set_key = "set_%d" % set_number
	game_data["shuffle_data"][set_key] = {
		"word_marker_indices": word_marker_indices.duplicate(),
		"affix_marker_indices": affix_marker_indices.duplicate(),
		"key_marker_indices": key_marker_indices.duplicate(),
		"timestamp": Time.get_unix_time_from_system()
	}
	
	save_game_data(slot)
	print("💾 Saved shuffle markers for Set %d" % set_number)

func load_last_shuffle_markers(set_number: int, slot: int = -1) -> Dictionary:
	if slot != -1:
		load_game_data(slot)
	
	if not game_data.has("shuffle_data"):
		print("📂 No shuffle data found, returning empty")
		return {}
	
	var set_key = "set_%d" % set_number
	if game_data["shuffle_data"].has(set_key):
		var shuffle_data = game_data["shuffle_data"][set_key]
		print("📂 Loaded shuffle markers for Set %d" % set_number)
		return shuffle_data
	
	print("📂 No shuffle markers found for Set %d" % set_number)
	return {}

func has_saved_shuffle(set_number: int, slot: int = -1) -> bool:
	if slot != -1:
		load_game_data(slot)
	
	if not game_data.has("shuffle_data"):
		return false
	
	var set_key = "set_%d" % set_number
	return game_data["shuffle_data"].has(set_key)

func clear_shuffle_data(set_number: int = -1, slot: int = -1) -> void:
	if slot == -1:
		slot = get_current_slot()
	if slot <= 0:
		return
	
	if not game_data.has("shuffle_data"):
		return
	
	if set_number == -1:
		game_data["shuffle_data"] = {}
		print("🗑️ Cleared all shuffle data")
	else:
		var set_key = "set_%d" % set_number
		if game_data["shuffle_data"].has(set_key):
			game_data["shuffle_data"].erase(set_key)
			print("🗑️ Cleared shuffle data for Set %d" % set_number)
	
	save_game_data(slot)

func init_shuffle_for_new_profile(slot: int) -> void:
	if slot <= 0:
		return
	
	game_data["shuffle_data"] = {}
	save_game_data(slot)
	print("✅ Initialized shuffle data for new profile in slot %d" % slot)

func mark_cutscene_viewed(cutscene_key: String, slot: int = -1) -> void:
	if slot == -1:
		slot = get_current_slot()
	if slot <= 0:
		return
	if not game_data.has("viewed_cutscenes"):
		game_data["viewed_cutscenes"] = {}
	game_data["viewed_cutscenes"][cutscene_key] = {
		"viewed": true,
		"timestamp": Time.get_unix_time_from_system()
	}
	save_game_data(slot)

func has_viewed_cutscene(cutscene_key: String, slot: int = -1) -> bool:
	if slot != -1:
		load_game_data(slot)
	if not game_data.has("viewed_cutscenes"):
		return false
	return game_data["viewed_cutscenes"].has(cutscene_key) and game_data["viewed_cutscenes"][cutscene_key].get("viewed", false)

func get_all_viewed_cutscenes(slot: int = -1) -> Array:
	if slot != -1:
		load_game_data(slot)
	
	if not game_data.has("viewed_cutscenes"):
		return []
	
	var viewed = []
	for key in game_data["viewed_cutscenes"].keys():
		if game_data["viewed_cutscenes"][key].get("viewed", false):
			viewed.append(key)
	return viewed

func clear_cutscene_viewed(cutscene_key: String, slot: int = -1) -> void:
	if slot == -1:
		slot = get_current_slot()
	if slot <= 0:
		return
	if game_data.has("viewed_cutscenes") and game_data["viewed_cutscenes"].has(cutscene_key):
		game_data["viewed_cutscenes"].erase(cutscene_key)
		save_game_data(slot)

func clear_all_cutscenes(slot: int = -1) -> void:
	if slot == -1:
		slot = get_current_slot()
	if slot <= 0:
		return
	game_data["viewed_cutscenes"] = {}
	save_game_data(slot)

func init_cutscenes_for_new_profile(slot: int) -> void:
	if slot <= 0:
		return
	game_data["viewed_cutscenes"] = {}
	save_game_data(slot)

func unlock_lesson(stage: int, slot: int = -1) -> void:
	if slot == -1:
		slot = get_current_slot()
	if slot <= 0:
		return
	if stage < 1 or stage > 3:
		return
	if not game_data.has("unlocked_lessons"):
		game_data["unlocked_lessons"] = []
	if not game_data["unlocked_lessons"].has(stage):
		game_data["unlocked_lessons"].append(stage)
		save_game_data(slot)

func is_lesson_unlocked(stage: int, slot: int = -1) -> bool:
	if slot != -1:
		load_game_data(slot)
	if not game_data.has("unlocked_lessons"):
		return false
	return game_data["unlocked_lessons"].has(stage)

func get_unlocked_lessons(slot: int = -1) -> Array:
	if slot != -1:
		load_game_data(slot)
	if not game_data.has("unlocked_lessons"):
		return []
	return game_data["unlocked_lessons"].duplicate()

func lock_lesson(stage: int, slot: int = -1) -> void:
	if slot == -1:
		slot = get_current_slot()
	if slot <= 0:
		return
	if game_data.has("unlocked_lessons") and game_data["unlocked_lessons"].has(stage):
		game_data["unlocked_lessons"].erase(stage)
		save_game_data(slot)

func clear_all_lessons(slot: int = -1) -> void:
	if slot == -1:
		slot = get_current_slot()
	if slot <= 0:
		return
	game_data["unlocked_lessons"] = []
	save_game_data(slot)

func init_lessons_for_new_profile(slot: int) -> void:
	if slot <= 0:
		return
	game_data["unlocked_lessons"] = []
	save_game_data(slot)
