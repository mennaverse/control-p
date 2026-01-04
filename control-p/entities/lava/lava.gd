@tool
extends Area3D


const LAVA_MATERIAL = preload("uid://by61w8718upc0")


func _ready() -> void:
	for child in get_children():
		if child is MeshInstance3D:
			child.material_overlay = LAVA_MATERIAL
			child.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
