extends Area3D

@onready var floorsaw = $"../../../Floor Rolling Saw/AnimationPlayer"
@onready var anim = $"../../AnimationPlayer"
@onready var wreckball = $"../../../WreckBall/AnimationPlayer"
@onready var wreckball1 = $"../../../WreckBall/AnimationPlayer"
@onready var hammer = $"../../../SnowHammer1/AnimationPlayer"
@onready var spike = $"../../../SnowRollingSpikeFloor1/AnimationPlayer"
@onready var laser = $"../../AnimationPlayer"

var player_was_inside := false  

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	var floorsaw_data = floorsaw.get_animation("CylinderAction")
	if floorsaw_data:
		floorsaw_data.loop = true
		floorsaw.play("CylinderAction")
		
	var wreckball_data = wreckball.get_animation("Sphere_001Action")
	if wreckball_data:
		wreckball_data.loop = true
		wreckball.play("Sphere_001Action")
		
	var hammer_data = hammer.get_animation("CylinderAction")
	if hammer_data:
		hammer_data.loop = true
		hammer.play("CylinderAction")
		
	var spike_data = spike.get_animation("SpikeAction")
	if spike_data:
		spike_data.loop = true
		spike.play("SpikeAction")

	var laser_data = laser.get_animation("LaserAction")
	if laser_data:
		laser_data.loop = true
		laser.play("LaserAction")

	var anim_data = anim.get_animation("CylinderAction")
	if anim_data:
		anim_data.loop = true
		anim.play("CylinderAction")

func _on_body_entered(body):
	if body.is_in_group("Player") and not player_was_inside:
		player_was_inside = true
		if body.has_method("apply_slipback"):
			body.apply_slipback(global_position)

func _on_body_exited(body):
	if body.is_in_group("Player"):
		player_was_inside = false
