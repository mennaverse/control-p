class_name FlashComponent
extends Node


@export var flash_duration: float = 0.05
@export var flash_material: StandardMaterial3D
## List of MeshInstance3D nodes to apply the flash effect to
@export var models: Array[Node3D] = []

var _original_materials: Array[StandardMaterial3D] = []
var _time_elapsed: float = 0.0


func _process(delta: float) -> void:
	if _time_elapsed < flash_duration:
		_time_elapsed += delta
		if _time_elapsed >= flash_duration:
			_time_elapsed = flash_duration
			set_process(false)
			_restore_original_materials()


func flash() -> void:
	if models.is_empty():
		return

	for model in models:
		if model is MeshInstance3D:
			for material_index: int in model.get_surface_override_material_count():
				var override_material: Material = model.get_active_material(material_index)
				if override_material is StandardMaterial3D:
					model.set_surface_override_material(material_index, flash_material)

	_time_elapsed = 0.0
	set_process(true)


func _restore_original_materials() -> void:
	for model in models:
		if model is MeshInstance3D:
			for material_index: int in model.get_surface_override_material_count():
				var override_material: Material = model.get_active_material(material_index)
				if override_material is StandardMaterial3D:
					var original_material: StandardMaterial3D = _original_materials.pop_front()
					model.set_surface_override_material(material_index, original_material)
