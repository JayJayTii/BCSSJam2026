extends Node2D

@onready var cam: ShakeableCamera = $"Camera2D"

func _ready() -> void:
	pass


func _on_quit_button_pressed() -> void:
	get_tree().quit()


func _on_play_button_pressed() -> void:
	cam.shake(3000, 2)
	$"AnimationPlayer".play("opening_camera")
