extends Area2D

@onready var selfCollider:CollisionShape2D = $CollisionShape2D


func _draw() -> void:
	var canvasItem : CanvasItem = self
	canvasItem.draw_rect(selfCollider.shape.get_rect(), Color(0.561, 0.297, 0.744, 0.525))

func _on_body_entered(body: Node2D) -> void:
	body.zeroG = true


func _on_body_exited(body: Node2D) -> void:
	body.zeroG = false
