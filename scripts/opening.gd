extends Node2D

@onready var cam: ShakeableCamera = $"Camera2D"

func _ready() -> void:
	cam.shake(3000, 5)
