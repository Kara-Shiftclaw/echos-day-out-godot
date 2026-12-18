class_name FollowCamera
extends Camera2D

const BASE_OFFSET := Vector2(64., 64.)

var chunk := Vector2i(9999, 9999)

@export var stage_transition_parent: Node
@export var follow_echo := true

var stage_transition_spaces: Dictionary[Vector2i, StageTransition]

func _ready() -> void:
	Global.camera = self
	if stage_transition_parent != null:
		if stage_transition_parent.is_node_ready():
			calculate_stage_transitions()
		else:
			print("Awaiting readiness to calculate stage transitions...")
			stage_transition_parent.ready.connect(calculate_stage_transitions)

func _process(_delta: float) -> void:
	if follow_echo:
		recalculate_chunk()

func recalculate_chunk() -> void:
	var new_chunk := (Global.echo.global_position / Util.ROOM_SIZE).floor() as Vector2i
	if new_chunk != chunk:
		var stage_transition: StageTransition = stage_transition_spaces.get(new_chunk)
		if stage_transition != null and stage_transition.enabled:
			perform_stage_transition(stage_transition, new_chunk)
		else:
			chunk = new_chunk
			Global.load_chunk(chunk.x, chunk.y)
	global_position = chunk * Util.ROOM_SIZE

func calculate_stage_transitions() -> void:
	for stage_transition: StageTransition in stage_transition_parent.get_children():
		for room in stage_transition.get_all_rooms():
			stage_transition_spaces[Vector2i(room)] = stage_transition
	print(stage_transition_spaces)

func perform_stage_transition(stage_transition: StageTransition, new_chunk: Vector2i) -> void:
	Global.can_pause = false
	Global.add_explored_space(new_chunk.x, new_chunk.y)
	var transition_other_side := Vector2(new_chunk - chunk) * (Util.ROOM_SIZE + 1.)
	var new_world_offset := Global.echo.global_position + transition_other_side - stage_transition.global_position
	var transition_chunk_offset := ((Global.echo.global_position - stage_transition.global_position) / Util.ROOM_SIZE).floor() as Vector2i
	var other_transition_path = stage_transition.get_other_transition_path()
	var jumping_up := new_chunk.y == chunk.y - 1
	
	var transition := Echo.DeathScreen.instantiate()
	Global.add_camera_child(transition)
	transition.halfway.connect(func():
		Global.load_new_stage(stage_transition.other_stage, new_world_offset, transition_chunk_offset, other_transition_path, jumping_up)
		Global.can_pause = true
	)

func chunk_bounds() -> Rect2:
	return Rect2(global_position, Vector2(Util.ROOM_SIZE, Util.ROOM_SIZE))

func screen_shake() -> void:
	offset.x += randf_range(-2., 2.)
	offset.y += randf_range(-2., 2.)
	get_tree().create_timer(0.1).timeout.connect(func():
		offset = BASE_OFFSET
	)
