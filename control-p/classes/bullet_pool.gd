class_name BulletPool
extends RefCounted


var parent: Node
var bullet_scene: PackedScene
var bullets: Array[Node3D] = []


func _init(_default_bullet_instances: int, _parent: Node, _bullet_scene: PackedScene) -> void:
	parent = _parent
	bullet_scene = _bullet_scene
	for _i in _default_bullet_instances:
		_instantiate_bullet()


func get_bullet() -> Node3D:
	var remaining_bullets: Array[Node3D] = bullets.filter(
		func(b: Node3D) -> bool: return not b.visible
	)
	
	var bullet: Node3D
	if remaining_bullets.is_empty():
		bullet = _instantiate_bullet()
	else:
		bullet = remaining_bullets[0]
	
	return bullet


func _instantiate_bullet() -> Node3D:
	var bullet: Node3D = bullet_scene.instantiate()
	parent.add_child.call_deferred(bullet)
	bullets.append(bullet)
	return bullet
