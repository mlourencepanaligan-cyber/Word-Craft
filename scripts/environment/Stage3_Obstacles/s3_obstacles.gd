extends Area3D

@onready var barrelSpike = $"../../AnimationPlayer"
@onready var hammer = $"../../../Hammer1/AnimationPlayer"

@onready var rollingCactus1 = $"../../../RollingCactus/RollingCactus1/AnimationPlayer"
@onready var rollingCactus2 = $"../../../RollingCactus/RollingCactus2/AnimationPlayer"
@onready var rollingCactus3 = $"../../../RollingCactus/RollingCactus3/AnimationPlayer"
@onready var rollingCactus4 = $"../../../RollingCactus/RollingCactus4/AnimationPlayer"
@onready var rollingCactus5 = $"../../../RollingCactus/RollingCactus5/AnimationPlayer"
@onready var rollingCactus6 = $"../../../RollingCactus/RollingCactus6/AnimationPlayer"
@onready var rollingCactus7=  $"../../../RollingCactus/RollingCactus7/AnimationPlayer"
@onready var rollingCactus8 = $"../../../RollingCactus/RollingCactus8/AnimationPlayer"

@onready var cactusFloor1 = $"../../../CacturFloor/CactusFloor1/AnimationPlayer"
@onready var cactusFloor2 = $"../../../CacturFloor/CactusFloor2/AnimationPlayer"
@onready var cactusFloor3 = $"../../../CacturFloor/CactusFloor3/AnimationPlayer"
@onready var cactusFloor4 = $"../../../CacturFloor/CactusFloor4/AnimationPlayer"

@onready var laser1 = $"../../../LaserWall/laser1/AnimationPlayer"
@onready var laser2 = $"../../../LaserWall/laser2/AnimationPlayer"

@onready var laserUp = $"../../../UpdownLaser/Snow Thin Laser/AnimationPlayer"
@onready var laserUp2 = $"../../../UpdownLaser/Snow Thin Laser2/AnimationPlayer"

var player_was_inside := false  

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	var barrelSpike_data = barrelSpike.get_animation("CylinderAction")
	if barrelSpike_data:
		barrelSpike_data.loop = true
		barrelSpike.play("CylinderAction")
		
	var hammer_data = hammer.get_animation("CylinderAction")
	if hammer_data:
		hammer_data.loop = true
		hammer.play("CylinderAction")
	
	#RollingCactus
	var rollingCactus1_data = rollingCactus1.get_animation("SpikeAction_001")
	if rollingCactus1_data:
		rollingCactus1_data.loop = true
		rollingCactus1.play("SpikeAction_001")
		
	var rollingCactus2_data = rollingCactus2.get_animation("SpikeAction_001")
	if rollingCactus2_data:
		rollingCactus2_data.loop = true
		rollingCactus2.play("SpikeAction_001")

	var rollingCactus3_data = rollingCactus3.get_animation("SpikeAction_001")
	if rollingCactus3_data:
		rollingCactus3_data.loop = true
		rollingCactus3.play("SpikeAction_001")

	var rollingCactus4_data = rollingCactus4.get_animation("SpikeAction_001")
	if rollingCactus4_data:
		rollingCactus4_data.loop = true
		rollingCactus4.play("SpikeAction_001")
		
	var rollingCactus5_data = rollingCactus5.get_animation("SpikeAction_001")
	if rollingCactus5_data:
		rollingCactus5_data.loop = true
		rollingCactus5.play("SpikeAction_001")
		
	var rollingCactus6_data = rollingCactus6.get_animation("SpikeAction_001")
	if rollingCactus6_data:
		rollingCactus6_data.loop = true
		rollingCactus6.play("SpikeAction_001")
		
	var rollingCactus7_data = rollingCactus7.get_animation("SpikeAction_001")
	if rollingCactus7_data:
		rollingCactus7_data.loop = true
		rollingCactus7.play("SpikeAction_001")
		
	var rollingCactus8_data = rollingCactus8.get_animation("SpikeAction_001")
	if rollingCactus8_data:
		rollingCactus8_data.loop = true
		rollingCactus8.play("SpikeAction_001")
		
		#cactusfloor
	var cactusFloor1_data = cactusFloor1.get_animation("SpikeAction_003")
	if cactusFloor1_data:
		cactusFloor1_data.loop = true
		cactusFloor1.play("SpikeAction_003")
		
	var cactusFloor2_data = cactusFloor2.get_animation("SpikeAction_003")
	if cactusFloor2_data:
		cactusFloor2_data.loop = true
		cactusFloor2.play("SpikeAction_003")
		
	var cactusFloor3_data = cactusFloor3.get_animation("SpikeAction_003")
	if cactusFloor3_data:
		cactusFloor3_data.loop = true
		cactusFloor3.play("SpikeAction_003")
		
	var cactusFloor4_data = cactusFloor4.get_animation("SpikeAction_003")
	if cactusFloor4_data:
		cactusFloor4_data.loop = true
		cactusFloor4.play("SpikeAction_003")
		
		#LASER
	var laser1_data = laser1.get_animation("CylinderAction")
	if laser1_data:
		laser1_data.loop = true
		laser1.play("CylinderAction")
		
	var laser2_data = laser1.get_animation("CylinderAction")
	if laser2_data:
		laser2_data.loop = true
		laser2.play("CylinderAction")
		
	var laserUp_data = laserUp.get_animation("LaserAction")
	if laserUp_data:
		laserUp_data.loop = true
		laserUp.play("LaserAction")
		
		
func _on_body_entered(body):
	if body.is_in_group("Player") and not player_was_inside:
		player_was_inside = true
		if body.has_method("apply_slipback"):
			body.apply_slipback(global_position)

func _on_body_exited(body):
	if body.is_in_group("Player"):
		player_was_inside = false
