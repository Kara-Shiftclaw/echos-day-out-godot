extends Area2D

const EXPLOSION_IMPULSE := 384.

@onready var anim: AnimationPlayer = $AnimationPlayer

func on_hit() -> void:
	anim.call_deferred("play", "explode")

func explosion_contact(other: Node2D) -> void:
	if other is Player:
		var dir := Vector2.from_angle(global_position.angle_to_point(other.global_position))
		other.stop_jump()
		other.velocity = EXPLOSION_IMPULSE * dir
