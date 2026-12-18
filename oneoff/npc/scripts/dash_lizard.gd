extends Node2D

const QUIET_LINEAR := 0.3

@onready var chunk := Util.chunk_of(global_position)

func _ready() -> void:
	Global.multichunk_loaded.connect(Util.on_multichunk_callable(chunk, begin_anim))

func _input(event: InputEvent) -> void:
	if event.is_action("attack") and event.is_pressed() and $AnimationPlayer.is_playing():
		$QuietTimer.start()
		$FireDash.volume_linear = QUIET_LINEAR
		$Bell.volume_linear = QUIET_LINEAR

func begin_anim(cx: int, cy: int) -> void:
	if Vector2i(cx, cy) == chunk:
		$AnimationPlayer.play("dash")
		$AnimationPlayer.seek(0.)
	else:
		$AnimationPlayer.stop()

func quiet_timer_stop() -> void:
	$FireDash.volume_linear = 1.
	$Bell.volume_linear = 1.
