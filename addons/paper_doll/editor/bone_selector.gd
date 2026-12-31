@tool
extends HBoxContainer

const BoneSelector := preload("res://addons/paper_doll/editor/bone_selector.gd")
const SCENE := preload("res://addons/paper_doll/editor/bone_selector.tscn")

var frame: PaperBoneFrame
var joint_path: NodePath
var bone_name: String
var button_group: ButtonGroup

static func instantiate(bone: PaperBone2D, frame_: PaperBoneFrame, child_bone: PaperBone2D, button_group_: ButtonGroup) -> BoneSelector:
	var selector: BoneSelector = SCENE.instantiate()
	selector.bone_name = child_bone.name
	selector.frame = frame_
	selector.joint_path = bone.get_path_to(child_bone)
	selector.button_group = button_group_
	return selector

func _ready() -> void:
	$BoneName.text = bone_name
	$Enabled.button_group = button_group
