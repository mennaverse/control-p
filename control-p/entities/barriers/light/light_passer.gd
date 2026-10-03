class_name LightBarrier
extends Node3D


func _func_godot_apply_properties(_properties: Dictionary) -> void:
	for child in find_children("*", "MeshInstance3D"):
		if child is MeshInstance3D:
			child.layers = Consts.LIGHT_LAYER
