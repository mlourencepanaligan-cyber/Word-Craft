extends Node

@onready var soundBG = $bgMusic

func _ready() -> void:
	soundBG.play()
