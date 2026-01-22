class_name MaterialDuplicationComponent
extends Node


@export var target_model: TargetModelComponent


func _ready() -> void:
	for t in target_model.targets:
		if t is MeshInstance3D:
			var mat: Material = t.get_active_material(0)
			if mat:
				t.set_surface_override_material(0, mat.duplicate())
