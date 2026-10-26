@tool
class_name WoodenDoor
extends StaticBody3D


signal broken


@export var destroyer_bullet_types: Array[BulletType]
@export var collision: CollisionShape3D
@export var can_break: bool = true
@export var hits_to_break: int = 2
@export var transparency_seconds: float = 0.5
@export var shake: ShakeComponent
@export var breakable_activator: BreakableActivator

var meshes: Array[MeshInstance3D] = []
var materials: Array[StandardMaterial3D] = []


func _func_godot_apply_properties(properties: Dictionary) -> void:
	var enabled: bool = properties.get("activator_enabled", false)
	if enabled:
		get_parent().set_editable_instance(self, true)
		breakable_activator.enabled = enabled
		breakable_activator.emitters = properties.get("emitters", "")
		breakable_activator._func_godot_apply_properties(properties) 


func _ready() -> void:
	if Engine.is_editor_hint():
		return

	for mesh in find_children("*", "MeshInstance3D"):
		if mesh is MeshInstance3D:
			var source_mat: Material = mesh.get_active_material(0)
			if source_mat is StandardMaterial3D:
				var duplicated_mat: StandardMaterial3D = source_mat.duplicate()
				mesh.set_surface_override_material(0, duplicated_mat)
				meshes.append(mesh)
				materials.append(duplicated_mat)


func shot(bullet: Node3D) -> bool:
	if bullet.current_type not in destroyer_bullet_types:
		return false
	
	for child in get_children():
		if child is GPUParticles3D:
			child.emitting = true
	
	shake.shake()
	
	hits_to_break -= 1
	if hits_to_break > 0:
		return true
	
	collision.disabled = true
	
	broken.emit()
	
	var tween: Tween = get_tree() \
		.create_tween() \
		.set_parallel()
	
	for mesh in meshes:
		tween.tween_property(
			mesh, "transparency", 1.0, transparency_seconds
		)
	
	await tween.finished
	
	queue_free()
	return true


func _on_activator_restored(activator: Activator) -> void:
	if activator.already_activated:
		queue_free()
