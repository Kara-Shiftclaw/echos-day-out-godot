@tool
class_name PaperBone2D
extends PaperFrameHolder

var child_bones: Array[PaperBone2D] = []

func _ready():
	for child in get_children():
		if child is PaperBone2D:
			child_bones.append(child)
	
	child_entered_tree.connect(func(child):
		if child is PaperBone2D:
			child_bones.append(child)
	)
	child_exiting_tree.connect(func(child):
		if child is PaperBone2D:
			child_bones.erase(child)
	)

func _get_configuration_warnings() -> PackedStringArray:
	if !(get_parent() is PaperSkeleton2D or get_parent() is PaperBone2D):
		return ["The parent of a PaperBone2D should be a PaperSkeleton2D or another PaperBone2D."]
	return []

func add_frame(frame: PaperFrame) -> void:
	var bone_frame := frame_to_bone_frame(frame)
	super(bone_frame)

func get_draw_bounds(bone_total_offset: Vector2i) -> Rect2i:
	var frame := current_frame() as PaperBoneFrame
	var frame_size := frame.region_rect.size
	var draw_ul := get_draw_ul(bone_total_offset)
	var self_bounds := Rect2i(draw_ul, frame_size)
	
	var bounds := self_bounds
	for child_bone in child_bones:
		var child_bone_total_offset: Vector2i = bone_total_offset + frame.bone_positions.get(child_bone.name, Vector2i.ZERO)
		var child_bounds := child_bone.get_draw_bounds(child_bone_total_offset)
		bounds = bounds.expand(child_bounds.position)
		bounds = bounds.expand(child_bounds.end)
	return bounds

func get_draw_ul(bone_total_offset: Vector2i) -> Vector2i:
	var frame := current_frame()
	return bone_total_offset - frame.origin

func frame_to_bone_frame(paper_frame: PaperFrame) -> PaperBoneFrame:
	if paper_frame is PaperBoneFrame:
		return paper_frame
	
	var bone_frame := PaperBoneFrame.new(paper_frame.name)
	for property in paper_frame.get_property_list():
		bone_frame.set(property["name"], paper_frame.get(property["name"]))
	for child_bone in child_bones:
		bone_frame.bone_positions.set(child_bone.name, child_bone.position)
	return bone_frame
