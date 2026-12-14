extends ReferenceRect

const SPEED := 48.
const CHUNK_RELOAD_PAUSE := 0.01

@export var start_at_bottom := false
@export var multichunk_range: ReferenceRect

@onready var chunk := Util.chunk_of(global_position)
@onready var top_y := global_position.y
@onready var bottom_y := global_position.y + size.y
@onready var platform: AnimatableBody2D = $UpDownIcePlatform
@onready var sprite: Sprite2D = $Sprite2D
var cycle: Tween
var chunk_reload_pause := 0.


func _ready() -> void:
	Global.chunk_loaded.connect(on_chunk_load)
	Global.multichunk_loaded.connect(Util.on_multichunk_callable(chunk, on_chunk_load))

func on_chunk_load(cx: int, cy: int) -> void:
	chunk_reload_pause = CHUNK_RELOAD_PAUSE
	if multichunk_range != null and Global.camera.get("is_multichunk"):
		top_y = multichunk_range.global_position.y
		bottom_y = multichunk_range.global_position.y + multichunk_range.size.y
	if (Vector2i(cx, cy) == chunk):
		var duration := (bottom_y - top_y) / SPEED + 0.1
		cycle = create_tween()
		cycle.set_loops()
		if start_at_bottom:
			sprite.global_position.y = bottom_y
			cycle.tween_property(platform, "global_position:y", top_y, duration).from(bottom_y).set_trans(Tween.TRANS_SINE)
			cycle.set_ease(Tween.EASE_OUT_IN).tween_property(platform, "global_position:y", bottom_y, duration).set_trans(Tween.TRANS_SINE)
		else:
			sprite.global_position.y = top_y
			cycle.tween_property(platform, "global_position:y", bottom_y, duration).from(top_y).set_trans(Tween.TRANS_SINE)
			cycle.tween_property(platform, "global_position:y", top_y, duration).set_trans(Tween.TRANS_SINE)
	elif cycle != null:
		cycle.kill()
		cycle = null

func _physics_process(delta: float) -> void:
	if chunk_reload_pause <= 0:
		sprite.global_position = platform.global_position
	else:
		chunk_reload_pause -= delta
