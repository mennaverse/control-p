class_name Bullet
extends Node3D


@export_category("References")
@export var area: Area3D
@export var collision: CollisionShape3D
@export var lifetime_timer: Timer
@export var collision_timer: Timer
@export var models_node: Node3D

@export_category("Settings")
@export var speed: float = 60.0
@export var lifetime: float = 3.0
@export var collision_time: float = 0.2


var model_nodes: Dictionary[BulletType, Node3D] = {}
var current_type: BulletType
var velocity: Vector3
var consumed: bool = false


func _ready() -> void:
	visibility_changed.connect(_on_visibility_changed)

	for bt: BulletType in BulletManager.types:
		var instance: Node3D = bt.bullet_model.instantiate()
		add_child(instance)
		model_nodes.set(bt, instance)
	
	area.area_entered.connect(_on_area_entered)
	area.body_entered.connect(_on_body_entered)
	lifetime_timer.timeout.connect(_on_timeout)
	collision_timer.timeout.connect(_on_collision_timeout)
	collision.disabled = true
	hide()


func fire(direction: Vector3, type: BulletType) -> void:
	area.set_deferred("monitoring", true)
	collision.disabled = false
	consumed = false
	current_type = type
	
	for t: BulletType in BulletManager.types:
		model_nodes[t].hide()
	
	model_nodes[type].show()
	
	velocity = direction * speed
	lifetime_timer.start(lifetime)
	collision_timer.start(collision_time)
	
	show()


func collide() -> void:
	_disappear()


func bounce() -> void:
	velocity = -velocity


func _physics_process(delta: float) -> void:
	global_position += velocity * delta


func _disappear() -> void:
	consumed = true
	area.collision_mask = Consts.ENEMY_LAYER | Consts.NAVIGATION_IGNORE_LAYER
	area.set_deferred("monitoring", false)
	hide()
	_release_from_pool()


func _release_from_pool() -> void:
	if not has_meta(&"bullet_pool"):
		return
	var bullet_pool: BulletPool = get_meta(&"bullet_pool")
	bullet_pool.release_bullet(self)


func _find_parent_and_get_shot(node: Node3D) -> void:
	var parent: Node = node.get_parent()
	if not parent:
		return
	if parent.has_method(&"shot"):
		parent.shot(self)
		_disappear()


func _on_area_entered(_area: Area3D) -> void:
	if consumed:
		return
	
	if _area.has_method("shot"):
		_area.shot(self)
		_disappear()
	else:
		_find_parent_and_get_shot(_area)


func _on_body_entered(body: Node3D) -> void:
	if consumed:
		return
	
	_disappear()
	
	if body.has_method("shot"):
		body.shot(self)
	else:
		_find_parent_and_get_shot(body)


func _on_visibility_changed() -> void:
	set_physics_process(is_visible())


func _on_timeout() -> void:
	_disappear()


func _on_collision_timeout() -> void:
	area.collision_mask = Consts.GENERAL_LAYER | Consts.PLAYER_LAYER | Consts.ENEMY_LAYER | Consts.NAVIGATION_IGNORE_LAYER
