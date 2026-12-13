extends Node3D

@onready var spinTube = $AnimationPlayer
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	var anim_spinTubeData = spinTube.get_animation("CylinderAction")
	if anim_spinTubeData:
		spinTube.play("CylinderAction")
