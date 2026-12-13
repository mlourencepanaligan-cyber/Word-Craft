extends Control

@onready var tut1 = %tut1
@onready var tut2 = %tut2
@onready var tut3 = %tut3
@onready var tut4 = %tut4
@onready var tut5 = %tut5

var current_slide := 0
var tutorials := []

func _ready():
	# Store all tutorial nodes in an array
	tutorials = [tut1, tut2, tut3, tut4, tut5]
	
	# Hide all tutorials initially
	hide_all_tutorials()
	
	# Show the first tutorial
	show_current_slide()

func hide_all_tutorials():
	for tutorial in tutorials:
		if tutorial:
			tutorial.visible = false

func show_current_slide():
	hide_all_tutorials()
	if current_slide >= 0 and current_slide < tutorials.size():
		if tutorials[current_slide]:
			tutorials[current_slide].visible = true

func _on_left_pressed() -> void:
	# Go to previous slide (cycle to last if at first)
	current_slide -= 1
	if current_slide < 0:
		current_slide = tutorials.size() - 1  # Wrap to last slide
	show_current_slide()

func _on_right_pressed() -> void:
	# Go to next slide (cycle to first if at last)
	current_slide += 1
	if current_slide >= tutorials.size():
		current_slide = 0  # Wrap to first slide
	show_current_slide()

# Optional: Add keyboard support for navigation
func _unhandled_input(event):
	if event.is_action_pressed("ui_left"):
		_on_left_pressed()
	elif event.is_action_pressed("ui_right"):
		_on_right_pressed()

# Helper functions for external control
func go_to_slide(slide_index: int):
	if slide_index >= 0 and slide_index < tutorials.size():
		current_slide = slide_index
		show_current_slide()

func get_current_slide_index() -> int:
	return current_slide

func get_total_slides() -> int:
	return tutorials.size()


func _on_exit_tut_pressed() -> void:
	%GameTut.visible = false
