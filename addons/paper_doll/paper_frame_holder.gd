@abstract
@tool
class_name PaperFrameHolder
extends Node2D

const INFILL_SPLIT_MATERIAL := preload("res://addons/paper_doll/split/infill_split_mat.tres")

signal frame_changed()

@export var frames: Array[PaperFrame]
var current_frame_id := 0:
	set(value):
		if value != current_frame_id and value >= 0 and value < frames.size():
			on_set_frame(value)
			current_frame_id = value
			queue_redraw()
			frame_changed.emit()
var default_frame_id := 0

@export var root_texture: Texture2D
@export var hard_outline_color := Color.BLACK
@export var soft_outline_color := Color.DARK_SLATE_GRAY
@export var outline_mapped_color := Color.BLACK
@export var hard_outline_overlay_color := Color.BLACK
@export_storage var texture_infill: DrawableTexture2D
@export_storage var texture_hard_outline: DrawableTexture2D
@export_storage var texture_soft_outline: DrawableTexture2D

func _ready() -> void:
	if frames.is_empty():
		add_frame(PaperFrame.new("default"))


func current_frame() -> PaperFrame:
	return frames[current_frame_id]

func add_frame(frame: PaperFrame) -> void:
	frames.append(frame)
	notify_property_list_changed()

func insert_frame(frame: PaperFrame, index: int) -> void:
	frames.insert(index, frame)
	if current_frame_id >= index:
		current_frame_id += 1
	notify_property_list_changed()

func find_frame(frame: PaperFrame) -> int:
	return frames.find(frame)

func remove_frame(index: int) -> void:
	if current_frame_id >= index:
		current_frame_id -= 1
	frames.remove_at(index)
	notify_property_list_changed()

func erase_frame(frame: PaperFrame) -> void:
	var index := find_frame(frame)
	remove_frame(index)

func on_set_frame(new_frame: int) -> void:
	pass


func _get_property_list() -> Array[Dictionary]:
	var frame_names := frames.map(PaperFrame.extract_name)
	return [
		{
			"name": "current_frame_id",
			"type": TYPE_INT,
			"hint": PROPERTY_HINT_ENUM,
			"hint_string": ",".join(frame_names)
		},
		{
			"name": "default_frame_id",
			"type": TYPE_INT,
			"hint": PROPERTY_HINT_ENUM,
			"hint_string": ",".join(frame_names)
		}
	]

func split_textures() -> void:
	if root_texture == null:
		texture_infill = null
		texture_hard_outline = null
		texture_soft_outline = null
		return
	
	var w := root_texture.get_width()
	var h := root_texture.get_height()
	texture_infill = DrawableTexture2D.new()
	texture_hard_outline = DrawableTexture2D.new()
	texture_soft_outline = DrawableTexture2D.new()
	texture_infill.setup(w, h, DrawableTexture2D.DRAWABLE_FORMAT_RGBA8, Color.TRANSPARENT)
	texture_hard_outline.setup(w, h, DrawableTexture2D.DRAWABLE_FORMAT_RGBA8, Color.TRANSPARENT)
	texture_soft_outline.setup(w, h, DrawableTexture2D.DRAWABLE_FORMAT_RGBA8, Color.TRANSPARENT)
	
	texture_infill.blit_rect_multi(
		Rect2i(0, 0, w, h), 
		[root_texture], 
		[texture_hard_outline, texture_soft_outline], 
		Color.WHITE, 
		0, 
		INFILL_SPLIT_MATERIAL)
