class_name DisabledComponent
extends Node


@export var pulse: PulseComponent
@export var object_disabled: bool = false


func disable_object() -> void:
	pulse.set_material_transparent(true)


func enable_object() -> void:
	pulse.set_material_transparent(false)
