@tool
extends Node


@export_tool_button("build, set", "Callable")
var build_and_set_configs_button: Callable = build_and_set_configs
@export_tool_button("set mesh configs", "Callable")
var set_mesh_config_button: Callable = set_configs


@export_category("References")
@export var map: FuncGodotMap


func _ready() -> void:
	if Engine.is_editor_hint():
		return

	var activators: Array[Node] = get_tree().get_nodes_in_group(&"activators")

	for activator in activators:
		if activator is Activator:
			activator.restore_state()


func build_and_set_configs() -> void:
	map.build()
	set_configs()


func set_configs() -> void:
	_link_activators_to_activatables()


func _link_activators_to_activatables() -> void:
	var activators: Array[Node] = get_tree().get_nodes_in_group(&"activators")
	var activatables: Array[Node] = get_tree().get_nodes_in_group(&"activatables")
	
	for activator in activators:
		if activator is Activator:
			var targets: PackedStringArray = activator.target_names.split(" ")
			var filtered_activatables: Array[Node] = activatables.filter(
				func(a: Node) -> bool:
					if not "target_names" in a:
						push_error("Activatable node %s does not have a target_names property." % a.name)
						return false

					var a_target_names: Array[String] = a.target_names

					var filtered: Array = a_target_names.filter(func(tn: String) -> bool:
						return targets.find(tn))

					return not filtered.is_empty()
			)

			activator.targets.append_array(filtered_activatables)

			if activator.targets.is_empty():
				push_warning("Unused activator: %s" % activator.get_parent().name)
		else:
			push_error("Non-activator node in activators group: %s" % activator.name)
