extends StaticBody3D


signal broken


const DESTROYER_BULLET_TYPE: Bullet.Types = Bullet.Types.FLAME

@export var collision: CollisionShape3D
@export var can_break: bool = true
@export var hits_to_break: int = 2
@export var transparency_seconds: float = 1.0
@export var shake: ShakeComponent


func _ready() -> void:
	for mesh in find_children("*", "MeshInstance3D"):
		if mesh is MeshInstance3D:
			var mat: Material = mesh.get_active_material(0)
			mesh.transparency = 0.0
			mesh.set_surface_override_material(0, mat.duplicate())
			if mat is StandardMaterial3D:
				mat.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED


func shot(bullet: Bullet) -> void:
	if bullet.current_type != DESTROYER_BULLET_TYPE:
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
			tween.tween_property(
				mesh, "transparency", 1.0, transparency_seconds
			)
			var mat: Material = mesh.get_active_material(0)
			mesh.transparency = 0.0
			if mat is StandardMaterial3D:
				mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	
	await tween.finished
	
	queue_free()
