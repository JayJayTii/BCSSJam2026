extends Node2D

@onready var cam: ShakeableCamera = $"Camera2D"

func _ready() -> void:
	pass


func _on_quit_button_pressed() -> void:
	get_tree().quit()


func _on_play_button_pressed() -> void:
	cam.shake(150, 10)
	$"AnimationPlayer".play("opening_camera")
