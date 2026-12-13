extends Control

@onready var settingsTexture = %settingsTexture
@onready var menuWarning = %menuWarning
@onready var confirmMenuBtn = %confirmMenuBtn
@onready var cancelMenuBtn = %cancelMenuBtn
@onready var settings_icon = %settingsIcon
@onready var settings_btn = %settingsBtn
@onready var settings_panel = %SettingsPanel

const MAIN_SCENE_PATH := "res://MainScene_Gameplay.tscn"

var is_paused := false
var virtual_joystick: VirtualJoystick

func _ready() -> void:
	if menuWarning:
		menuWarning.visible = false
	
	if confirmMenuBtn and not confirmMenuBtn.pressed.is_connected(_on_confirm_menu_btn_pressed):
		confirmMenuBtn.pressed.connect(_on_confirm_menu_btn_pressed)
	
	if cancelMenuBtn and not cancelMenuBtn.pressed.is_connected(_on_cancel_menu_btn_pressed):
		cancelMenuBtn.pressed.connect(_on_cancel_menu_btn_pressed)
	
	find_virtual_joystick()
	get_tree().paused = false
	is_paused = false

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		toggle_pause()

func find_virtual_joystick():
	var root = get_tree().current_scene
	virtual_joystick = find_joystick_recursive(root)
	
	if not virtual_joystick:
		var ui_nodes = get_tree().get_nodes_in_group("ui")
		for node in ui_nodes:
			if node is VirtualJoystick:
				virtual_joystick = node
				break

func find_joystick_recursive(node: Node) -> VirtualJoystick:
	if node is VirtualJoystick:
		return node
	
	for child in node.get_children():
		var result = find_joystick_recursive(child)
		if result:
			return result
	
	return null

func reset_joystick_for_popup():
	if virtual_joystick:
		virtual_joystick.is_pressed = false
		virtual_joystick.output = Vector2.ZERO
		virtual_joystick._touch_index = -1
		virtual_joystick._base.position = virtual_joystick._base_default_position
		virtual_joystick._tip.position = virtual_joystick._tip_default_position
		virtual_joystick._tip.modulate = virtual_joystick._default_color
		virtual_joystick.is_disabled = true
		
		if virtual_joystick.use_input_actions:
			var actions = [virtual_joystick.action_left, virtual_joystick.action_right, 
						   virtual_joystick.action_down, virtual_joystick.action_up]
			for action in actions:
				if Input.is_action_pressed(action):
					Input.action_release(action)

func enable_joystick_after_popup():
	if virtual_joystick:
		virtual_joystick.is_pressed = false
		virtual_joystick.output = Vector2.ZERO
		virtual_joystick._touch_index = -1
		virtual_joystick.is_disabled = false

func toggle_pause():
	is_paused = !is_paused
	get_tree().paused = is_paused

func _on_menu_btn_pressed() -> void:
	if menuWarning:
		menuWarning.visible = true
	else:
		push_warning("menuWarning node not found!")

func _on_confirm_menu_btn_pressed() -> void:
	if menuWarning:
		menuWarning.visible = false
	
	get_tree().paused = false
	is_paused = false
	
	var ui = get_node_or_null("%InGameUI")
	if ui:
		ui.visible = false
	
	var err = get_tree().change_scene_to_file(MAIN_SCENE_PATH)
	if err != OK:
		push_error("❌ Failed to reload main scene: %s" % str(err))
		return
	
	await get_tree().process_frame
	
	var main_root = get_tree().current_scene
	if main_root:
		var menu_buttons = main_root.find_node("Main_Menu_Buttons", true, false)
		if menu_buttons:
			menu_buttons.visible = true
		
		var start_game_node = main_root.find_node("Start_Game", true, false)
		if start_game_node and start_game_node.has_method("show_selection_screen"):
			start_game_node.show_selection_screen()

func _on_cancel_menu_btn_pressed() -> void:
	if menuWarning:
		menuWarning.visible = false

func _on_settings_icon_pressed() -> void:
	if settings_panel:
		settings_panel.visible = !settings_panel.visible

func _on_settings_btn_pressed() -> void:
	if settings_panel:
		settings_panel.visible = true
	
	get_tree().paused = true
	is_paused = true
	reset_joystick_for_popup()

func _on_resume_btn_pressed() -> void:
	get_tree().paused = false
	is_paused = false
	
	if settings_panel:
		settings_panel.visible = false
	
	enable_joystick_after_popup()

func _on_pause_btn_pressed() -> void:
	get_tree().paused = true
	is_paused = true
