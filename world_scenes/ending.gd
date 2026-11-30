extends Node2D


func _on_quit_button_pressed() -> void:
	get_tree().quit()


func _on_replay_button_pressed() -> void:
	get_tree().call_deferred("change_scene_to_file","res://world_scenes/opening.tscn")
