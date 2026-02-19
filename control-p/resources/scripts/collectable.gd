class_name Collectable
extends Resource


@export var name: String
@export var model_scene: PackedScene

@export_category("Model Transform")
@export var model_position: Vector3 = Vector3.ZERO
@export var model_scale: Vector3 = Vector3.ONE
@export var model_rotation_degrees: Vector3 = Vector3.ZERO

@export_category("Light")
@export var has_light: bool = false
@export var light_position: Vector3 = Vector3.ZERO
@export var light_color: Color = Color(1, 1, 1)
