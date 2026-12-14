extends CharacterBody2D

const ACCELERATION := 192.
const MAX_SPEED := 64.

@export var moving_right := true

@onready var load_pos := global_position
@onready var load_chunk := Util.chunk_of(load_pos)
@onready var load_moving := moving_right
@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var edge_l: RayCast2D = $EdgeL
@onready var edge_r: RayCast2D = $EdgeR

func _ready() -> void:
	Global.chunk_loaded.connect(on_chunk_load)
	Global.multichunk_loaded.connect(Util.on_multichunk_callable(load_chunk, on_chunk_load))

func _physics_process(delta: float) -> void:
	if !anim.is_playing():
		velocity.x = move_toward(velocity.x, MAX_SPEED * Util.sign(moving_right), ACCELERATION * delta)
		move_and_slide()
		
		if (is_on_facing_wall() or outside_chunk()):
			velocity.x = 0.
			anim.play("pause")

func on_chunk_load(cx: int, cy: int) -> void:
	global_position = load_pos
	moving_right = load_moving
	velocity = Vector2.ZERO
	if Vector2i(cx, cy) == load_chunk:
		process_mode = Node.PROCESS_MODE_INHERIT
	else:
		process_mode = Node.PROCESS_MODE_DISABLED

func switch_direction() -> void:
	moving_right = !moving_right

func outside_chunk() -> bool:
	if Global.camera != null:
		var chunk_bounds := Global.camera.chunk_bounds()
		return Util.outside_bounds_in_direction(moving_right, chunk_bounds, edge_l, edge_r)
	return false

func is_on_facing_wall() -> bool:
	var facing_ray := edge_r if moving_right else edge_l
	return is_on_wall() and facing_ray.is_colliding()
