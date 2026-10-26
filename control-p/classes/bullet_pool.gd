class_name BulletPool
extends RefCounted


var parent: Node
var bullet_scene: PackedScene
var bullets: Array[Node3D] = []
var _busy_bullets: Dictionary[Node3D, bool] = {}


func _init(_default_bullet_instances: int, _parent: Node, _bullet_scene: PackedScene) -> void:
	parent = _parent
	bullet_scene = _bullet_scene
	for _i in _default_bullet_instances:
		_instantiate_bullet()


func get_bullet() -> Node3D:
	var bullet: Node3D = _find_idle_bullet()
	if bullet == null:
		bullet = _instantiate_bullet()
	
	bullet.set_meta(&"bullet_pool", self)
	_busy_bullets[bullet] = true
	
	return bullet


func release_bullet(bullet: Node3D) -> void:
	_busy_bullets.erase(bullet)


func reset() -> void:
	_busy_bullets.clear()
	for bullet: Node3D in bullets:
		if bullet.has_method("collide"):
			bullet.collide()


func _find_idle_bullet() -> Node3D:
	for bullet: Node3D in bullets:
		if not bullet.visible and not _busy_bullets.has(bullet):
			return bullet
	return null


func _instantiate_bullet() -> Node3D:
	var bullet: Node3D = bullet_scene.instantiate()
	parent.add_child.call_deferred(bullet)
	bullets.append(bullet)
	return bullet
