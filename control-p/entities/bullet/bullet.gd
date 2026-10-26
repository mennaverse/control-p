class_name Bullet
extends Node3D


@export_category("References")
@export var front_raycasts: Array[RayCast3D]
@export var area: Area3D
@export var collision: CollisionShape3D
@export var lifetime_timer: Timer
@export var collision_timer: Timer
@export var models_node: Node3D
@export var particles_scene: PackedScene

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

	for front_raycast in front_raycasts:
		front_raycast.enabled = false
	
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
	
	for front_raycast in front_raycasts:
		front_raycast.enabled = true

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
	for front_raycast in front_raycasts:
		if front_raycast.is_colliding():
			var collision_normal: Vector3 = front_raycast.get_collision_normal()
			velocity = velocity.bounce(collision_normal)
			velocity *= 0.8
			look_at(global_position + velocity, Vector3.UP)
			break


func _physics_process(delta: float) -> void:
	global_position += velocity * delta


func _disappear() -> void:
	consumed = true

	area.collision_mask = Consts.ENEMY_LAYER | Consts.NAVIGATION_IGNORE_LAYER
	area.set_deferred("monitoring", false)

	for front_raycast in front_raycasts:
		if front_raycast.is_colliding():
			var collision_point: Vector3 = front_raycast.get_collision_point()
			var collision_normal: Vector3 = front_raycast.get_collision_normal()
			var particles: GPUParticles3D = particles_scene.instantiate()

			add_sibling(particles)
			particles.global_position = collision_point
			if collision_normal != Vector3.ZERO:
				particles.rotation = Quaternion(
						Vector3.FORWARD,
						collision_normal.normalized()
				).get_euler()

			particles.restart()

			var tween: Tween = create_tween()
			tween.tween_callback(particles.queue_free).set_delay(particles.lifetime)
			break

	for front_raycast in front_raycasts:
		front_raycast.enabled = false

	hide()
	_release_from_pool()


func _release_from_pool() -> void:
	if not has_meta(&"bullet_pool"):
		return
	var bullet_pool: BulletPool = get_meta(&"bullet_pool")
	bullet_pool.release_bullet(self)


func _find_parent_and_get_shot(node: Node3D) -> bool:
	var parent: Node = node.get_parent()
	if not parent:
		return false
	if parent.has_method(&"shot"):
		var received: bool = parent.shot(self)
		if received:
			_disappear()
		return true
	return false


func _on_area_entered(_area: Area3D) -> void:
	if consumed:
		return
	
	if _area.has_method("shot"):
		var received: bool = _area.shot(self)
		if received:
			_disappear()
	else:
		if _find_parent_and_get_shot(_area):
			return
		_disappear()


func _on_body_entered(body: Node3D) -> void:
	if consumed:
		return

	_handle_body_collision.call_deferred(body)


func _handle_body_collision(body: Node3D) -> void:
	if consumed or not is_instance_valid(body):
		return
	
	if body.has_method("shot"):
		var received: bool = body.shot(self)
		if received:
			_disappear()
	else:
		if _find_parent_and_get_shot(body):
			return
		_disappear()


func _on_visibility_changed() -> void:
	set_physics_process(is_visible())


func _on_timeout() -> void:
	_disappear()


func _on_collision_timeout() -> void:
	area.collision_mask = Consts.GENERAL_LAYER | Consts.ENEMY_LAYER | Consts.NAVIGATION_IGNORE_LAYER
