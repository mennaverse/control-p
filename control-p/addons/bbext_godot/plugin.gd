@tool
extends EditorPlugin


var dock: EditorDock


func _enter_tree() -> void:
	var dock_scene: Control = preload("res://addons/bbext_godot/dock/dock.tscn").instantiate()

	dock = EditorDock.new()
	dock.add_child(dock_scene)

	dock.title = "BBExt"
	dock.default_slot = EditorDock.DOCK_SLOT_BOTTOM

	dock.available_layouts = EditorDock.DOCK_LAYOUT_VERTICAL | EditorDock.DOCK_LAYOUT_FLOATING

	add_dock(dock)


func _exit_tree() -> void:
	remove_dock(dock)
	dock.queue_free()
