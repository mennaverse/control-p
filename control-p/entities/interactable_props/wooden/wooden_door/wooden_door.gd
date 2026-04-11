extends StaticBody3D


signal broken


const TransparencyShader = preload("res://shaders/transparency.tres")

@export var destroyer_bullet_types: Array[BulletType]
@export var collision: CollisionShape3D
@export var can_break: bool = true
@export var hits_to_break: int = 2
@export var transparency_seconds: float = 1.0
@export var shake: ShakeComponent


func _ready() -> void:
	for mesh in find_children("*", "MeshInstance3D"):
		if mesh is MeshInstance3D:
			var source_mat: Material = mesh.get_active_material(0)
			var transparency_mat := TransparencyShader.duplicate() as ShaderMaterial
			
			if source_mat is StandardMaterial3D:
				# Transfer texture and color from source material
				if source_mat.albedo_texture:
					transparency_mat.set_shader_parameter("albedo_texture", source_mat.albedo_texture)
				transparency_mat.set_shader_parameter("albedo_color", source_mat.albedo_color)
				transparency_mat.set_shader_parameter("roughness", source_mat.roughness)
				transparency_mat.set_shader_parameter("metallic", source_mat.metallic)
			
			transparency_mat.set_shader_parameter("transparency", 0.0)
			mesh.set_surface_override_material(0, transparency_mat)


func shot(bullet: Node3D) -> void:
	if bullet.current_type not in destroyer_bullet_types:
		return
	
	for child in get_children():
		if child is GPUParticles3D:
			if hits_to_break > 0:
				child.amount_ratio = 1.0 - (1.0 / hits_to_break)
			else:
				child.amount_ratio = 1.0
			child.emitting = true
	
	shake.shake()
	
	hits_to_break -= 1
	if hits_to_break > 0:
		return
	
	collision.disabled = true
	
	broken.emit()
	
	var tween: Tween = get_tree() \
		.create_tween() \
		.set_parallel()
	
	for mesh in find_children("*", "MeshInstance3D"):
		if mesh is MeshInstance3D:
			var mat: Material = mesh.get_active_material(0)
			if mat is ShaderMaterial:
				tween.tween_property(
					mat, "shader_parameter/transparency", 1.0, transparency_seconds
				)
	
	await tween.finished
	
	queue_free()
