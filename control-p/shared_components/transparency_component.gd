class_name TransparencyComponent
extends Node


@export var transparent_percentage: float = 0.65
@export var target_model: TargetModelComponent


func disable() -> void:
	for t in target_model.targets:
		var mat: Material = t.get_surface_override_material(0)
		if mat is StandardMaterial3D:
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			t.transparency = transparent_percentage


func enable() -> void:
	for t in target_model.targets:
		var mat: Material = t.get_surface_override_material(0)
		if mat is StandardMaterial3D:
			mat.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
			t.transparency = 0.0
