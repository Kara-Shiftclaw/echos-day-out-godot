@tool
extends EditorPlugin


var dock: EditorDock


func _enable_plugin() -> void:
	# Add autoloads here.
	pass


func _disable_plugin() -> void:
	# Remove autoloads here.
	pass


func _enter_tree() -> void:
	dock = preload("res://addons/paper_doll/editor/paper_doll_editor.tscn").instantiate()
	dock.plugin = self
	add_dock(dock)


func _exit_tree() -> void:
	remove_dock(dock)
	dock.queue_free()
