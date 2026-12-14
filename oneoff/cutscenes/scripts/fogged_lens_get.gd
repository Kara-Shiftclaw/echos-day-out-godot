extends Area2D

signal grabbed()

func _ready() -> void:
	if Global.flags.get("fogged_lens", false):
		queue_free()

func on_grab() -> void:
	hide()
	$CollisionShape2D.queue_free()
	await Global.echo.land_on_floor
	grabbed.emit()
	queue_free()
