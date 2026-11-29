extends Area2D

var zoom = 1;
var triggered:bool = false;

func on_body_entered(body: Node2D) -> void:
	var oneTime = get_parent().get_meta("oneTime", false)
	if body.name == "PlayerCharacterBody2D" and (not oneTime or (oneTime and not triggered)):
		triggered = true
		var cam = get_tree().get_root().get_child(0).get_node("Player/PlayerCharacterBody2D/Camera2D")
		cam.zoom_to($"../".get_meta("zoom"))
