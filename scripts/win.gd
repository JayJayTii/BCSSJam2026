extends Area2D

func takeOff (cam:Camera2D):
	
	
		
	cam.shake(100, 2)
	await get_tree().create_timer(2).timeout
	$Sprite2D.play("takeoff")
	
	var tween = get_tree().create_tween()
	tween.tween_property(self, "position", Vector2(0,-100), 0.5)
	
	await get_tree().create_timer(0.4).timeout
	var rtween = get_tree().create_tween()
	rtween.tween_property(self, "rotation_degrees", 37, 0.3)
	
	cam.shake(500, 3)
	await get_tree().create_timer(3).timeout
	
	
	var tween2 = get_tree().create_tween()
	tween2.tween_property(self, "position", Vector2(0,-10000), 5)
	await get_tree().create_timer(4).timeout
	
	get_tree().call_deferred("change_scene_to_file","res://world_scenes/ending.tscn")


func _on_body_entered(body: Node2D) -> void:
	if body.name == "PlayerCharacterBody2D":
		var cam = body.get_node("Camera2D")
		
		cam.reparent(self)
		body.queue_free()
		takeOff(cam)
		
