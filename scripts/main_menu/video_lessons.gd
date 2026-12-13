extends Control

const STAGE1_VIDEO := "res://resources/Video_Lessons/Stage 1 - Lesson Video.ogv"
const STAGE2_VIDEO := "res://resources/Video_Lessons/Stage 2 - Lesson Video.ogv"
const STAGE3_VIDEO := "res://resources/Video_Lessons/Stage 3 - Lesson Video.ogv"

@onready var video_player = %VideoStreamPlayer

func _ready() -> void:
	if video_player:
		video_player.visible = false

func _on_btn_lesson_vid_s_1_pressed() -> void:
	_play_video(STAGE1_VIDEO)

func _on_btn_lesson_vid_s_2_pressed() -> void:
	_play_video(STAGE2_VIDEO)

func _on_btn_lesson_vid_s_3_pressed() -> void:
	_play_video(STAGE3_VIDEO)

func _on_btn_stop_vid_pressed() -> void:
	if video_player:
		video_player.stop()
		video_player.visible = false

func _play_video(video_path: String) -> void:
	if not video_player:
		push_error("⚠️ VideoStreamPlayer node not found!")
		return
	
	var stream = load(video_path)
	if stream:
		video_player.stream = stream
		video_player.visible = true
		video_player.play()
	else:
		push_error("❌ Failed to load video: %s" % video_path)

func _on_btn_exit_vid_lesson_pressed() -> void:
	%Video_Lessons.visible = false
	%Load_Profile.visible = true

func _on_btn_forward_pressed() -> void:
	pass

func _on_btn_backward_pressed() -> void:
	pass
