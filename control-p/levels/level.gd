@tool
extends Node


@export_tool_button("build, set", "Callable")
var build_and_set_configs_button: Callable = build_and_set_configs
@export_tool_button("set mesh configs", "Callable")
var set_mesh_config_button: Callable = set_configs


@export_category("References")
@export var map: FuncGodotMap
@export var build_refs: Dictionary[String, Variant] = {}


func build_and_set_configs() -> void:
	map.build()

	var undo: EditorUndoRedoManager = EditorInterface.get_editor_undo_redo()
	if undo:
		var edited_scene: Node = get_tree().edited_scene_root
		undo.create_action("Build Map", UndoRedo.MERGE_DISABLE, edited_scene)
		undo.add_do_property(edited_scene, "editor_description", edited_scene.editor_description)
		undo.commit_action()



func set_configs() -> void:
	_link_activators_to_activatables()
	print("Linking activators to activatables complete.")

	var undo: EditorUndoRedoManager = EditorInterface.get_editor_undo_redo()
	if undo:
		var edited_scene: Node = get_tree().edited_scene_root
		undo.create_action("Link Activators to Activatables", UndoRedo.MERGE_DISABLE, edited_scene)
		undo.add_do_property(edited_scene, "editor_description", edited_scene.editor_description)
		undo.commit_action()


func _link_activators_to_activatables() -> void:
	var activators: Array[Node] = get_tree().get_nodes_in_group(&"activators")
	var activatables: Array[Node] = get_tree().get_nodes_in_group(&"activatables")
	
	for activator in activators:
		if activator is Activator:
			var targets: PackedStringArray = activator.emitters.split(" ")
			var filtered_activatables: Array[Node] = activatables.filter(
				func(a: Node) -> bool:
					if not "receivers_array" in a:
						push_error("Activatable node %s does not have a receivers_array property." % a.name)
						return false

					var receivers: Array[String] = a.receivers_array

					var filtered: Array = receivers.filter(func(tn: String) -> bool:
						return targets.find(tn) > -1)

					return not filtered.is_empty()
			)

			activator.targets.clear()
			activator.targets.append_array(filtered_activatables)

			if activator.targets.is_empty():
				push_warning("Unused activator: %s" % activator.get_path())
		else:
			push_error("Non-activator node in activators group: %s" % activator.name)
