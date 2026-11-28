extends Node2D

@onready var player:Node2D = $"../Player/PlayerCharacterBody2D"

func _ready() -> void:
	player.get_node("Camera2D").shake(30, 60)
