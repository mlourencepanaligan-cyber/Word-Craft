extends Area3D

@onready var player := get_tree().get_first_node_in_group("Player")
@onready var anim = $"../AnimationPlayer"

@onready var spawn_position = %SpawnPosition

func _on_body_entered(body):
	if body.is_in_group("Player"):
		player.global_position = spawn_position.global_position

var player_was_inside := false  # prevent re-triggering every frame

func _ready():
	body_entered.connect(_on_body_entered)
	var anim_data = anim.get_animation("spinnerAction_001")
	if anim_data:
		anim_data.loop = true
		anim.play("spinnerAction_001")

func is_player_inside() -> bool:
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsShapeQueryParameters3D.new()
	query.transform = global_transform
	query.collide_with_areas = false
	query.collide_with_bodies = true

	var results = space_state.intersect_shape(query, 1)
	for result in results:
		if result.collider.is_in_group("Player"):
			return true
	return false
