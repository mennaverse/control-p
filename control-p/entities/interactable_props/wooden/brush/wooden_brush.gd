@tool
class_name WoodenBrush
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


func _func_godot_apply_properties(properties: Dictionary) -> void:
	var build_refs: Dictionary[String, Variant] = get_tree().edited_scene_root.build_refs

	for bullet_type: BulletType in build_refs.get("bullet_types", []):
		if bullet_type.type == &"flame":
			destroyer_bullet_types.append(bullet_type)

	var particle_scene: PackedScene = build_refs.get("wood_fire_particles_scene", null)
	if particle_scene:
		var particle: GPUParticles3D = particle_scene.instantiate()
		add_child(particle)
		particle.owner = owner
		particle.rotation_degrees = properties.get("angles", Vector3.ZERO)

	shake = ShakeComponent.new()
	shake.name = "ShakeComponent"
	add_child(shake)
	shake.owner = owner
	shake.shake_enabled = true
	shake.what_to_shake = self

	for child in get_children():
		if child is MeshInstance3D:
			meshes.append(child)
		if child is CollisionShape3D:
			collision = child

	var is_activator: bool = properties.get("activator_enabled", false)
	if is_activator:
		breakable_activator = BreakableActivator.new()
		add_child(breakable_activator)
		breakable_activator.owner = owner

		breakable_activator.enabled = is_activator
		breakable_activator.emitters = properties.get("emitters", "")
		breakable_activator._func_godot_apply_properties(properties) 


func _ready() -> void:
	for child in get_children():
		if child is MeshInstance3D:
			meshes.append(child)


func shot(bullet: Bullet) -> bool:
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
	
	var tween: Tween = create_tween() \
		.set_parallel()
	
	for mesh in meshes:
		tween.tween_property(
			mesh, "transparency", 1.0, transparency_seconds
		)
	
	tween.tween_callback(queue_free).set_delay(transparency_seconds)

	return true


func _on_activator_restored(activator: Activator) -> void:
	if activator.already_activated:
		queue_free()

