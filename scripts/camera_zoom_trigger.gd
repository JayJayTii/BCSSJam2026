extends Area2D

var zoom = 1;

func on_body_entered(body: Node2D) -> void:
	if body.name == "PlayerCharacterBody2D":
		var cam = get_tree().get_root().get_node("Game/Player/PlayerCharacterBody2D/Camera2D")
		cam.zoom_to($"../".get_meta("zoom"))
