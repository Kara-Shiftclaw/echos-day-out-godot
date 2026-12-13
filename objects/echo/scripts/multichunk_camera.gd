extends FollowCamera

const MULTICHUNK_FLAG := "fogged_lens"
const HALF_ROOM_SIZE := Util.ROOM_SIZE / 2.
const CENTER_OFFSET := Vector2.ONE * HALF_ROOM_SIZE
const NULL_MULTICHUNK := Rect2i(-999, -999, 0, 0)

@export var multichunk_rect_parent: Node
var is_multichunk := false
var multichunks: Array[Rect2i] = []
var cur_multichunk := NULL_MULTICHUNK

func _ready() -> void:
	is_multichunk = Global.flags.get(MULTICHUNK_FLAG, false)
	for child in multichunk_rect_parent.get_children():
		if child is ReferenceRect:
			multichunks.append(Rect2i(Util.chunk_of(child.global_position), Util.chunk_of(child.size)))
	super()

func _process(_delta: float) -> void:
	if follow_echo:
		if is_multichunk:
			global_position = Global.echo.global_position - CENTER_OFFSET
		recalculate_chunk()

func recalculate_chunk() -> void:
	if !is_multichunk:
		super()
	else:
		var new_chunk := Util.chunk_of(Global.echo.global_position)
		if new_chunk != chunk or cur_multichunk == NULL_MULTICHUNK:
			chunk = new_chunk
			if !cur_multichunk.has_point(new_chunk):
				var stage_transition: StageTransition = stage_transition_spaces.get(new_chunk)
				if stage_transition != null and stage_transition.enabled:
					perform_stage_transition(stage_transition, new_chunk)
				else:
					determine_new_multichunk()

func determine_new_multichunk() -> void:
	for multichunk in multichunks:
		if multichunk.has_point(chunk):
			cur_multichunk = multichunk
			limit_left = floori(multichunk.position.x * Util.ROOM_SIZE - HALF_ROOM_SIZE)
			limit_right = floori(multichunk.end.x * Util.ROOM_SIZE - HALF_ROOM_SIZE)
			limit_top = floori(multichunk.position.y * Util.ROOM_SIZE - HALF_ROOM_SIZE)
			limit_bottom = floori(multichunk.end.y * Util.ROOM_SIZE - HALF_ROOM_SIZE)
			Global.load_multichunk(multichunk)
			return

func chunk_bounds() -> Rect2:
	if is_multichunk:
		return Rect2(cur_multichunk.position * Util.ROOM_SIZE, cur_multichunk.size * Util.ROOM_SIZE)
	else:
		return super()
