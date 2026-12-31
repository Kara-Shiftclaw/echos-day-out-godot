@tool
extends EditorDock

const BoneSelector := preload("res://addons/paper_doll/editor/bone_selector.gd")

@onready var frame_display: Sprite2D = $SubViewportDisplay/FrameDisplay
@onready var selection: EditorSelection = EditorInterface.get_selection()
@onready var set_origin_button: Button = $SubViewportDisplay/UiVBox/OptionsHBox/SetOrigin
@onready var draw_bounds_button: Button = $SubViewportDisplay/UiVBox/OptionsHBox/DrawBounds
@onready var place_bones_button: Button = $SubViewportDisplay/UiVBox/OptionsHBox/PlaceBones
@onready var frame_selector: MenuButton = $SubViewportDisplay/UiVBox/OptionsHBox/FrameSelector
@onready var remove_frame_button: Button = $SubViewportDisplay/UiVBox/OptionsHBox/RemoveFrame
@onready var sync_frames_button: Button = $SubViewportDisplay/UiVBox/OptionsHBox/SyncFrames
@onready var hotkey_buttons: Array[Button] = [
	$SubViewportDisplay/FrameHotkeys/Hotkey1,
	$SubViewportDisplay/FrameHotkeys/Hotkey2,
	$SubViewportDisplay/FrameHotkeys/Hotkey3,
	$SubViewportDisplay/FrameHotkeys/Hotkey4,
]
@onready var bone_selectors_box: ScrollContainer = $SubViewportDisplay/UiVBox/BoneSelectors
@onready var bone_selectors_list: VBoxContainer = $SubViewportDisplay/UiVBox/BoneSelectors/VBoxContainer
@onready var bone_selectors_add_new: MenuButton = $SubViewportDisplay/UiVBox/BoneSelectors/VBoxContainer/AddNew

@onready var draw_bounds_full_display: Sprite2D = $SubViewportDisplay/FrameDisplay/DrawBoundsFullDisplay
@onready var draw_bounds_rect: ReferenceRect = $SubViewportDisplay/FrameDisplay/DrawBoundsRect
@onready var origin_sprite: Sprite2D = $SubViewportDisplay/FrameDisplay/Origin
@onready var add_frame_popup: PopupPanel = $AddFramePopup
@onready var add_frame_name: LineEdit = $AddFramePopup/VBoxContainer/LineEdit
@onready var hotkey_popup: PopupPanel = $FrameHotkeyPopup
@onready var hotkey_relative_check: Button = $FrameHotkeyPopup/VBoxContainer/RelativeFrame/CheckBox
@onready var hotkey_relative_value: SpinBox = $FrameHotkeyPopup/VBoxContainer/RelativeFrame/Value
@onready var hotkey_specific_check: Button = $FrameHotkeyPopup/VBoxContainer/SpecificFrame/CheckBox
@onready var hotkey_specific_value: OptionButton = $FrameHotkeyPopup/VBoxContainer/SpecificFrame/Value

var dragging := false
var editing_mouse_down := false
var draw_bounds_origin := Vector2i.ZERO
var has_mouse := false
var frame_holder: PaperFrameHolder = null:
	set(value):
		frame_holder = value
		sync_frame_holder()
var editing_frame_id: int:
	set(value):
		editing_frame_id = value
		sync_editing_frame_id()
var plugin: EditorPlugin
var hotkeys: Array[FrameHotkey] = [
	FrameHotkey.new(true, -2),
	FrameHotkey.new(true, -1),
	FrameHotkey.new(true, 1),
	FrameHotkey.new(true, 2),
]
var editing_hotkey: FrameHotkey
var bone_selectors: Array[BoneSelector] = []
var selected_joint: NodePath = ""

