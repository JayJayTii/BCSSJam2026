extends CollisionPolygon2D

func _draw() -> void:
	var canvasItem : CanvasItem = self
	canvasItem.draw_colored_polygon(polygon, Color.BLACK)
	pass
