@tool
extends Area3D


@export var identifier: String = "gold"
@export var base_material: StandardMaterial3D
@export var emitters: String = ""
@export var params: String
@export var one_shot: bool = true
@export var activator: ActivatorPickup

var door_key: DoorKey


func _func_godot_apply_properties(properties: Dictionary) -> void:
	emitters = properties.get("emitters", "")
	identifier = properties.get("identifier", "gold")


func _func_godot_build_complete() -> void:
	activator._func_godot_build_complete(self)


func _ready() -> void:
	if Engine.is_editor_hint():
		return

	var has_all_triggered: bool = true
	for emitter in emitters.split(" ", false):
		if not PlayerManager.triggered_events.has(emitter):
			has_all_triggered = false
			break

	if has_all_triggered:
		queue_free()
		return

	for key in PlayerManager.possible_keys:
		if key.identifier == identifier:
			door_key = key
			break

	var meshes: Array[Node] = find_children("*mesh*", "MeshInstance3D")
	for mesh in meshes:
		if mesh is MeshInstance3D:
			var mat: StandardMaterial3D = base_material.duplicate()
			mat.albedo_color = door_key.color
			mesh.material_override = mat