func _input(event: InputEvent) -> void:
	if has_mouse and frame_holder != null:
		if event is InputEventMouseButton:
			var mb_event := event as InputEventMouseButton
			var factor := mb_event.factor if mb_event.factor != 0 else 1.
			if mb_event.button_index == MOUSE_BUTTON_WHEEL_UP:
				frame_display.scale += frame_display.scale * 0.1 * factor
				origin_sprite.scale = Vector2(1. / frame_display.scale.x, 1. / frame_display.scale.y)
			elif mb_event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				frame_display.scale -= frame_display.scale * 0.1 * factor
				origin_sprite.scale = Vector2(1. / frame_display.scale.x, 1. / frame_display.scale.y)
			elif mb_event.button_index == MOUSE_BUTTON_MIDDLE:
				dragging = mb_event.pressed
			elif mb_event.button_index == MOUSE_BUTTON_LEFT:
				editing_mouse_down = mb_event.pressed
				if editing_mouse_down:
					var relative_mouse_pos := frame_display.get_local_mouse_position()
					var cur_frame := frame_holder.frames[editing_frame_id]
					var mouse_pos_rounded := relative_mouse_pos.round() as Vector2i
					if draw_bounds_button.button_pressed:
						draw_bounds_origin = mouse_pos_rounded
						update_draw_bounds(cur_frame, Vector2i.ZERO, true)
					elif set_origin_button.button_pressed:
						update_origin(cur_frame, mouse_pos_rounded, true)
					elif !selected_joint.is_empty():
						update_selected_joint_position(cur_frame, mouse_pos_rounded, true)
		elif event is InputEventMouseMotion:
			if dragging:
				var mm_event := event as InputEventMouseMotion
				frame_display.position += mm_event.relative
			elif editing_mouse_down:
				var relative_mouse_pos := frame_display.get_local_mouse_position()
				var cur_frame := frame_holder.frames[editing_frame_id]
				var mouse_pos_rounded := relative_mouse_pos.round() as Vector2i
				if draw_bounds_button.button_pressed:
					var draw_offset := mouse_pos_rounded - draw_bounds_origin
					update_draw_bounds(cur_frame, draw_offset, false)
				elif set_origin_button.button_pressed:
					update_origin(cur_frame, mouse_pos_rounded, false)
				elif !selected_joint.is_empty():
					update_selected_joint_position(cur_frame, mouse_pos_rounded, false)
		elif event is InputEventKey and frame_holder != null and sync_frames_button.pressed:
			var key_event := event as InputEventKey
			var hotkey: FrameHotkey = null
			if key_event.keycode == KEY_Z:
				hotkey = hotkeys[0]
			if key_event.keycode == KEY_X:
				hotkey = hotkeys[1]
			if key_event.keycode == KEY_C:
				hotkey = hotkeys[2]
			if key_event.keycode == KEY_V:
				hotkey = hotkeys[3]
			
			if hotkey != null:
				if key_event.is_pressed():
					frame_holder.current_frame_id = hotkey.get_frame_id(editing_frame_id)
				else:
					frame_holder.current_frame_id = editing_frame_id

func _ready() -> void:
	selection.selection_changed.connect(on_selection_changed)
	frame_selector.get_popup().id_pressed.connect(func(id: int) -> void:
		self.editing_frame_id = id
		if sync_frames_button.button_pressed and frame_holder != null:
			frame_holder.current_frame_id = id
	)
	bone_selectors_add_new.get_popup().id_pressed.connect(add_bone_position)
	on_selection_changed()

func on_selection_changed() -> void:
	self.frame_holder = null
	for selected in selection.get_selected_nodes():
		if selected is PaperFrameHolder:
			self.frame_holder = selected
			return

func on_mouse_entered() -> void:
	has_mouse = true

func on_mouse_exited() -> void:
	if !dragging:
		has_mouse = false

func on_add_frame_pressed() -> void:
	add_frame_popup.position = get_window().position as Vector2 + get_global_mouse_position()
	add_frame_name.clear()
	on_add_frame_name_changed("")
	add_frame_popup.show()
	add_frame_name.grab_focus()

func on_add_frame_name_changed(new_name: String) -> void:
	var add_frame_confirm_button: Button = $AddFramePopup/VBoxContainer/Button
	var validation_errs := valid_new_frame_name(new_name)
	if validation_errs.is_empty():
		add_frame_confirm_button.disabled = false
		add_frame_confirm_button.tooltip_text = "Add the frame name."
	else:
		add_frame_confirm_button.disabled = true
		add_frame_confirm_button.tooltip_text = "\n".join(validation_errs)

