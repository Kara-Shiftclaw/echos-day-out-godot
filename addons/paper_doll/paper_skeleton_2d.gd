@tool
class_name PaperSkeleton2D
extends Node2D

const OUTLINE_BLIT_SHADER := preload("res://addons/paper_doll/split/outline_blit.gdshader")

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
	
	var rc_table: Dictionary[int, Array] = {}
	root.add_to_render_context_table(Vector2i.ZERO, rc_table, 0)
	var ordered_contexts := flatten_rc_table(rc_table)
	
	var bounds := ordered_contexts[0].get_draw_bounds()
	for context in ordered_contexts:
		var context_bounds := context.get_draw_bounds()
		bounds = bounds.expand(context_bounds.position)
		bounds = bounds.expand(context_bounds.end)
	print(bounds)
	if bounds.size.x <= 0 or bounds.size.y <= 0:
		return
	texture = DrawableTexture2D.new()
	texture.setup(bounds.size.x, bounds.size.y, DrawableTexture2D.DRAWABLE_FORMAT_RGBA8, Color.TRANSPARENT)
	
	var outline_mat := ShaderMaterial.new()
	outline_mat.shader = OUTLINE_BLIT_SHADER
	
	for context in ordered_contexts:
		texture = context.render_blit(texture, bounds, outline_mat)
	#draw_rect(bounds, Color.WHITE, false)
	draw_texture_rect_region(texture, bounds, Rect2i(Vector2i.ZERO, bounds.size))


func get_root_bone() -> PaperBone2D:
	for child in get_children():
		if child is PaperBone2D:
			return child
	return null

func flatten_rc_table(rc_table: Dictionary[int, Array]) -> Array[PaperBone2D.RenderContext]:
	var z_indicies := rc_table.keys()
	var min_z := z_indicies.reduce(mini, 999)
	var max_z := z_indicies.reduce(maxi, -999)
	
	var output: Array[PaperBone2D.RenderContext] = []
	for z in range(min_z, max_z + 1):
		if rc_table.has(z):
			var bones_in_z := rc_table[z]
			output.append_array(bones_in_z)
	return output
