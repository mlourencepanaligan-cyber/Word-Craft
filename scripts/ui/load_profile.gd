extends Control

@onready var avatar_texture = %characterTexture
@onready var username_lbl = %usernameLbl
@onready var stage_level_lbl = %stageLevelLbl
@onready var points_lbl = %pointsLbl

const NOAH_AVATAR := preload("res://resources/Main_Menu/noahAvatar.png")
const NAOMI_AVATAR := preload("res://resources/Main_Menu/naomiAvatar.png")

func _ready() -> void:
	avatar_texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	avatar_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	# Default blank text
	username_lbl.text = "Username: ---"
	stage_level_lbl.text = "Stage-Level: ---"
	points_lbl.text = "Points: 0"

	# Try to find Start_Game and connect signal
	var start_game = get_tree().get_first_node_in_group("Start_Game")
	if start_game:
		if not start_game.is_connected("profile_selected", Callable(self, "_on_profile_selected")):
			start_game.connect("profile_selected", Callable(self, "_on_profile_selected"))
	else:
		push_warning("⚠️ Start_Game not found. Make sure it's in group 'Start_Game'.")


func _on_profile_selected(profile: Dictionary) -> void:
	if not profile.has("username"):
		username_lbl.text = "Username: ---"
		stage_level_lbl.text = "Stage-Level: ---"
		points_lbl.text = "Points: 0"
		avatar_texture.texture = null
		return

	username_lbl.text = "%s" % profile["username"]
	stage_level_lbl.text = "Stage %d - Level %d" % [profile.get("stage", 1), profile.get("level", 1)]
	points_lbl.text = "%d" % profile.get("points", 0)

	match profile.get("character", ""):
		"noah":
			avatar_texture.texture = NOAH_AVATAR
		"naomi":
			avatar_texture.texture = NAOMI_AVATAR
		_:
			avatar_texture.texture = null


func _on_exit_btn_pressed() -> void:
	%Load_Profile.visible = false



func _on_collection_btn_pressed() -> void:
	%Collection.visible = true


func _on_lesson_btn_pressed() -> void:
	%LessonVideos.visible = true
