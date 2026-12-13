extends BaseCheckpoint

@onready var checkpoint_spawn = %Stage3_Level3_Spawn
@onready var popup_manager = %Popups
@onready var to_layer1 = %s3_toLayer1
@onready var enemy1 = %s3_enemy1
@onready var label_texture = %LabelTexture

var timer_label: Node = null

func _ready():
	stage = 3
	level = 3
	super._ready()
	if to_layer1:
		to_layer1.monitoring = false


func on_checkpoint_reached(body: Node3D) -> void:
	if body.is_in_group("Player"):
		
	# Update HUD or labels
		if label_texture and label_texture.has_method("update_label_visibility"):
			label_texture.update_label_visibility()

		# Enable enemy patrol
		if enemy1:
			enemy1.should_patrol = true

		# Get TimerLabel node
		timer_label = get_tree().get_first_node_in_group("TimerLabel")
		if not timer_label:
			push_warning("⚠️ TimerLabel not found in group 'TimerLabel'!")
			return

		var current_slot := GameSaveManager.get_current_slot()

		# Resume or show saved timer
		if timer_label.has_method("resume_or_show_saved"):
			timer_label.resume_or_show_saved(current_slot)

		# Load timer state if it exists
		if GameSaveManager.has_saved_timer_state(current_slot):
			var saved_data := GameSaveManager.load_timer_state(current_slot)
			timer_label.time_left = saved_data.get("time_left", 480.0)
			timer_label.countdown_seconds = saved_data.get("countdown_seconds", 480.0)
			timer_label.timer_completed = saved_data.get("timer_completed", false)
			timer_label.update_label()

			timer_label.timer_active = saved_data.get("timer_active", false) and not timer_label.timer_completed
			var status := "▶️ Timer resumed" if timer_label.timer_active else "⏸️ Timer paused"
			print("%s at %.1f seconds" % [status, timer_label.time_left])
		else:
			print("⏱️ No saved timer for slot %d — starting new 480s timer" % current_slot)
			if timer_label.has_method("start_timer"):
				timer_label.start_timer(480.0)

		print("✅ Timer started/resumed — Active:", timer_label.timer_active)

		# Refresh stage 3 level 3 spawn if timer ends
		if timer_label.has_method("refresh_spawn_on_timer_end"):
			timer_label.refresh_spawn_on_timer_end()


# ✅ Check if Set 1 Keys are collected
func has_set1_keys() -> bool:
	for i in range(1, 21):
		var key := get_node_or_null("%set1_inv_key" + str(i))
		if key and key.visible:
			return true
	return false


# ✅ Check if Set 2 Keys are collected
func has_set2_keys() -> bool:
	for i in range(1, 21):
		var key := get_node_or_null("%set2_inv_key" + str(i))
		if key and key.visible:
			return true
	return false
