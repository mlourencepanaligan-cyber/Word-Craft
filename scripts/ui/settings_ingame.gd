extends Control

@onready var settings_btn = $"../../Game_Controls/settingsBtn"
#@onready var settings_panel = $SettingsPanel
var is_open = false

func _ready():
	close()
	settings_btn.pressed.connect(_on_settings_pressed)

func _on_settings_pressed():
	toggle_settings()

func toggle_settings():
	if is_open:
		close()
	else:
		open()

func open():
	visible = true
	is_open = true

func close():
	visible = false
	is_open = false
