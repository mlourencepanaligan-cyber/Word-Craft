extends Area3D

@export_category("Properties")
@export var follow_speed := 6
@export var amplitude := 0.2
@export var frequency := 4

var detected_bodies = {}
var time_passed = 0
var is_in_range = false
var initial_position := Vector3.ZERO
var answered_number := 1

@onready var popup_manager = get_node("%Popups")

func get_all_players() -> Array:
	return get_tree().get_nodes_in_group("Player")

func _ready():
	initial_position = position
	monitoring = true
	
	for i in range(1, 11):
		get_node("%meshOn" + str(i)).visible = false
		get_node("%layer" + str(i) + "_checkpoint").monitoring = false

func _process(delta):
	if is_in_range:
		var tween = create_tween()
		tween.tween_property(self, "scale", Vector3.ZERO, 0.4).set_ease(Tween.EASE_IN_OUT)

# -----------------------
# Helper: refresh HUD
# -----------------------
func _refresh_hud_labels() -> void:
	# Try group first (recommended)
	var hud = get_tree().get_first_node_in_group("HUD")
	if hud and hud.has_method("update_labels"):
		hud.update_labels()
		return
	
	# Fallback: try a node named "HUD" in the current scene (optional)
	if has_node("%Labels"):
		var h = get_node("%Labels")
		if h and h.has_method("update_labels"):
			h.update_labels()
			return

	# Last fallback: try a generic node called "KeyLabelManager" or "ScoreBoard"
	var alt = get_tree().get_first_node_in_group("KeyLabelManager")
	if alt and alt.has_method("update_labels"):
		alt.update_labels()
		
func _on_body_shape_entered(body_rid: RID, body: Node3D, body_shape_index: int, local_shape_index: int) -> void:
	if detected_bodies.has(body):
		return
	
	if not body is RigidBody3D:
		return
	
	detected_bodies[body] = true
	
	for i in range(1, 11):
		if body.name == "set1_choices_c" + str(i):
			get_node("%meshOn" + str(i)).visible = true
			get_node("%layer" + str(i) + "_checkpoint").monitoring = true
			monitoring = false
			popup_manager.ShowAnswer(i)
			popup_manager.ShowCorrect(i)
			GameManager.add_s1_noCorrectAns()
			GameManager.add_s1_questionPoints()
			
			var answered_inv_word_blank = get_node_or_null("%set1_answered_inv_word_blank" + str(i))
			if answered_inv_word_blank:
				answered_inv_word_blank.visible = false
			var answered_inv_word_node = get_node_or_null("%set1_answered_inv_word" + str(i))
			if answered_inv_word_node:
				answered_inv_word_node.visible = true
			_refresh_hud_labels()
			break
	
	for i in range(1, 11):
		if body.name == "set1_choices_1w" + str(i):
			monitoring = false
			var players = get_all_players()
			for player in players:
				if player:
					player.currentHealth -= 1
					if player.currentHealth < 0:
						player.currentHealth = 0
					player.healthChanged.emit(player.currentHealth)
			popup_manager.ShowFirstWrongAns(i)
			popup_manager.ShowFirstWrong(i)
			return
	
	for i in range(1, 11):
		if body.name == "set1_choices_2w" + str(i):
			monitoring = false
			var players = get_all_players()
			for player in players:
				if player:
					player.currentHealth -= 1
					if player.currentHealth < 0:
						player.currentHealth = 0
					player.healthChanged.emit(player.currentHealth)
			popup_manager.ShowSecondWrongAns(i)
			popup_manager.ShowSecondWrong(i)
			return
	
	for i in range(1, 11):
		if body.name == "set2_choices_c" + str(i):
			get_node("%meshOn" + str(i)).visible = true
			get_node("%layer" + str(i) + "_checkpoint").monitoring = true
			monitoring = false
			popup_manager.ShowSet2_Answer(i)
			popup_manager.ShowSet2_Correct(i)
			GameManager.add_s1_noCorrectAns()
			GameManager.add_s1_questionPoints()
			
			var answered_inv_word_blank = get_node_or_null("%set2_answered_inv_word_blank" + str(i))
			if answered_inv_word_blank:
				answered_inv_word_blank.visible = false
			var answered_inv_word_node = get_node_or_null("%set2_answered_inv_word" + str(i))
			if answered_inv_word_node:
				answered_inv_word_node.visible = true
			
			break
	
	for i in range(1, 11):
		if body.name == "set2_choices_1w" + str(i):
			monitoring = false
			var players = get_all_players()
			for player in players:
				if player:
					player.currentHealth -= 1
					if player.currentHealth < 0:
						player.currentHealth = 0
					player.healthChanged.emit(player.currentHealth)
			popup_manager.ShowSet2_FirstWrongAns(i)
			popup_manager.ShowSet2_FirstWrong(i)
			return
	
	for i in range(1, 11):
		if body.name == "set2_choices_2w" + str(i):
			monitoring = false
			var players = get_all_players()
			for player in players:
				if player:
					player.currentHealth -= 1
					if player.currentHealth < 0:
						player.currentHealth = 0
					player.healthChanged.emit(player.currentHealth)
			popup_manager.ShowSet2_SecondWrongAns(i)
			popup_manager.ShowSet2_SecondWrong(i)
			return
