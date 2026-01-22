@tool
extends Node


@export_tool_button("build, set", "Callable")
var build_and_set_configs_button: Callable = build_and_set_configs
@export_tool_button("set mesh configs", "Callable")
var set_mesh_config_button: Callable = set_configs


@export_category("References")
@export var map: FuncGodotMap



func build_and_set_configs() -> void:
	map.build()
	set_configs()


func set_configs() -> void:
	for mesh in find_children("*", "MeshInstance3D"):
		if mesh is MeshInstance3D:
			#mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mesh.gi_mode = GeometryInstance3D.GI_MODE_STATIC
	
	for child in find_children("*boat_controller*", "StaticBody3D"):
		for mesh in child.find_children("*", "MeshInstance3D"):
			if mesh is MeshInstance3D:
				mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mesh.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
