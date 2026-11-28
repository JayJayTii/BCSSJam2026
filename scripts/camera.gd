extends ShakeableCamera

func _ready():
	$"Sprite2D".visible = true

func zoom_to(x: float):
	var tween = get_tree().create_tween()
	tween.tween_property($".", "zoom", Vector2(x,x), 0.5)
