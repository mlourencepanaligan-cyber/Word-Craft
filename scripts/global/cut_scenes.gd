extends Control

@onready var cutscene_player: VideoStreamPlayer = %CutscenePlayer
@onready var btn_skip: Button = %btnSkip

const CUTSCENES = {
	"stage1": "res://resources/cutscenes/Plot-to-Stage-1 OGV.ogv",
	"stage2": "res://resources/cutscenes/Stage-2-Cutscene OGV.ogv",
	"stage3": "res://resources/cutscenes/Stage-3-Cutscene OGV.ogv",
	"outro": "res://resources/cutscenes/Outro OGV.ogv"
}

signal cutscene_finished
signal cutscene_skipped

var current_cutscene: String = ""
var is_playing: bool = false

func _ready():
	if btn_skip:
		btn_skip.pressed.connect(_on_skip_pressed)
	
	if cutscene_player:
		cutscene_player.finished.connect(_on_cutscene_finished)
	
	hide()

func check_and_play_cutscene() -> bool:
	if not GameSaveManager:
		return false
	
	var slot = GameSaveManager.get_current_slot()
	if slot <= 0:
		return false
	
	var stage = GameSaveManager.load_current_stage()
	var level = GameSaveManager.load_current_level()
	
	var cutscene_to_play = _determine_cutscene(stage, level)
	
	if cutscene_to_play != "":
		play_cutscene(cutscene_to_play)
		return true
	
	return false

func _determine_cutscene(stage: int, level: int) -> String:
	if stage == 1 and level == 1 and not GameSaveManager.has_viewed_cutscene("stage1"):
		return "stage1"
	
	if stage == 2 and level == 1 and not GameSaveManager.has_viewed_cutscene("stage2"):
		return "stage2"
	
	if stage == 3 and level == 1 and not GameSaveManager.has_viewed_cutscene("stage3"):
		return "stage3"
	
	if stage == 3 and level == 3 and not GameSaveManager.has_viewed_cutscene("outro"):
		var portal_states = GameSaveManager.get_stage_portal_states(3)
		if portal_states.size() > 2 and portal_states[2]:
			return "outro"
	
	return ""

func play_cutscene(cutscene_key: String) -> void:
	if not CUTSCENES.has(cutscene_key):
		push_error("Cutscene key not found: " + cutscene_key)
		return
	
	var cutscene_path = CUTSCENES[cutscene_key]
	
	if not FileAccess.file_exists(cutscene_path):
		push_error("Cutscene file not found: " + cutscene_path)
		return
	
	current_cutscene = cutscene_key
	is_playing = true
	
	var video_stream = load(cutscene_path)
	cutscene_player.stream = video_stream
	cutscene_player.play()
	
	show()
	btn_skip.show()
	
	print("🎬 Playing cutscene: " + cutscene_key)

func _on_skip_pressed() -> void:
	if is_playing:
		_end_cutscene(true)
		cutscene_skipped.emit()
		print("⏭️ Cutscene skipped: " + current_cutscene)

func _on_cutscene_finished() -> void:
	if is_playing:
		_end_cutscene(false)
		cutscene_finished.emit()
		print("✅ Cutscene finished: " + current_cutscene)

func _end_cutscene(skipped: bool) -> void:
	is_playing = false
	cutscene_player.stop()
	hide()
	
	if current_cutscene != "":
		GameSaveManager.mark_cutscene_viewed(current_cutscene)
	
	current_cutscene = ""

func force_play(cutscene_key: String) -> void:
	play_cutscene(cutscene_key)

func reset_all_cutscenes() -> void:
	if GameSaveManager:
		GameSaveManager.clear_all_cutscenes()
		print("🔄 All cutscene progress reset")
