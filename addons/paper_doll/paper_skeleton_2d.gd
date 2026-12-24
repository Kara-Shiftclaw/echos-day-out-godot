@tool
class_name PaperSkeleton2D
extends Node2D

var texture := DrawableTexture2D.new()


func _get_configuration_warnings() -> PackedStringArray:
	var child_bone_count := 0
	for child in get_children():
		if child is PaperBone2D:
			child_bone_count += 1
	
	if child_bone_count != 1:
		return ["A PaperSkeleton2D should have exactly one child bone."]
	return []

func _draw() -> void:
	var root := get_root_bone()
	if root == null:
		return
	
	var bounds := root.get_draw_bounds(root.position.round() as Vector2i)
	texture.setup(bounds.size.x, bounds.size.y, DrawableTexture2D.DRAWABLE_FORMAT_RGBA8)
	


func get_root_bone() -> PaperBone2D:
	for child in get_children():
		if child is PaperBone2D:
			return child
	return null
