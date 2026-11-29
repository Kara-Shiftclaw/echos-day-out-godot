extends AbstractTextScript

const UPGRADE_BOX_PATH := "res://menu/dialogue/view/textengine_upgrade.tscn"
const CATSEYE_GET_TEXTURE := preload("res://assets/gfx/catseye_get.png")
const Splicer := preload("res://objects/enemies/splicer.gd")
const FLAG := "orange_catseye"

enum Event {
	EntranceAreaTouched,
	CatInteracted,
	PlanInteracted,
	CatseyeGrabbed,
}

@export var entrance_area: Node2D
@export var cat_anim: AnimationPlayer
@export var splicer: Splicer
@export var catseye: Node2D
@export var cat_hitbox: CollisionPolygon2D
var event: Event
var has_seen_intro := false
var has_seen_plan := false
var is_catering := false
var grabbed_catseye := false
var splicer_killed := false
var splicer_ignored := false
var talked_too_much := false
var return_talk := false


func _ready() -> void:
	if Global.flags.get(FLAG, false):
		entrance_area.queue_free()
		catseye.queue_free()
		return_talk = true
		talked_too_much = true
	var splicer_em: EnemyManager = splicer.get_node("EnemyManager")
	splicer_em.die.connect(on_splicer_killed)


func on_entrance_area_touched() -> void:
	event = Event.EntranceAreaTouched
	await start()

func on_cat_interacted() -> void:
	event = Event.CatInteracted
	await start()

func on_plan_interacted() -> void:
	event = Event.PlanInteracted
	await start()

func on_catseye_grabbed() -> void:
	event = Event.CatseyeGrabbed
	await start()

func script() -> void:
	match event:
		Event.EntranceAreaTouched:
			await entrance_area_touched()
		Event.CatInteracted:
			await cat_interacted()
		Event.PlanInteracted:
			await plan_interacted()
		Event.CatseyeGrabbed:
			await catseye_grabbed()


func entrance_area_touched() -> void:
	if !has_seen_intro:
		var option_box := load_option_box()
		is_catering = await opt_txt("ORANGE_CATSEYE_CAT_Q", [
			opt("YES"),
			opt("NO"),
		], option_box) == 0
		cat_anim.play("point")
		if is_catering:
			await txt("ORANGE_CATSEYE_CAT_YES")
		else:
			await txt("ORANGE_CATSEYE_CAT_NO")
		cat_anim.play("kick_back")
		has_seen_intro = true
	elif grabbed_catseye:
		cat_anim.play("look")
		if is_catering:
			await txt("ORANGE_CATSEYE_CAT_REALIZATION_YES")
		else:
			await txt("ORANGE_CATSEYE_CAT_REALIZATION_NO")
		cat_anim.play("point")
		await txt("ORANGE_CATSEYE_CAT_REALIZATION_2")
		splicer.arena_start()
		cat_anim.play("kick_back")
		Global.chunk_loaded.connect(on_splicer_ignored.unbind(2))
		cat_hitbox.set_deferred("disabled", true)
		entrance_area.queue_free()
		talked_too_much = true

func cat_interacted() -> void:
	if splicer_killed:
		await txt_r("ORANGE_CATSEYE_CAT_DEFEAT_GUARD", 1, 3)
		splicer_killed = false
	elif splicer_ignored:
		await txt_r("ORANGE_CATSEYE_CAT_RUN_AWAY", 1, 2)
		cat_anim.play("look")
		await txt("ORANGE_CATSEYE_CAT_RUN_AWAY_3")
		cat_anim.play("kick_back")
		splicer_ignored = false
	elif has_seen_plan:
		cat_anim.play("point")
		var option_box := load_option_box()
		match await opt_txt("ORANGE_CATSEYE_CAT_PLAN_Q", [
			opt("ORANGE_CATSEYE_CAT_PLAN_OPT_GOOD"),
			opt("ORANGE_CATSEYE_CAT_PLAN_OPT_MID"),
			opt("ORANGE_CATSEYE_CAT_PLAN_OPT_BAD"),
		], option_box):
			0:
				await txt("ORANGE_CATSEYE_CAT_PLAN_GOOD")
			1:
				await txt("ORANGE_CATSEYE_CAT_PLAN_MID")
			2:
				await txt("ORANGE_CATSEYE_CAT_PLAN_BAD")
		cat_anim.play("kick_back")
		has_seen_plan = false
	elif return_talk:
		await txt_r("ORANGE_CATSEYE_CAT_RETURN", 1, 2)
		return_talk = false
	elif talked_too_much:
		await txt("ORANGE_CATSEYE_CAT_TALK_TOO_MUCH")
	elif is_catering:
		await txt("ORANGE_CATSEYE_CAT_YES_R")
	else:
		await txt("ORANGE_CATSEYE_CAT_NO_R")

func plan_interacted() -> void:
	var option_box := load_option_box()
	has_seen_plan = await opt_txt("ORANGE_CATSEYE_PLAN_Q", [
		opt("YES"),
		opt("NO"),
	], option_box) == 0
	if has_seen_plan:
		await txt_r("ORANGE_CATSEYE_PLAN_YES", 1, 3)
	else:
		await txt("ORANGE_CATSEYE_PLAN_NO")

func catseye_grabbed() -> void:
	var upgrade_box := load_textbox(UPGRADE_BOX_PATH)
	upgrade_box.textbox.icon_texture = CATSEYE_GET_TEXTURE
	upgrade_box.textbox.region = Rect2(40. * Global.weight as int, 80., 40., 40.)
	await upgrade_box.txt(self, "ORANGE_CATSEYE_GET")
	Global.flags[FLAG] = true
	grabbed_catseye = true
	catseye.queue_free()


func on_catseye_touch() -> void:
	catseye.hide()
	if Global.echo.is_on_floor():
		await on_catseye_grabbed()
	elif !Global.echo.land_on_floor.is_connected(on_catseye_grabbed):
		Global.echo.land_on_floor.connect(on_catseye_grabbed, ConnectFlags.CONNECT_ONE_SHOT)

func on_splicer_killed() -> void:
	if !splicer_ignored:
		splicer_killed = true
	if Global.chunk_loaded.is_connected(on_splicer_ignored):
		print("Disconnecting Splicer ignore")
		Global.chunk_loaded.disconnect(on_splicer_ignored)
	cat_hitbox.set_deferred("disabled", false)

func on_splicer_ignored() -> void:
	if !splicer_killed:
		splicer_ignored = true
	cat_hitbox.set_deferred("disabled", false)
