@tool
extends HBoxContainer

const BoneSelector := preload("res://addons/paper_doll/editor/bone_selector.gd")
const SCENE := preload("res://addons/paper_doll/editor/bone_selector.tscn")

var frame: PaperBoneFrame
var joint_path: NodePath
var bone_name: String
var button_group: ButtonGroup


signal bone_selected(joint_path: NodePath)
signal bone_deleted(joint_path: NodePath)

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

func auto_enable() -> void:
	$Enabled.button_pressed = true

func on_enabled_pressed() -> void:
	bone_selected.emit(joint_path)

func on_delete_pressed() -> void:
	bone_deleted.emit(joint_path)
