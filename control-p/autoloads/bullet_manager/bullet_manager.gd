extends Node


const DEFAULT_BULLET_POOL_INSTANCES: int = 50

@export_category("References")
@export var bullet_scene: PackedScene
@export var types: Array[BulletType] = []

@export_category("Ammo")
@export var infinite_ammo_general: bool = false

@export_category("Settings")
@export var speed: float = 60.0
@export var life_time: float = 3.0

var bullets_node: Node
var pool: BulletPool


func _ready() -> void:
	bullets_node = Node.new()
	add_child(bullets_node)
	
	pool = BulletPool.new(DEFAULT_BULLET_POOL_INSTANCES, bullets_node, bullet_scene)


func has_bullet_type(bullet_type: BulletType) -> bool:
	var idx: int = types.find_custom(func(bt: BulletType) -> bool:
		return bt == bullet_type)
	
	if idx < 0:
		return false
	
	return types[idx].available


func get_bullet_count(bullet_type: BulletType) -> int:
	var idx: int = types.find_custom(func(bt: BulletType) -> bool:
		return bt == bullet_type)
	
	if idx < 0:
		return 0
	
	return types[idx].remaining_ammo


func can_pickup_ammo(bullet_type: BulletType) -> bool:
	var idx: int = types.find_custom(func(bt: BulletType) -> bool:
		return bt == bullet_type)
	
	if idx < 0:
		return false
	
	return types[idx].remaining_ammo != types[idx].max_ammo_amount


func get_bullet() -> Bullet:
	return pool.get_bullet()


class BulletPool extends RefCounted:
	var parent: Node
	var bullet_scene: PackedScene
	var bullets: Array[Bullet] = []
	
	func _init(_default_bullet_instances: int, _parent: Node, _bullet_scene: PackedScene) -> void:
		parent = _parent
		bullet_scene = _bullet_scene
		for _i in _default_bullet_instances:
			_instantiate_bullet()
	
	func get_bullet() -> Bullet:
		var remaining_bullets: Array[Bullet] = bullets.filter(
			func(b: Bullet) -> bool: return not b.visible
		)
		
		var bullet: Bullet
		if remaining_bullets.is_empty():
			bullet = _instantiate_bullet()
		else:
			bullet = remaining_bullets[0]
		
		return bullet
	
	func _instantiate_bullet() -> Bullet:
		var bullet: Bullet = bullet_scene.instantiate()
		parent.add_child.call_deferred(bullet)
		bullets.append(bullet)
		return bullet
