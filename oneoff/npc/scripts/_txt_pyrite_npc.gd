extends AbstractTextScript

const UPGRADE_BOX_PATH := "res://menu/dialogue/view/textengine_upgrade.tscn"
const CATSEYE_GET_TEXTURE := preload("res://assets/gfx/catseye_get.png")
const FLAG := "yellow_catseye"

@onready var anim: AnimationPlayer = $"../AnimationPlayer"
@export var point_up: Sprite2D
@export var leave_detect_shape: CollisionShape2D

var has_eye := true


func script() -> void:
	point_up.frame = Global.weight as int
	await txt("YELLOW_BATSEYE_PYRITE_1")
	default_textbox.hide()
	anim.play("pyrite_emerge")
	var walker := CutsceneWalker.instantiate()
	walker.x_destination = point_up.global_position.x
	walker.face_right_on_deletion = false
	add_child(walker)
	await anim.animation_finished
	
	await txt("YELLOW_BATSEYE_PYRITE_2")
	await txt("YELLOW_BATSEYE_PYRITE_3")
	anim.play("close_eyes")
	await txt("YELLOW_BATSEYE_PYRITE_4")
	anim.play("stand")
	await txt("YELLOW_BATSEYE_PYRITE_5")
	await txt("YELLOW_BATSEYE_PYRITE_6")
	anim.play("close_eyes")
	await txt("YELLOW_BATSEYE_PYRITE_7")
	anim.play("stand")
	await txt("YELLOW_BATSEYE_PYRITE_8")
	anim.play("smug")
	await txt("YELLOW_BATSEYE_PYRITE_9")
	anim.play("stand")
	await txt("YELLOW_BATSEYE_PYRITE_10")
	anim.play("point_up")
	Global.echo.hide()
	point_up.show()
	await txt("YELLOW_BATSEYE_PYRITE_11")
	anim.play("smug")
	Global.echo.show()
	point_up.hide()
	await txt("YELLOW_BATSEYE_PYRITE_12")
	anim.play("stand")
	await txt("YELLOW_BATSEYE_PYRITE_13")
	await txt("YELLOW_BATSEYE_PYRITE_14")
	anim.play("close_eyes")
	await txt("YELLOW_BATSEYE_PYRITE_15")
	
	anim.play("remove_eye")
	await anim.animation_finished
	var upgrade_box := load_textbox(UPGRADE_BOX_PATH)
	upgrade_box.textbox.icon_texture = CATSEYE_GET_TEXTURE
	upgrade_box.textbox.region = Rect2(40. * Global.weight as int, 120., 40., 40.)
	await upgrade_box.txt(self, "YELLOW_BATSEYE_GET")
	upgrade_box.textbox.hide()
	await txt("YELLOW_BATSEYE_PYRITE_16")
	anim.play("close_eyes_no_eye")
	await txt("YELLOW_BATSEYE_PYRITE_17")
	leave_detect_shape.set_deferred("disabled", false)
	Global.flags[FLAG] = true

func ignored_script() -> void:
	anim.play("smug_no_eye")
	default_textbox.move_always = true
	await txt("PYRITE_NPC_IGNORE")
	leave_detect_shape.set_deferred("disabled", true)
