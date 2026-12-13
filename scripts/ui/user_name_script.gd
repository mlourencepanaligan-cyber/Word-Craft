extends Control


#var db: SQLite = SQLite.new()
@onready var line_edit = $Panel/userName
@onready var error_label = $Panel/error_label

func _ready():
#	db.path = "user://users.db"
#	if not db.open_db():
#		push_error("Failed to open database!")
#		print("Database error!")
#		return
	
	var table = {
		"id": {
			"data_type": "INTEGER",
			"primary_key": true,
			"not_null": true,
			"auto_increment": true
		},
		"userName": {
			"data_type": "TEXT",
			"not_null": true,
			"unique": true  
		},
		"character": {
			"data_type": "TEXT",
			"not_null": true
		}
	}
	
	# Create table (only if it doesn't exist)
#	db.create_table("Player_userNames", table)
	
	# Connect the line_edit focus signal to clear error
	line_edit.text_changed.connect(_on_line_edit_text_changed)
	line_edit.gui_input.connect(_on_line_edit_gui_input)

func _on_line_edit_text_changed(new_text: String):
	error_label.text = ""

	# Clear error when user clicks on the line edit
func _on_line_edit_gui_input(event: InputEvent):
	if event is InputEventMouseButton and event.pressed:
		error_label.text = ""

func _on_submit_pressed() -> void:
	var username = line_edit.text.strip_edges()
	if username.is_empty():
		error_label.text = "Please enter a username!"
		return
	get_tree().change_scene_to_file("res://scenes/ui/main_menu_screen.tscn")
	
	# Insert new user in the db
	var data = {
		"userName": username,
	#	"character": GlobalData.selected_character_name
	}
	
	#if db.insert_row("Player_userNames", data):
	#	line_edit.text = ""
	#	error_label.text = ""
	#	print("Success! User inserted successfully!")
	#	print("Username:", username)
#		print("Selected character:", GlobalData.selected_character_name)
	#else:
	#	line_edit.text = ""
	#	error_label.text = ""
	#	error_label.text = "Username already exists!"
	#	print("Username already exists!")

#func username_exists(username: String) -> bool:
#	var result = db.select_rows("Player_userNames", "userName = ?", [username])
#	print("Checking if username exists:", result)
	#return result.size() > 0
func _on_texture_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/new_game_screen.tscn")
