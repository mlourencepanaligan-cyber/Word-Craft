extends Area3D

@onready var enemy = %s1_enemy10
var players_in_range: Array = []

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("Player"):
		if not players_in_range.has(body):
			players_in_range.append(body)
		
		enemy.set_chase_target(body)
		enemy.force_chase(true)

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("Player"):
		players_in_range.erase(body)
		
		await get_tree().create_timer(0.1).timeout
		
		if players_in_range.is_empty():
			enemy.force_chase(false)
