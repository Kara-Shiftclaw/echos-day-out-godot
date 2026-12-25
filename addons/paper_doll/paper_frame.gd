@tool
class_name PaperFrame
extends Resource

@export var name: String
@export var region_rect: Rect2i
@export var origin: Vector2i


func _init(name_: String = "default") -> void:
	name = name_

static func extract_name(frame: PaperFrame) -> String:
	return frame.name
