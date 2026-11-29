extends CollisionPolygon2D

@export var myColour:Color = Color(0.24, 0.156, 0.105, 1.0)


func _ready() -> void:
	# create paper outline thing from a Polygon2D
	var count = polygon.size()
	var new_polygon:PackedVector2Array
	for i in count:
		var prev = polygon[(i + count - 1) % count]
		var cur = polygon[i]
		var next = polygon[(i+1) % count]
		var e1 = (prev - cur).normalized()
		var n1 = Vector2(-e1.y, e1.x)
		var e2 = (cur - next).normalized()
		var n2 = Vector2(-e2.y, e2.x)
		var vertexNormal = (n1+n2).normalized()
		if get_meta("flipNormals", false):
			vertexNormal *= -1
		var vertexTangent = Vector2(-vertexNormal.y, vertexNormal.x)
		
		new_polygon.append(polygon[i]+randf_range(3,5)*vertexNormal + randf_range(-1,1)*vertexTangent)
		
	var polygon2d = Polygon2D.new()
	polygon2d.polygon = new_polygon
	polygon2d.color = Color("EBE6D4")
	polygon2d.z_index = -5
	add_child(polygon2d)

func _draw() -> void:
	var canvasItem : CanvasItem = self
	canvasItem.draw_colored_polygon(polygon, myColour)
	pass
