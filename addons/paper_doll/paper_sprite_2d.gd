@tool
class_name PaperSprite2D
extends PaperFrameHolder

func set_frame(frame_id: int) -> void:
	queue_redraw()
	super(frame_id)

func _draw() -> void:
	var frame := current_frame()
	var draw_rect := Rect2(frame.region_rect.position - frame.origin, frame.region_rect.size)
	draw_texture_rect_region(root_texture, draw_rect, frame.region_rect)
