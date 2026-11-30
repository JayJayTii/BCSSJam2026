extends ParallaxBackground

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var SELF_OK:ParallaxBackground = self
	SELF_OK.scroll_base_offset.x -= delta * 2000
