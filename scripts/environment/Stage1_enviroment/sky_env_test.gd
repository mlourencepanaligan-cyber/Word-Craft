extends WorldEnvironment

func _process(delta: float) -> void:
	environment.sky.sky_material.sky_cover.noise.offset.x += delta * 1.0
