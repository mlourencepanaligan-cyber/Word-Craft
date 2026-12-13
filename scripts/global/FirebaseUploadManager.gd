extends Node

const BASE_URL := "https://wordcraftonlinedb-default-rtdb.asia-southeast1.firebasedatabase.app/saves"
var unique_id := ""
var player_name := ""
var character_name := ""

func _ready() -> void:
	unique_id = str(OS.get_unique_id())
	if has_node("/root/GameSaveManager"):
		var mgr = get_node("/root/GameSaveManager")
		var slot = mgr.get_current_slot()
		player_name = mgr.get_profile_username(slot)
		character_name = mgr.get_profile_character(slot)
	else:
		player_name = "UnknownUser"
		character_name = "UnknownChar"

func upload_save_data() -> void:
	if not has_node("/root/GameSaveManager"):
		return
	var mgr = get_node("/root/GameSaveManager")
	var save_data := {
		"uploaded_by": player_name,
		"device_id": unique_id,
		"player_profile": {"character": character_name},
		"game_manager_data": mgr.game_data
	}
	var slot = mgr.get_current_slot()
	var path = "%s/slot_%d(%s).json" % [BASE_URL, slot, unique_id]
	var http := HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_upload_done)
	http.request(
		path,
		["Content-Type: application/json"],
		HTTPClient.METHOD_PUT,
		JSON.stringify(save_data)
	)

func _on_upload_done(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	if response_code == 200:
		print("✅ Upload successful!")
	else:
		print("❌ Upload failed. Code:", response_code)