func on_hotkey_description_clicked(index: int) -> void:
	var hotkey := hotkeys[index]
	hotkey_specific_value.clear()
	if frame_holder != null:
		for frame in frame_holder.frames:
			hotkey_specific_value.add_item(frame.name)
	
	if hotkey.is_relative:
		hotkey_relative_check.button_pressed = true
		hotkey_relative_value.value = hotkey.value
		hotkey_relative_value.editable = true
		hotkey_specific_value.selected = -1
		hotkey_specific_value.disabled = true
	else:
		hotkey_specific_check.button_pressed = true
		if frame_holder != null and hotkey.value < frame_holder.frames.size():
			hotkey_specific_value.selected = hotkey.value
		hotkey_specific_value.disabled = false
		hotkey_relative_value.value = 0
		hotkey_relative_value.editable = false
	
	editing_hotkey = hotkey
	hotkey_popup.position = get_window().position as Vector2 + get_global_mouse_position()
	hotkey_popup.show()

func on_joint_selected(path_from_bone: NodePath) -> void:
	var bone_frame: PaperBoneFrame = frame_holder.frames[editing_frame_id]
	selected_joint = path_from_bone
	origin_sprite.show()
	origin_sprite.position = bone_frame.bone_positions.get_or_add(selected_joint, Vector2.ZERO)


func hotkey_edit_relative_checked() -> void:
	if editing_hotkey != null:
		hotkey_relative_value.editable = true
		hotkey_specific_value.disabled = true
		editing_hotkey.is_relative = true
		editing_hotkey.value = hotkey_relative_value.value
		sync_editing_frame_id()

func hotkey_edit_specific_checked() -> void:
	if editing_hotkey != null:
		hotkey_specific_value.disabled = false
		hotkey_relative_value.editable = false
		editing_hotkey.is_relative = false
		editing_hotkey.value = hotkey_specific_value.selected
		sync_editing_frame_id()

func hotkey_relative_value_updated(value: float) -> void:
	var rounded := roundi(value)
	if editing_hotkey != null and editing_hotkey.is_relative:
		editing_hotkey.value = rounded
		sync_editing_frame_id()

func hotkey_specific_value_updated(value: int) -> void:
	if editing_hotkey != null and !editing_hotkey.is_relative:
		editing_hotkey.value = value
		sync_editing_frame_id()


func update_draw_bounds(cur_frame: PaperFrame, draw_offset: Vector2i, new_action: bool) -> void:
	var undo_redo := plugin.get_undo_redo()
	undo_redo.create_action("Update bounds for frame \"{0}\"".format([cur_frame.name]),
		UndoRedo.MERGE_DISABLE if new_action else UndoRedo.MERGE_ENDS)
	undo_redo.add_undo_property(cur_frame, "region_rect", cur_frame.region_rect)
	undo_redo.add_undo_method(self, "sync_editing_frame_id")
	undo_redo.add_undo_method(frame_holder, "queue_redraw")
	var new_rect = Rect2i(draw_bounds_origin, draw_offset).abs()
	undo_redo.add_do_property(cur_frame, "region_rect", new_rect)
	undo_redo.add_do_method(self, "sync_editing_frame_id")
	undo_redo.add_do_method(frame_holder, "queue_redraw")
	undo_redo.commit_action()

func update_origin(cur_frame: PaperFrame, position: Vector2i, new_action: bool) -> void:
	var undo_redo := plugin.get_undo_redo()
	undo_redo.create_action("Update origin for frame \"{0}\"".format([cur_frame.name]),
		UndoRedo.MERGE_DISABLE if new_action else UndoRedo.MERGE_ENDS)
	undo_redo.add_undo_property(cur_frame, "origin", cur_frame.origin)
	undo_redo.add_undo_method(self, "sync_editing_frame_id")
	undo_redo.add_undo_method(frame_holder, "queue_redraw")
	undo_redo.add_do_property(cur_frame, "origin", position)
	undo_redo.add_do_method(self, "sync_editing_frame_id")
	undo_redo.add_do_method(frame_holder, "queue_redraw")
	undo_redo.commit_action()

