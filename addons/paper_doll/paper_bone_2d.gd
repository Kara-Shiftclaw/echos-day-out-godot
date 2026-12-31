@tool
class_name PaperBone2D
extends PaperFrameHolder

@export var bone_z_index := 0

var child_bones: Array[PaperBone2D] = []


signal child_bones_updated(new_child_bones: Array[PaperBone2D])

func _ready():
	for child in get_children():
		if child is PaperBone2D:
			child_bones.append(child)
	
	child_entered_tree.connect(func(child):
		if child is PaperBone2D:
			child_bones.append(child)
			child_bones_updated.emit(child_bones)
	)
	child_exiting_tree.connect(func(child):
		if child is PaperBone2D:
			child_bones.erase(child)
			child_bones_updated.emit(child_bones)
	)
	super()

func _get_configuration_warnings() -> PackedStringArray:
	if !(get_parent() is PaperSkeleton2D or get_parent() is PaperBone2D):
		return ["The parent of a PaperBone2D should be a PaperSkeleton2D or another PaperBone2D."]
	return []

func _draw() -> void:
	(get_parent() as CanvasItem).queue_redraw()


func add_frame(frame: PaperFrame) -> void:
	var bone_frame := frame_to_bone_frame(frame)
	super(bone_frame)

func add_to_render_context_table(bone_total_offset: Vector2i, bone_table: Dictionary[int, Array], parent_bone_z: int) -> void:
	var total_bone_z := bone_z_index + parent_bone_z
	var frame := current_frame() as PaperBoneFrame
	bone_table.get_or_add(total_bone_z, []).append(RenderContext.new(bone_total_offset, frame, self))
	var drawing_child_bone_paths := frame.bone_positions.keys()
	for child_bone_path in drawing_child_bone_paths:
		var child_bone := get_node(child_bone_path)
		var child_bone_total_offset: Vector2i = bone_total_offset + frame.bone_positions[child_bone_path] - frame.origin
		child_bone.add_to_render_context_table(child_bone_total_offset, bone_table, total_bone_z)

func frame_to_bone_frame(paper_frame: PaperFrame) -> PaperBoneFrame:
	if paper_frame is PaperBoneFrame:
		return paper_frame
	
	var bone_frame := PaperBoneFrame.new(paper_frame.name)
	bone_frame.name = paper_frame.name
	bone_frame.region_rect = paper_frame.region_rect
	bone_frame.origin = paper_frame.origin
	for child_bone in child_bones:
		bone_frame.bone_positions.set(child_bone.name, child_bone.position)
	return bone_frame

class RenderContext:
	extends RefCounted
	
	var offset: Vector2i
	var frame: PaperBoneFrame
	var bone: PaperBone2D
	
	func _init(offset_: Vector2i, frame_: PaperBoneFrame, bone_: PaperBone2D) -> void:
		offset = offset_
		frame = frame_
		bone = bone_

	func get_draw_ul() -> Vector2i:
		return offset + frame.region_rect.position - frame.origin
	
	func get_draw_bounds() -> Rect2i:
		return Rect2i(get_draw_ul(), frame.region_rect.size)
	
	func get_render_bounds(final_rect: Rect2i) -> Rect2i:
		return Rect2i(get_draw_ul() - final_rect.position, frame.region_rect.size)
	
	func render_blit(prev: DrawableTexture2D, final_rect: Rect2i, outline_mat: ShaderMaterial) -> DrawableTexture2D:
		var render_bounds := get_render_bounds(final_rect)
		outline_mat.set_shader_parameter("hard_outline_color", bone.hard_outline_color)
		outline_mat.set_shader_parameter("soft_outline_color", bone.soft_outline_color)
		outline_mat.set_shader_parameter("region_ul", frame.region_rect.position)
		outline_mat.set_shader_parameter("draw_ul", render_bounds.position)
		outline_mat.set_shader_parameter("img_size", bone.root_texture.get_size())
		outline_mat.set_shader_parameter("outline_mapped_color", bone.outline_mapped_color)
		outline_mat.set_shader_parameter("hard_outline_overlay_color", bone.hard_outline_overlay_color)
		
		var dst := DrawableTexture2D.new()
		dst.setup(dst.get_width(), dst.get_height(), DrawableTexture2D.DRAWABLE_FORMAT_RGBA8, Color.TRANSPARENT)
		dst.blit_rect(Rect2i(Vector2i.ZERO, dst.get_size()), prev)
		dst.blit_rect_multi(
			render_bounds,
			[bone.root_texture, prev],
			[],
			Color.WHITE,
			0, 
			outline_mat
		)
		return dst
