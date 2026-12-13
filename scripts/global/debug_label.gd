extends Label

var is_connected_to_internet: bool = false
var last_upload_status: String = "📤 No uploads yet."
var leaderboard_status: String = "🏆 No leaderboard data yet."

func _ready() -> void:
	text = "Debug: starting..."
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(true)
	_connect_to_firebase_manager()

# ✅ Connect to Firebase signals
func _connect_to_firebase_manager() -> void:
	if has_node("/root/GameFirebaseManager"):
		var fb = get_node("/root/GameFirebaseManager")
		if fb:
			if fb.has_signal("firebase_upload_done"):
				fb.firebase_upload_done.connect(_on_firebase_upload_done)
			if fb.has_signal("connection_checked"):
				fb.connection_checked.connect(_on_connection_checked)
			if fb.has_signal("leaderboard_data_downloaded"):
				fb.leaderboard_data_downloaded.connect(_on_leaderboard_data_downloaded)
			print("✅ DebugLabel connected to GameFirebaseManager.")
		else:
			print("⚠ GameFirebaseManager node found but not valid.")
	else:
		print("⚠ GameFirebaseManager not found in autoload! (Check Project > Autoload)")

# ✅ Signal handlers
func _on_connection_checked(success: bool) -> void:
	is_connected_to_internet = success

func _on_firebase_upload_done(success: bool) -> void:
	var time_str = Time.get_datetime_string_from_system()
	last_upload_status = (
		"✅ Upload successful at %s" % time_str
		if success
		else "❌ Upload failed at %s" % time_str
	)

func _on_leaderboard_data_downloaded(success: bool, data: Array = []):
	if success:
		var top_count = data.size()
		leaderboard_status = "🏆 Ranking downloaded! Entries: %d" % top_count
	else:
		leaderboard_status = "❌ Failed to download leaderboard data."

func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return

	if typeof(GameSaveManager) == TYPE_NIL:
		text = "⚠ GameSaveManager not found!"
		return

	var mgr = GameSaveManager

	# --- Profile Info ---
	var slot = mgr.get_current_slot()
	var username = mgr.get_profile_username(slot)
	var character = mgr.get_profile_character(slot)

	# --- Collected Items ---
	var collected := []
	if mgr.game_data.has("collected_items"):
		collected = mgr.game_data["collected_items"].keys()

	var current_set = mgr.game_data.get("current_set", 1)
	var current_stage = mgr.game_data.get("current_stage", 1)
	var current_level = mgr.game_data.get("current_level", 1)

	# --- Saved health ---
	var player_data = mgr.game_data.get("player_data", {})
	var saved_health = player_data.get("currentHealth", "?")
	var saved_max_health = player_data.get("maxHealth", "?")

	# --- Current health from scene ---
	var current_health = "?"
	var current_max_health = "?"
	var main_node = get_tree().get_first_node_in_group("Main")
	if main_node and main_node.has_method("get") and main_node.get("players"):
		var players = main_node.players
		if players.size() > 0 and players[0]:
			current_health = str(players[0].currentHealth)
			current_max_health = str(players[0].maxHealth)

	# --- Respawn Button info ---
	var respawn_button = get_tree().get_first_node_in_group("RespawnButton")
	var button_set = respawn_button.current_set if respawn_button else "N/A"

	# --- Final Debug Output ---
	text = "🌍 Internet: %s\n" % ("✅ Connected" if is_connected_to_internet else "❌ Offline")
	text += "%s\n" % last_upload_status
	text += "%s\n\n" % leaderboard_status
	text += "Slot: %d | User: %s | Character: %s\n" % [slot, username, character]
	text += "Items: %s (Count: %d)\n" % [collected, collected.size()]
	text += "Set: %d | Button: %s\n" % [current_set, button_set]
	text += "Stage: %d | Level: %d\n" % [current_stage, current_level]
	text += "Health: %s/%s | Saved: %s/%s\n" % [current_health, current_max_health, saved_health, saved_max_health]
	text += "Loaded: %s" % mgr.loaded
	# --- GameManager Debug Info ---
	if typeof(GameManager) != TYPE_NIL:
		var s1_correct = GameManager.s1_noCorrectAns
		var s2_correct = GameManager.s2_noCorrectAns
		var s3_correct = GameManager.s3_noCorrectAns
		var total_points = (
			GameManager.s1_wordPoints +
			GameManager.s2_affixPoints +
			GameManager.s3_keyPoints +
			GameManager.s1_questionPoints +
			GameManager.s2_questionPoints +
			GameManager.s3_questionPoints
		)

		text += "\n\n🧩 GAME DEBUG\n"
		text += "S1 Correct: %d / 10\n" % s1_correct
		text += "S2 Correct: %d / 10\n" % s2_correct
		text += "S3 Correct: %d / 20\n" % s3_correct
		text += "Total Points: %d\n" % total_points
	else:
		text += "\n\n⚠ GameManager not found!"
