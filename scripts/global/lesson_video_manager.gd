extends Control

@onready var video_player: VideoStreamPlayer = %LessonVideoPlayer
@onready var btn_play_lesson1: TouchScreenButton = %btnPlayLesson1
@onready var btn_play_lesson2: TouchScreenButton = %btnPlayLesson2
@onready var btn_play_lesson3: TouchScreenButton = %btnPlayLesson3
@onready var btn_skip: Button = %btnSkiplesson
@onready var btn_pause_play: Button = %btnPausePlay
@onready var video_overlay: Control = %VideoOverlay



const LESSON_VIDEOS = {
	1: "res://resources/Video_Lessons/Stage 1 - Lesson Video.ogv",
	2: "res://resources/Video_Lessons/Stage 2 - Lesson Video.ogv",
	3: "res://resources/Video_Lessons/Stage 3 - Lesson Video.ogv"
}

signal lesson_finished
signal lesson_skipped

var current_lesson: int = 0
var is_playing: bool = false
var is_paused: bool = false

func _ready():
	if btn_play_lesson1:
		btn_play_lesson1.pressed.connect(_on_lesson1_pressed)
	if btn_play_lesson2:
		btn_play_lesson2.pressed.connect(_on_lesson2_pressed)
	if btn_play_lesson3:
		btn_play_lesson3.pressed.connect(_on_lesson3_pressed)
	if btn_skip:
		btn_skip.pressed.connect(_on_skip_pressed)
	if btn_pause_play:
		btn_pause_play.pressed.connect(_on_pause_play_pressed)
	if video_player:
		video_player.finished.connect(_on_video_finished)
	
	_update_button_states()
	hide()

func _update_button_states():
	if not GameSaveManager:
		return
	
	var current_stage = GameSaveManager.load_current_stage()
	
	if btn_play_lesson1:
		btn_play_lesson1.disabled = current_stage < 1
	if btn_play_lesson2:
		btn_play_lesson2.disabled = current_stage < 2
	if btn_play_lesson3:
		btn_play_lesson3.disabled = current_stage < 3

func _on_lesson1_pressed():
	play_lesson(1)

func _on_lesson2_pressed():
	play_lesson(2)

func _on_lesson3_pressed():
	play_lesson(3)

func play_lesson(stage: int):
	if not LESSON_VIDEOS.has(stage):
		push_error("Lesson video not found for stage: " + str(stage))
		return
	
	var video_path = LESSON_VIDEOS[stage]
	
	if not FileAccess.file_exists(video_path):
		push_error("Video file not found: " + video_path)
		return
	
	current_lesson = stage
	is_playing = true
	is_paused = false
	
	var video_stream = load(video_path)
	video_player.stream = video_stream
	video_player.play()
	
	video_overlay.show()
	show()
	btn_skip.show()
	btn_pause_play.show()
	btn_pause_play.text = "Pause"
	
	_disable_lesson_buttons()

func _on_skip_pressed():
	if is_playing:
		_end_lesson(true)
		lesson_skipped.emit()

func _on_pause_play_pressed():
	if not is_playing:
		return
	
	if is_paused:
		video_player.paused = false
		btn_pause_play.text = "Pause"
		is_paused = false
	else:
		video_player.paused = true
		btn_pause_play.text = "Play"
		is_paused = true

func _on_video_finished():
	if is_playing:
		_end_lesson(false)
		lesson_finished.emit()

func _end_lesson(skipped: bool):
	is_playing = false
	is_paused = false
	video_player.stop()
	hide()
	video_overlay.hide()
	current_lesson = 0
	_enable_lesson_buttons()

func _disable_lesson_buttons():
	if btn_play_lesson1:
		btn_play_lesson1.disabled = true
	if btn_play_lesson2:
		btn_play_lesson2.disabled = true
	if btn_play_lesson3:
		btn_play_lesson3.disabled = true

func _enable_lesson_buttons():
	_update_button_states()

func force_stop():
	if is_playing:
		_end_lesson(true)
		video_overlay.hide()

func _on_exit_btn_pressed() -> void:
	%LessonVideos.visible = false
