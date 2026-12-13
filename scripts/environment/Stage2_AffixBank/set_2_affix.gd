extends Area3D

@export_category("Properties")
@export var amplitude := 0.2
@export var frequency := 4

var initial_position := Vector3.ZERO
var time_passed := 0.0
var collected := false
var affix_number := 1
var popup_shown = false
var item_id: String  # For save system

@onready var popup_manager = get_node("%Popups")
@onready var player := get_tree().get_first_node_in_group("Player")

func _ready():
	collected = false
	monitoring = true
	visible = true
	popup_shown = false
	initial_position = position
	
	# Let this node inherit processing mode from its parent so the parent can fully enable/disable the set
	process_mode = Node.PROCESS_MODE_INHERIT
	add_to_group("CollectibleAffixes")
	add_to_group("Set2Affixes")
	
	body_entered.connect(_on_body_entered)
	
	var node_name = name.to_lower()
	if node_name.begins_with("set_2_affix_"):
		var number_part = node_name.substr(12)
		affix_number = int(number_part)
		affix_number = clamp(affix_number, 1, 20)
		
		# Create unique ID for save system
		item_id = "set2_affix_" + str(affix_number)
	
	# Check if already collected from save
	if typeof(GameSaveManager) != TYPE_NIL and GameSaveManager.is_item_collected(item_id):
		mark_as_collected()

func _process(delta):
	if collected:
		return
	
	time_passed += delta
	position.y = initial_position.y + amplitude * sin(frequency * time_passed)
	rotate_y(deg_to_rad(3))

func _on_body_entered(body):
	if body.is_in_group("Player") and not collected and not popup_shown:
		collect_affix()

func collect_affix():
	popup_shown = true
	collected = true
	
	# Fully disable this item
	monitoring = false
	visible = false
	set_process(false)
	set_physics_process(false)
	
	# Save to save system
	if typeof(GameSaveManager) != TYPE_NIL:
		GameSaveManager.add_collected_item(item_id)
	
	popup_manager.ShowSet2_Affix(affix_number)
	GameManager.add_affixPoints()
	GameManager.add_s2_noCollectedAffix()
	
	if AudioManager.coin_sfx:
		AudioManager.coin_sfx.play()
	
	var inv_affix_blank = get_node_or_null("%set2_inv_affix_blank" + str(affix_number))
	if inv_affix_blank:
		inv_affix_blank.visible = false
	var inv_affix_node = get_node_or_null("%set2_inv_affix" + str(affix_number))
	if inv_affix_node:
		inv_affix_node.visible = true
		
	get_tree().paused = true
	await get_tree().create_timer(5.0).timeout
	get_tree().paused = false

func mark_as_collected():
	collected = true
	monitoring = false
	visible = false
	popup_shown = true
	set_process(false)
	set_physics_process(false)
	
	var inv_affix_blank = get_node_or_null("%set2_inv_affix_blank" + str(affix_number))
	if inv_affix_blank:
		inv_affix_blank.visible = false
	var inv_affix_node = get_node_or_null("%set2_inv_affix" + str(affix_number))
	if inv_affix_node:
		inv_affix_node.visible = true

func unmark_as_collected():
	collected = false
	monitoring = true
	visible = true
	set_process(true)
	set_physics_process(true)
	time_passed = 0.0
	position = initial_position
	popup_shown = false
	
	var inv_affix_blank = get_node_or_null("%set2_inv_affix_blank" + str(affix_number))
	if inv_affix_blank: 
		inv_affix_blank.visible = true
	var inv_affix_node = get_node_or_null("%set2_inv_affix" + str(affix_number))
	if inv_affix_node: 
		inv_affix_node.visible = false
