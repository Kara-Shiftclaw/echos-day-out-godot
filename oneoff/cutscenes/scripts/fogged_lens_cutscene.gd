extends ColorRect

const TEXT_SCRIPT_BASE := preload("res://menu/dialogue/view/text_script_base.tscn")
const UPGRADE_BOX_PATH := "res://menu/dialogue/view/textengine_upgrade.tscn"
const FOGGED_LENS_GET_TEXTURE := preload("res://assets/gfx/fogged_lens_get.png")
const MultichunkCamera := preload("res://objects/echo/scripts/multichunk_camera.gd")

@onready var text_script: AbstractTextScript = $TextScriptBase


func _ready() -> void:
	text_script.apply(TextScript)

func start() -> void:
	$AnimationPlayer.play("cutscene")


class TextScript:
	extends AbstractTextScript
	
	func msg_get() -> void:
		var upgrade_box := load_textbox(UPGRADE_BOX_PATH)
		upgrade_box.textbox.icon_texture = FOGGED_LENS_GET_TEXTURE
		upgrade_box.textbox.region = Rect2(40. * Global.weight as int, 0., 40., 40.)
		await upgrade_box.txt(self, "FOGGED_LENS_GET")
	
	func msg_1() -> void:
		await txt("FOGGED_LENS_1")
	
	func msg_2() -> void:
		await txt("FOGGED_LENS_2")
	
	func msg_3() -> void:
		(Global.camera as MultichunkCamera).is_multichunk = true
		Global.flags.set(MultichunkCamera.MULTICHUNK_FLAG, true)
		await txt_r("FOGGED_LENS", 3, 6)
