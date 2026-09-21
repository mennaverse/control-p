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
	LevelManager.level_changed.connect(_on_level_changed)
	bullets_node = Node.new()
	add_child(bullets_node)
	
	pool = BulletPool.new(DEFAULT_BULLET_POOL_INSTANCES, bullets_node, bullet_scene)


func has_bullet_type(bullet_type: BulletType) -> bool:
	var idx: int = types.find(bullet_type)
	
	if idx < 0:
		return false
	
	return types[idx].available


func get_bullet_count(bullet_type: BulletType) -> int:
	var idx: int = types.find(bullet_type)
	
	if idx < 0:
		return 0
	
	return types[idx].remaining_ammo


func can_pickup_ammo(bullet_type: BulletType) -> bool:
	var idx: int = types.find(bullet_type)
	
	if idx < 0:
		return false
	
	return types[idx].remaining_ammo != types[idx].max_ammo_amount


func get_bullet() -> Node3D:
	return pool.get_bullet()


func get_bullet_types_ammo() -> Dictionary:
	var ammo_dict: Dictionary = {}
	for bullet_type in types:
		if not bullet_type.available:
			continue
		ammo_dict[bullet_type.type] = bullet_type.remaining_ammo
	return ammo_dict


func _on_level_changed() -> void:
	pool.reset()
