@tool
class_name Level
extends Node


func _ready() -> void:
	for child in find_children("*", "MeshInstance3D"):
		if child is MeshInstance3D:
			child.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