func update_selected_joint_position(cur_frame: PaperFrame, position: Vector2i, new_action: bool) -> void:
	var bone_frame: PaperBoneFrame = frame_holder.frames[editing_frame_id]
	var undo_redo := plugin.get_undo_redo()
	undo_redo.create_action("Update origin for frame \"{0}\"".format([cur_frame.name]),
		UndoRedo.MERGE_DISABLE if new_action else UndoRedo.MERGE_ENDS)
	undo_redo.add_undo_method(bone_frame, "set_bone_position", selected_joint, bone_frame.bone_positions.get(selected_joint))
	undo_redo.add_undo_method(self, "sync_editing_frame_id")
	undo_redo.add_undo_method(frame_holder, "queue_redraw")
	undo_redo.add_do_method(bone_frame, "set_bone_position", selected_joint, position)
	undo_redo.add_do_method(self, "sync_editing_frame_id")
	undo_redo.add_do_method(frame_holder, "queue_redraw")
	undo_redo.commit_action()

func add_new_frame() -> void:
	var frame_name := add_frame_name.text
	var frame := PaperFrame.new(frame_name)
	var projected_id := frame_holder.frames.size()
	var undo_redo := plugin.get_undo_redo()
	undo_redo.create_action("Add new frame \"{0}\"".format([frame_name]))
	undo_redo.add_undo_method(frame_holder, "erase_frame", frame)
	undo_redo.add_undo_method(self, "sync_frame_holder")
	undo_redo.add_do_method(frame_holder, "add_frame", frame)
	undo_redo.add_do_property(frame_holder, "current_frame_id", projected_id)
	undo_redo.add_do_method(self, "sync_frame_holder")
	undo_redo.commit_action()
	add_frame_popup.hide()

func remove_frame() -> void:
	var removal_id := editing_frame_id
	var frame := frame_holder.frames[removal_id]
	var undo_redo := plugin.get_undo_redo()
	undo_redo.create_action("Remove frame \"{0}\"".format([frame.name]))
	undo_redo.add_undo_method(frame_holder, "insert_frame", frame, removal_id)
	undo_redo.add_undo_method(self, "sync_frame_holder")
	undo_redo.add_do_method(frame_holder, "remove_frame", removal_id)
	undo_redo.add_do_method(self, "sync_frame_holder")
	undo_redo.commit_action()

func add_bone_position(add_index: int) -> void:
	var bone_name := bone_selectors_add_new.get_popup().get_item_text(add_index)
	var frame: PaperBoneFrame = frame_holder.frames[editing_frame_id]
	var added_bone := frame_holder.get_node_or_null(bone_name)
	if added_bone != null:
		var undo_redo := plugin.get_undo_redo()
		var path := frame_holder.get_path_to(added_bone)
		undo_redo.create_action("Add bone \"{0}\" to frame \"{1}\"".format([bone_name, frame.name]))
		undo_redo.add_undo_method(frame, "erase_bone_position", path)
		undo_redo.add_undo_method(self, "sync_editing_frame_id")
		undo_redo.add_do_method(frame, "set_bone_position", path, Vector2i.ZERO)
		undo_redo.add_do_method(self, "sync_editing_frame_id")
		undo_redo.commit_action()


func sync_frame_holder() -> void:
	var valid_frame_holder := frame_holder != null
	if is_node_ready():
		var frame_selector_popup := frame_selector.get_popup()
		frame_selector_popup.clear(true)
		if valid_frame_holder:
			frame_display.texture = frame_holder.root_texture
			for frame in frame_holder.frames:
				frame_selector_popup.add_item(frame.name)
		else:
			frame_display.texture = null
			remove_frame_button.hide()
		draw_bounds_full_display.texture = frame_display.texture
	
	if valid_frame_holder:
		self.editing_frame_id = frame_holder.current_frame_id
	else:
		self.editing_frame_id = -1

