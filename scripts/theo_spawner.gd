extends Area2D

var triggered = false

func _on_body_entered(body: Node2D) -> void:
	if body.name == "PlayerCharacterBody2D" and not triggered:
		triggered = true
		body.spawnTheo()
