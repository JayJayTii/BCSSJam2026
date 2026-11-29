extends Area2D

@onready var selfCollider:CollisionShape2D = $CollisionShape2D



func _on_body_entered(body: Node2D) -> void:
	body.zeroG = true


func _on_body_exited(body: Node2D) -> void:
	body.zeroG = false
