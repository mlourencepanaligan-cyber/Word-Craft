extends Node3D

@onready var craft1_area = %craft1
@onready var set2_craft1_area = %set2_craft1

func _ready() -> void:
	refresh_craft_area()

func refresh_craft_area() -> void:
	var current_set := 1
	if GameSaveManager.has_method("load_current_set"):
		current_set = GameSaveManager.load_current_set()

	# Reset both
	_set_craft_active(craft1_area, false)
	_set_craft_active(set2_craft1_area, false)

	# Activate the right one
	match current_set:
		1:
			_set_craft_active(craft1_area, true)
			print("✅ Set 1 Craft Area active")
		2:
			_set_craft_active(set2_craft1_area, true)
			print("✅ Set 2 Craft Area active")

func _set_craft_active(area: Node, active: bool):
	if not area:
		return
	area.monitoring = active
	area.visible = active
	if area.has_node("CollisionShape3D"):
		area.get_node("CollisionShape3D").disabled = not active
