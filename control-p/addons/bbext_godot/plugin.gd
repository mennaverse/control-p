@tool
extends EditorPlugin


var dock: EditorDock
var dock_ui: Control
const TOOL_MENU_GENERATE_MANIFEST := "BBExt: Generate Manifest/Spec"


func _enter_tree() -> void:
	var dock_scene: Control = preload("res://addons/bbext_godot/dock/dock.tscn").instantiate()
	dock_ui = dock_scene

	dock = EditorDock.new()
	dock.add_child(dock_scene)

	dock.title = "BBExt"
	dock.default_slot = EditorDock.DOCK_SLOT_BOTTOM

	dock.available_layouts = EditorDock.DOCK_LAYOUT_VERTICAL | EditorDock.DOCK_LAYOUT_FLOATING

	add_dock(dock)
	add_tool_menu_item(TOOL_MENU_GENERATE_MANIFEST, _on_generate_manifest_spec_menu_pressed)


func _exit_tree() -> void:
	remove_tool_menu_item(TOOL_MENU_GENERATE_MANIFEST)
	remove_dock(dock)
	dock.queue_free()
	dock_ui = null


func _on_generate_manifest_spec_menu_pressed() -> void:
	if dock_ui != null and dock_ui.has_method("open_manifest_spec_modal"):
		dock_ui.open_manifest_spec_modal()
