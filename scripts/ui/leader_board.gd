extends Control

@onready var top1_label = %Top1
@onready var top2_label = %Top2
@onready var top3_label = %Top3
@onready var Your_Rank = %yourRank

const BASE_URL := "https://wordcraftonlinedb-default-rtdb.asia-southeast1.firebasedatabase.app/saves.json"

func _ready() -> void:
	download_leaderboard()

func refresh_leaderboard() -> void:
	_set_loading_text()
	download_leaderboard()

func _set_loading_text() -> void:
	top1_label.text = "..."
	top2_label.text = "..."
	top3_label.text = "..."
	Your_Rank.text = "..."

func download_leaderboard() -> void:
	var http := HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_leaderboard_downloaded)
	var error := http.request(BASE_URL)
	if error != OK:
		_show_popup("⚠️ No Internet Connection — Please check your network and try again.")
		_set_default_text()
		return

func _on_leaderboard_downloaded(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	if response_code != 200:
		_show_popup("⚠️ Failed to load leaderboard.\nPlease check your internet connection.")
		_set_default_text()
		return
	
	var data = JSON.parse_string(body.get_string_from_utf8())
	if typeof(data) != TYPE_DICTIONARY:
		_show_popup("⚠️ Invalid leaderboard data received.")
		_set_default_text()
		return
	
	var scores: Array = []
	for key in data.keys():
		var entry = data[key]
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		
		var gm = entry.get("game_manager_data", {})
		var total_points = (
			int(gm.get("s1_wordPoints", 0)) +
			int(gm.get("s1_questionPoints", 0)) +
			int(gm.get("s2_affixPoints", 0)) +
			int(gm.get("s2_questionPoints", 0)) +
			int(gm.get("s3_keyPoints", 0)) +
			int(gm.get("s3_questionPoints", 0)) +
			int(gm.get("bonus_points", 0))
		)
		
		var username: String = str(entry.get("uploaded_by", "Unknown"))
		scores.append({
			"username": username,
			"points": total_points
		})
	
	if scores.is_empty():
		_show_popup("⚠️ No leaderboard data found online.")
		_set_default_text()
		return
	
	scores.sort_custom(Callable(self, "_sort_by_points"))
	_display_top(scores)
	_display_your_rank(scores)

func _sort_by_points(a, b) -> bool:
	return a["points"] > b["points"]

func _display_top(scores: Array) -> void:
	var top = scores.slice(0, 3)
	
	if top.size() > 0:
		top1_label.text = "1. %s — %d pts" % [top[0]["username"], top[0]["points"]]
	else:
		top1_label.text = "1. —"
	
	if top.size() > 1:
		top2_label.text = "2. %s — %d pts" % [top[1]["username"], top[1]["points"]]
	else:
		top2_label.text = "2. —"
	
	if top.size() > 2:
		top3_label.text = "3. %s — %d pts" % [top[2]["username"], top[2]["points"]]
	else:
		top3_label.text = "3. —"

func _display_your_rank(scores: Array) -> void:
	var current_slot := GameSaveManager.get_current_slot()
	if current_slot <= 0:
		Your_Rank.text = ""
		return
	
	var profile := GameSaveManager.load_profile(current_slot)
	var current_username := str(profile.get("username", "Unknown")).strip_edges()
	
	if current_username == "" or current_username == "Unknown":
		Your_Rank.text = ""
		return
	
	var lower_username := current_username.to_lower()
	var rank := -1
	var your_points := 0
	
	for i in range(scores.size()):
		var entry_name := str(scores[i].get("username", "")).strip_edges().to_lower()
		if entry_name == lower_username:
			rank = i + 1
			your_points = int(scores[i].get("points", 0))
			break
	
	if rank == -1:
		Your_Rank.text = "—"
	else:
		Your_Rank.text = "%d. %s — %d pts" % [rank, current_username, your_points]

func _set_default_text() -> void:
	top1_label.text = "1. —"
	top2_label.text = "2. —"
	top3_label.text = "3. —"
	Your_Rank.text = ""

func _on_exit_btn_pressed() -> void:
	%Main_Menu_Buttons.visible = true
	%LeaderBoard.visible = false

func _show_popup(message: String) -> void:
	var popup := Control.new()
	popup.name = "SmoothPopup"
	popup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(popup)
	
	var panel := Panel.new()
	panel.custom_minimum_size = Vector2(400, 100)
	panel.modulate = Color(1, 1, 1, 0)
	panel.scale = Vector2(0.9, 0.9)
	panel.position = Vector2(220, 110)
	popup.add_child(panel)
	
	var label := Label.new()
	label.text = message
	label.autowrap_mode = TextServer.AUTOWRAP_WORD
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", Color(1, 1, 1))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	label.add_theme_constant_override("outline_size", 2)
	label.anchor_left = 0
	label.anchor_top = 0
	label.anchor_right = 1
	label.anchor_bottom = 1
	panel.add_child(label)
	
	var shadow := ColorRect.new()
	shadow.color = Color(0, 0, 0, 0.25)
	shadow.size = panel.custom_minimum_size
	shadow.position = Vector2(4, 4)
	panel.add_child(shadow)
	panel.move_child(shadow, 0)
	
	var tween := create_tween()
	tween.tween_property(panel, "modulate:a", 1.0, 0.25).set_trans(Tween.TRANS_SINE)
	tween.tween_property(panel, "scale", Vector2(1, 1), 0.25).set_trans(Tween.TRANS_SINE)
	tween.tween_interval(2.5)
	tween.tween_property(panel, "modulate:a", 0.0, 0.3)
	tween.tween_property(panel, "scale", Vector2(0.9, 0.9), 0.3)
	tween.tween_callback(Callable(popup, "queue_free"))
