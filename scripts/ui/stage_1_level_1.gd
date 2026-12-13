extends Node

@onready var default_spawn = %Stage1_Level1_Spawn

@onready var s1_level2_spawn = %Stage1_Level2_Spawn
@onready var s1_level3_spawn = %Stage1_Level3_Spawn

@onready var s2_level1_spawn = %Stage2_Level1_Spawn
@onready var s2_level2_spawn = %Stage2_Level2_Spawn
@onready var s2_level3_spawn = %Stage2_Level3_Spawn

@onready var s3_level1_spawn = %Stage3_Level1_Spawn
@onready var s3_level2_spawn = %Stage3_Level2_Spawn
@onready var s3_level3_spawn = %Stage3_Level3_Spawn

# Exit confirmation popup
var exit_popup: ConfirmationDialog

func _ready() -> void:
	add_to_group("Main")
	%Start_Game.update_slot_display()
	if not GameSaveManager.loaded:
		await GameSaveManager.load_completed

	var firebase = get_node_or_null("/root/GameFirebaseManager")
	if firebase:
		firebase.check_internet_connection()
		firebase.firebase_upload_done.connect(_on_firebase_upload_done)
	else:
		print("⚠️ Firebase manager not found.")
		
	if has_node("/root/FirebaseUploadManager"):
		get_node("/root/FirebaseUploadManager").check_internet_connection()
	
	# Create exit confirmation popup
	_create_exit_popup()

func _create_exit_popup() -> void:
	exit_popup = ConfirmationDialog.new()
	exit_popup.title = "Exit Game"
	exit_popup.dialog_text = "Are you sure you want to quit the game?\n\nYour progress has been saved."
	exit_popup.ok_button_text = "Yes, Quit"
	exit_popup.cancel_button_text = "No, Stay"
	
	# Set popup size - BIGGER
	exit_popup.min_size = Vector2(600, 350)
	exit_popup.size = Vector2(600, 350)
	
	# Load custom font
	var custom_font = load("res://Main_menu_latest/fonts/BalooBhaijaan-Regular.ttf")
	
	# Create custom theme for styling
	var theme = Theme.new()
	
	# Set font for all text elements
	if custom_font:
		theme.set_font("font", "Label", custom_font)
		theme.set_font("font", "Button", custom_font)
		theme.set_font("title_font", "ConfirmationDialog", custom_font)
		
		# Set font sizes - BIGGER
		theme.set_font_size("font_size", "Label", 28)
		theme.set_font_size("font_size", "Button", 26)
		theme.set_font_size("title_font_size", "ConfirmationDialog", 32)
	
	# Create panel stylebox with gradient background
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color(0.15, 0.15, 0.25, 0.95)  # Dark blue-gray
	panel_style.border_color = Color(0.5, 0.7, 1.0, 1.0)  # Light blue border
	panel_style.border_width_left = 4
	panel_style.border_width_right = 4
	panel_style.border_width_top = 4
	panel_style.border_width_bottom = 4
	panel_style.corner_radius_top_left = 15
	panel_style.corner_radius_top_right = 15
	panel_style.corner_radius_bottom_left = 15
	panel_style.corner_radius_bottom_right = 15
	panel_style.shadow_size = 10
	panel_style.shadow_color = Color(0, 0, 0, 0.6)
	
	theme.set_stylebox("panel", "ConfirmationDialog", panel_style)
	
	# Style the OK button (Quit button) - Orange/Yellow theme instead of red
	var ok_button_style = StyleBoxFlat.new()
	ok_button_style.bg_color = Color(0.9, 0.6, 0.2, 1.0)  # Orange
	ok_button_style.border_color = Color(1.0, 0.7, 0.3, 1.0)
	ok_button_style.border_width_left = 3
	ok_button_style.border_width_right = 3
	ok_button_style.border_width_top = 3
	ok_button_style.border_width_bottom = 3
	ok_button_style.corner_radius_top_left = 12
	ok_button_style.corner_radius_top_right = 12
	ok_button_style.corner_radius_bottom_left = 12
	ok_button_style.corner_radius_bottom_right = 12
	ok_button_style.content_margin_left = 30
	ok_button_style.content_margin_right = 30
	ok_button_style.content_margin_top = 15
	ok_button_style.content_margin_bottom = 15
	
	var ok_button_hover = StyleBoxFlat.new()
	ok_button_hover.bg_color = Color(1.0, 0.7, 0.3, 1.0)  # Brighter orange on hover
	ok_button_hover.border_color = Color(1.0, 0.8, 0.4, 1.0)
	ok_button_hover.border_width_left = 3
	ok_button_hover.border_width_right = 3
	ok_button_hover.border_width_top = 3
	ok_button_hover.border_width_bottom = 3
	ok_button_hover.corner_radius_top_left = 12
	ok_button_hover.corner_radius_top_right = 12
	ok_button_hover.corner_radius_bottom_left = 12
	ok_button_hover.corner_radius_bottom_right = 12
	ok_button_hover.content_margin_left = 30
	ok_button_hover.content_margin_right = 30
	ok_button_hover.content_margin_top = 15
	ok_button_hover.content_margin_bottom = 15
	
	theme.set_stylebox("normal", "Button", ok_button_style)
	theme.set_stylebox("hover", "Button", ok_button_hover)
	theme.set_stylebox("pressed", "Button", ok_button_hover)
	
	# Style the Cancel button - Blue/Purple theme
	var cancel_button_style = StyleBoxFlat.new()
	cancel_button_style.bg_color = Color(0.3, 0.5, 0.9, 1.0)  # Blue
	cancel_button_style.border_color = Color(0.4, 0.6, 1.0, 1.0)
	cancel_button_style.border_width_left = 3
	cancel_button_style.border_width_right = 3
	cancel_button_style.border_width_top = 3
	cancel_button_style.border_width_bottom = 3
	cancel_button_style.corner_radius_top_left = 12
	cancel_button_style.corner_radius_top_right = 12
	cancel_button_style.corner_radius_bottom_left = 12
	cancel_button_style.corner_radius_bottom_right = 12
	cancel_button_style.content_margin_left = 30
	cancel_button_style.content_margin_right = 30
	cancel_button_style.content_margin_top = 15
	cancel_button_style.content_margin_bottom = 15
	
	var cancel_button_hover = StyleBoxFlat.new()
	cancel_button_hover.bg_color = Color(0.4, 0.6, 1.0, 1.0)  # Brighter blue on hover
	cancel_button_hover.border_color = Color(0.5, 0.7, 1.0, 1.0)
	cancel_button_hover.border_width_left = 3
	cancel_button_hover.border_width_right = 3
	cancel_button_hover.border_width_top = 3
	cancel_button_hover.border_width_bottom = 3
	cancel_button_hover.corner_radius_top_left = 12
	cancel_button_hover.corner_radius_top_right = 12
	cancel_button_hover.corner_radius_bottom_left = 12
	cancel_button_hover.corner_radius_bottom_right = 12
	cancel_button_hover.content_margin_left = 30
	cancel_button_hover.content_margin_right = 30
	cancel_button_hover.content_margin_top = 15
	cancel_button_hover.content_margin_bottom = 15
	
	# Text color - White with shadow for better readability
	theme.set_color("font_color", "Label", Color(1.0, 1.0, 1.0, 1.0))
	theme.set_color("font_color", "Button", Color(1.0, 1.0, 1.0, 1.0))
	theme.set_color("title_font_color", "ConfirmationDialog", Color(1.0, 1.0, 1.0, 1.0))
	
	# Apply theme
	exit_popup.theme = theme
	
	# Connect signals
	exit_popup.confirmed.connect(_on_exit_confirmed)
	exit_popup.canceled.connect(_on_exit_canceled)
	
	# Add to scene tree
	add_child(exit_popup)