func sync_editing_frame_id() -> void:
	var valid_editing_frame_id = editing_frame_id != -1
	if is_node_ready():
		if valid_editing_frame_id:
			var cur_frame := frame_holder.frames[editing_frame_id]
			var is_bone_frame := cur_frame is PaperBoneFrame
			frame_selector.text = cur_frame.name
			frame_display.region_rect = cur_frame.region_rect
			frame_display.offset = cur_frame.region_rect.position
			place_bones_button.visible = is_bone_frame
			if !is_bone_frame and place_bones_button.button_pressed:
				draw_bounds_button.button_pressed = true
			
			if set_origin_button.button_pressed:
				draw_bounds_full_display.hide()
				draw_bounds_rect.hide()
				bone_selectors_box.hide()
				selected_joint = ""
				origin_sprite.show()
				origin_sprite.position = cur_frame.origin
			elif draw_bounds_button.button_pressed:
				origin_sprite.hide()
				bone_selectors_box.hide()
				selected_joint = ""
				draw_bounds_full_display.show()
				draw_bounds_rect.show()
				draw_bounds_rect.position = cur_frame.region_rect.position
				draw_bounds_rect.size = cur_frame.region_rect.size
			elif place_bones_button.button_pressed and is_bone_frame:
				draw_bounds_full_display.hide()
				draw_bounds_rect.hide()
				if selected_joint.is_empty():
					origin_sprite.hide()
				bone_selectors_box.show()
				for child in bone_selectors_list.get_children():
					if child is BoneSelector:
						child.queue_free()
				bone_selectors.clear()
				bone_selectors_add_new.get_popup().clear(true)
				
				var unused_bones := (frame_holder as PaperBone2D).child_bones.duplicate()
				var button_group := ButtonGroup.new()
				var bone_frame: PaperBoneFrame = cur_frame
				for joint_path in bone_frame.bone_positions.keys():
					var joint_bone: PaperBone2D = frame_holder.get_node(joint_path)
					var selector := BoneSelector.instantiate(frame_holder, cur_frame, joint_bone, button_group)
					bone_selectors_list.add_child(selector)
					if selector.joint_path == selected_joint:
						selector.auto_enable()
						origin_sprite.position = bone_frame.bone_positions.get(selected_joint)
					bone_selectors.append(selector)
					selector.bone_selected.connect(on_joint_selected)
					unused_bones.erase(joint_bone)
				for unused_bone in unused_bones:
					bone_selectors_add_new.get_popup().add_item(unused_bone.name)
				
			remove_frame_button.visible = editing_frame_id != frame_holder.default_frame_id
			sync_hotkey_buttons()
		else:
			draw_bounds_rect.hide()
			origin_sprite.hide()
			place_bones_button.hide()
			bone_selectors_box.hide()

func valid_new_frame_name(new_frame_name: String) -> PackedStringArray:
	if new_frame_name.is_empty():
		return ["The new frame's name cannot be empty."]
	if frame_holder == null:
		return ["Select a Node that extends FrameHolder to add a new frame."]
	for frame in frame_holder.frames:
		if frame.name == new_frame_name:
			return ["Frame name \"{0}\" is already taken.".format([new_frame_name])]
	return []

func sync_hotkey_buttons() -> void:
	for i in range(4):
		if sync_frames_button.button_pressed:
			hotkey_buttons[i].show()
			hotkey_buttons[i].text = get_hotkey_description(i)
		else:
			hotkey_buttons[i].hide()

func get_hotkey_description(index: int) -> String:
	var hotkey_button: String = ["Z", "X", "C", "V"][index]
	var hotkey := hotkeys[index]
	var hotkey_frame_id := hotkey.get_frame_id(editing_frame_id)
	var hotkey_description := hotkey.describe()
	var hotkey_frame_name := "Invalid Frame"
	if frame_holder != null and hotkey_frame_id >= 0 and hotkey_frame_id < frame_holder.frames.size():
		hotkey_frame_name = frame_holder.frames[hotkey_frame_id].name
	return "{0}: {1} ({2})".format([hotkey_button, hotkey_frame_name, hotkey_description])


class FrameHotkey:
	extends RefCounted
	
	var is_relative: bool
	var value: int
	
	func _init(is_relative_ := true, value_ := 0) -> void:
		is_relative = is_relative_
		value = value_
	
	func get_frame_id(cur: int) -> int:
		if is_relative:
			return cur + value
		else:
			return value
	
	func describe() -> String:
		if is_relative:
			if value < 0:
				return "frame - {0}".format([absi(value)])
			else:
				return "frame + {0}".format([value])
		return "Frame #{0}".format([value])
