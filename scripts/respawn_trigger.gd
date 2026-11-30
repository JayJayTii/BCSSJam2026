extends Node2D

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "PlayerCharacterBody2D":
		print(body.name)
		body.global_position = $"RespawnPoint".global_position
		body.Theo.pickUp()