func _on_firebase_upload_done(success: bool) -> void:
	if success:
		print("✅ Auto-upload success after game load!")
	else:
		print("❌ Auto-upload failed.")

func get_checkpoint_spawn(stage: int, level: int) -> Node3D:
	match stage:
		1:
			match level:
				2: return s1_level2_spawn
				3: return s1_level3_spawn
				_: return default_spawn
		2:
			match level:
				1: return s2_level1_spawn
				2: return s2_level2_spawn
				3: return s2_level3_spawn
				_: return default_spawn
		3:
			match level:
				1: return s3_level1_spawn
				2: return s3_level2_spawn
				3: return s3_level3_spawn
				_: return default_spawn
		_: return default_spawn

func get_level_spawn(stage: int, level: int) -> Node3D:
	match stage:
		1:
			match level:
				1: return %Stage1_Level1_Spawn
				2: return %Stage1_Level2_Spawn
				3: return %Stage1_Level3_Spawn
		2:
			match level:
				1: return %Stage2_Level1_Spawn
				2: return %Stage2_Level2_Spawn
				3: return %Stage2_Level3_Spawn
		3:
			match level:
				1: return %Stage3_Level1_Spawn 
				2: return %Stage3_Level2_Spawn
				3: return %Stage3_Level3_Spawn
	return null

func save_checkpoint(stage: int, level: int) -> void:
	GameSaveManager.save_current_stage(stage)
	GameSaveManager.save_current_level(level)

func save_checkpoint_progress(stage: int, level: int):
	GameSaveManager.save_current_stage(stage)
	GameSaveManager.save_current_level(level)
	GameSaveManager.save_game_data()

func restore_checkpoint_on_game_start():
	var stage: int = GameSaveManager.load_current_stage()
	var level: int = GameSaveManager.load_current_level()
	
	var respawn_button = get_tree().get_first_node_in_group("RespawnButton")
	if respawn_button:
		respawn_button.current_stage = stage
		respawn_button.current_level = level

func _on_exit_app_btn_pressed() -> void:
	# Save game before showing exit popup
	GameSaveManager.save_game_data()
	
	# Show the exit confirmation popup
	if exit_popup:
		exit_popup.popup_centered()

func _on_exit_confirmed() -> void:
	print("👋 Exiting game...")
	# Final save before quit
	GameSaveManager.save_game_data()
	await get_tree().create_timer(0.1).timeout
	get_tree().quit()

func _on_exit_canceled() -> void:
	print("✅ Player chose to stay in the game")
