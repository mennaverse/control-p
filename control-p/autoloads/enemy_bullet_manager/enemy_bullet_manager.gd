extends Node


const DEFAULT_BULLET_POOL_INSTANCES: int = 50

@export_category("References")
@export var bullet_scene: PackedScene
@export var types: Array[EnemyBulletType] = []

var bullets_node: Node
var pool: BulletPool


func _ready() -> void:
	LevelManager.level_changed.connect(_on_level_changed)
	bullets_node = Node.new()
	add_child(bullets_node)
	
	pool = BulletPool.new(DEFAULT_BULLET_POOL_INSTANCES, bullets_node, bullet_scene)


func get_bullet() -> Node3D:
	return pool.get_bullet()


func _on_level_changed(_from_restart: bool) -> void:
	pool.reset()

