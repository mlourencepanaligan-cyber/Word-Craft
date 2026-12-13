extends Node3D

# ---------- CHOICES ----------
@onready var set1_choices := [
	%set1_choices_c1, %set1_choices_1w1, %set1_choices_2w1,
	%set1_choices_c2, %set1_choices_1w2, %set1_choices_2w2,
	%set1_choices_c3, %set1_choices_1w3, %set1_choices_2w3,
	%set1_choices_c4, %set1_choices_1w4, %set1_choices_2w4,
	%set1_choices_c5, %set1_choices_1w5, %set1_choices_2w5
]

@onready var set2_choices := [
	%set2_choices_c1, %set2_choices_1w1, %set2_choices_2w1,
	%set2_choices_c2, %set2_choices_1w2, %set2_choices_2w2,
	%set2_choices_c3, %set2_choices_1w3, %set2_choices_2w3,
	%set2_choices_c4, %set2_choices_1w4, %set2_choices_2w4,
	%set2_choices_c5, %set2_choices_1w5, %set2_choices_2w5
]

# ---------- QUESTIONS ----------
@onready var set1_questions := [
	%Set1_Show_Question_1,
	%Set1_Show_Question_2,
	%Set1_Show_Question_3,
	%Set1_Show_Question_4,
	%Set1_Show_Question_5
]

@onready var set2_questions := [
	%Set2_Show_Question_1,
	%Set2_Show_Question_2,
	%Set2_Show_Question_3,
	%Set2_Show_Question_4,
	%Set2_Show_Question_5
]

var current_set = 1

func _ready():
	current_set = GameSaveManager.load_current_set()
	if current_set == 0 or current_set == null:
		current_set = 1
	
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	if current_set == 1:
		enable_set1()
	else:
		enable_set2()

# ---------- ENABLE / DISABLE SETS ----------
func enable_set1():
	# Choices
	for node in set1_choices:
		call_deferred("_deferred_enable_rigidbody", node, true)
	for node in set2_choices:
		call_deferred("_deferred_enable_rigidbody", node, false)
	
	# Questions
	for q in set1_questions:
		call_deferred("_deferred_enable_area3d", q, true)
	for q in set2_questions:
		call_deferred("_deferred_enable_area3d", q, false)

	GameSaveManager.save_current_set(1)

func enable_set2():
	# Choices
	for node in set1_choices:
		call_deferred("_deferred_enable_rigidbody", node, false)
	for node in set2_choices:
		call_deferred("_deferred_enable_rigidbody", node, true)
	
	# Questions
	for q in set1_questions:
		call_deferred("_deferred_enable_area3d", q, false)
	for q in set2_questions:
		call_deferred("_deferred_enable_area3d", q, true)

	GameSaveManager.save_current_set(2)

# ---------- HELPERS ----------
func _deferred_enable_rigidbody(node: RigidBody3D, enabled: bool) -> void:
	if node == null: return
	
	for shape in node.get_children():
		if shape is CollisionShape3D:
			shape.disabled = not enabled
	
	await get_tree().process_frame
	
	node.visible = enabled
	node.freeze = not enabled
	node.collision_layer = 1 if enabled else 0
	node.collision_mask = 1 if enabled else 0
	
	if enabled:
		node.sleeping = false
		var original_pos = node.global_position
		node.global_position += Vector3(0.001, 0, 0)
		await get_tree().physics_frame
		node.global_position = original_pos

func _deferred_enable_area3d(node: Area3D, enabled: bool) -> void:
	if node == null: return
	node.visible = enabled
	node.monitoring = enabled
	node.monitorable = enabled
