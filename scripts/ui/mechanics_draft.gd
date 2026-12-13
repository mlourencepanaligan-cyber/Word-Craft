extends Control
class_name Stage1Level1Mechanics

@onready var mech_btn = $"../Game_Controls/mechBtn"
var is_open: bool = false

# --- Stage nodes ---
var stages: Array[Node] = []
var current_index: int = 0

func _ready() -> void:
	close()
	mech_btn.pressed.connect(_on_mech_pressed)

	# Store all stage nodes in order
	stages = [
		%Stage1_L1_M1, %Stage1_L1_M2, %Stage1_L1_M3, %Stage1_L1_M4,
		%Stage1_L1_M5, %Stage1_L1_M6, %Stage1_L1_M7, %Stage1_L1_M8,
		%Stage1_L1_M9, %Stage1_L1_M10, %Stage1_L1_M11, %Stage1_L1_M12
	]

	_reset_to_first_stage()


# ---------- Mechanics Panel ----------
func _on_mech_pressed() -> void:
	toggle_mech()

func toggle_mech() -> void:
	if is_open:
		close()
	else:
		open()

func open() -> void:
	visible = true
	is_open = true
	_reset_to_first_stage()  # Always reset when opened

func close() -> void:
	visible = false
	is_open = false

func _on_exit_inv_btn_pressed() -> void:
	%MechanicsPanel.visible = false
	is_open = false


# ---------- Stage Navigation ----------
func _on_right_arrow_btn_pressed() -> void:
	stages[current_index].visible = false
	current_index = (current_index + 1) % stages.size()
	stages[current_index].visible = true

func _on_left_arrow_btn_pressed() -> void:
	stages[current_index].visible = false
	current_index = (current_index - 1 + stages.size()) % stages.size()
	stages[current_index].visible = true


# ---------- Helper ----------
func _reset_to_first_stage() -> void:
	current_index = 0
	for i in stages.size():
		stages[i].visible = (i == current_index)
		stages[i].mouse_filter = Control.MOUSE_FILTER_STOP  # block touches
