extends Control

@onready var animator:AnimationPlayer = $AnimationPlayer

func setButtonsDisabled(mode:bool):
	for button in get_child(0).get_child(0).get_children():
		button.disabled = mode

func pause():
	get_tree().paused = true
	setButtonsDisabled(false)
	animator.play("pause")

func resume():
	get_tree().paused = false
	setButtonsDisabled(true)
	animator.play_backwards("pause")


func _on_resume_button_pressed() -> void:
	resume()

func _on_restart_button_pressed() -> void:
	resume()
	call_deferred("get_tree().reload_current_scene()")
	

func _on_quit_button_pressed() -> void:
	call_deferred("get_tree().quit()")

func _on_exit_button_pressed() -> void:
	call_deferred("get_tree().change_scene_to_file('res://world_scenes/opening.tscn')")
	

func _process(delta: float) -> void:
	
	if Input.is_action_just_pressed("pause"):
		print_debug("key")
		if get_tree().paused:
			resume()
		else:
			pause()
