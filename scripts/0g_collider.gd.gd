extends CollisionShape2D



func _draw() -> void:
	var canvasItem : CanvasItem = self
	canvasItem.draw_rect(shape.get_rect(), Color(0.576, 0.439, 0.859, 0.506))
