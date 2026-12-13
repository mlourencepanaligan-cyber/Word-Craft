extends Node

const BASE_URL := "https://wordcraftonlinedb-default-rtdb.asia-southeast1.firebasedatabase.app/saves"

signal firebase_upload_done(success)
signal connection_checked(success)
signal leaderboard_data_downloaded(success: bool, data: Array)

var is_connected_to_internet: bool = false
var checking_connection := false

func _ready() -> void:
	check_internet_connection()

func check_internet_connection() -> void:
	if checking_connection:
		return
	
	checking_connection = true
	var http := HTTPRequest.new()
	http.name = "InternetCheck"
	add_child(http)
	http.timeout = 5.0
	http.request_completed.connect(_on_connection_checked)
	var err := http.request("https://clients3.google.com/generate_204")

func _on_connection_checked(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	checking_connection = false
	var success := (result == HTTPRequest.RESULT_SUCCESS and (response_code == 204 or response_code == 200))
	is_connected_to_internet = success
	connection_checked.emit(success)

func upload_all_saves() -> void:
	if not is_connected_to_internet:
		firebase_upload_done.emit(false)
		return
	
	var current_slot = GameSaveManager.get_current_slot()
	if current_slot == null or current_slot == 0:
		current_slot = 1
	
	var username = GameSaveManager.get_profile_username(current_slot)
	if username == "" or username == null:
		username = "UnknownUser"
	
	var file_path = "user://game_save_slot_%d.dat" % current_slot
	if FileAccess.file_exists(file_path):
		upload_save(current_slot, username)
	else:
		firebase_upload_done.emit(false)

func upload_save(slot: int, username: String = "") -> void:
	if not is_connected_to_internet:
		firebase_upload_done.emit(false)
		return
	
	var file_path := "user://game_save_slot_%d.dat" % slot
	if not FileAccess.file_exists(file_path):
		return
	
	var file := FileAccess.open(file_path, FileAccess.READ)
	if file == null:
		return
	
	var json_text := file.get_as_text().strip_edges()
	file.close()
	
	if json_text == "":
		return
	
	var local_data = JSON.parse_string(json_text)
	if local_data == null or typeof(local_data) != TYPE_DICTIONARY:
		return
	
	local_data["last_saved"] = Time.get_unix_time_from_system()
	local_data["uploaded_by"] = username if username != "" else OS.get_unique_id()
	
	var upload_data := {
		"uploaded_by": local_data["uploaded_by"],
		"game_manager_data": local_data.get("game_manager_data", {}),
		"last_saved": local_data["last_saved"]
	}
	
	var http_get := HTTPRequest.new()
	add_child(http_get)
	http_get.request_completed.connect(
		func(result, response_code, headers, body):
			if response_code == 200:
				var data = JSON.parse_string(body.get_string_from_utf8())
				if typeof(data) == TYPE_DICTIONARY:
					var existing_id = ""
					for key in data.keys():
						var entry = data[key]
						if typeof(entry) == TYPE_DICTIONARY and entry.get("uploaded_by", "") == upload_data["uploaded_by"]:
							existing_id = key
							break
					
					if existing_id != "":
						var put_url := "%s/%s.json" % [BASE_URL, existing_id]
						var json_upload := JSON.stringify(upload_data, "\t")
						var http_put := HTTPRequest.new()
						add_child(http_put)
						http_put.request_completed.connect(_on_upload_done.bind(slot, put_url))
						http_put.request(put_url, ["Content-Type: application/json"], HTTPClient.METHOD_PUT, json_upload)
						return
			
			var post_url := "%s.json" % BASE_URL
			var json_new := JSON.stringify(upload_data, "\t")
			var http_post := HTTPRequest.new()
			add_child(http_post)
			http_post.request_completed.connect(_on_upload_done.bind(slot, post_url))
			http_post.request(post_url, ["Content-Type: application/json"], HTTPClient.METHOD_POST, json_new)
	)
	http_get.request("%s.json" % BASE_URL)

func _on_check_server_before_upload(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray, slot: int, local_data: Dictionary, url: String) -> void:
	var server_data: Dictionary = {}
	if response_code == 200 and body.size() > 0:
		var parsed = JSON.parse_string(body.get_string_from_utf8())
		if typeof(parsed) == TYPE_DICTIONARY:
			server_data = parsed
	
	var local_time = local_data.get("last_saved", 0)
	var server_time = server_data.get("last_saved", 0)
	
	if server_time > local_time:
		firebase_upload_done.emit(false)
		return
	
	local_data["last_saved"] = Time.get_unix_time_from_system()
	var json_text := JSON.stringify(local_data, "\t")
	var http := HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_upload_done.bind(slot, url))
	http.request(url, ["Content-Type: application/json"], HTTPClient.METHOD_PUT, json_text)

func _on_upload_done(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray, slot: int, url: String) -> void:
	if response_code in [200, 201]:
		firebase_upload_done.emit(true)
	else:
		firebase_upload_done.emit(false)
