extends Node3D

@onready var anim = $AnimationPlayer

func _ready() -> void:
	var anim_data = anim.get_animation("Cheer")
	if anim_data:
		anim_data.loop = true
		anim.play("Cheer")
