@tool
class_name PaperBoneFrame
extends PaperFrame

@export var bone_positions: Dictionary[NodePath, Vector2i]

func set_bone_position(bone_path: NodePath, position: Vector2i):
	bone_positions[bone_path] = position

func erase_bone_position(bone_path: NodePath):
	bone_positions.erase(bone_path)
