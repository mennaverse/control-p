class_name Bullet
extends Node3D


@export_category("References")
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


var player: Player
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


func _process(delta: float) -> void:
	global_position += velocity * delta


func fire(direction: Vector3, type: BulletType, _player: Player) -> void:
	player = _player

	area.collision_mask = Consts.ENEMY_LAYER | Consts.NAVIGATION_IGNORE_LAYER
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


func bounce(target: Node3D) -> void:
	var space_state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var ray_origin: Vector3 = global_position + global_transform.basis.z * 1.0
	var ray_end: Vector3 = global_position - global_transform.basis.z * 1.0

	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	query.collision_mask = Consts.GENERAL_LAYER | Consts.ENEMY_LAYER | Consts.NAVIGATION_IGNORE_LAYER
	query.collide_with_areas = true
	query.exclude = [area.get_rid(), player.get_rid()]

	var hit_position: Vector3 = global_position
	var hit_normal: Vector3
	var result: Dictionary = space_state.intersect_ray(query)

	if result:
		hit_position = result.position
		hit_normal = result.normal
	else:
		var target_normal: Vector3 = global_position - target.global_position
		hit_normal = (
				-velocity.normalized()
				if target_normal.is_zero_approx()
				else target_normal.normalized()
		)

	var particles: GPUParticles3D = particles_scene.instantiate()
	add_sibling(particles)
	particles.global_position = hit_position
	_align_impact_to_normal(particles, hit_normal)

	velocity = velocity.bounce(hit_normal)
	velocity *= 0.8
	look_at(global_position + velocity, Vector3.UP)


func _disappear() -> void:
	consumed = true

	area.collision_mask = Consts.ENEMY_LAYER | Consts.NAVIGATION_IGNORE_LAYER
	area.set_deferred("monitoring", false)

	if player:
		var space_state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
		var ray_origin: Vector3 = global_position + global_transform.basis.z * 1.0
		var ray_end: Vector3 = global_position - global_transform.basis.z * 1.0

		var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
		query.collision_mask = Consts.GENERAL_LAYER | Consts.ENEMY_LAYER | Consts.NAVIGATION_IGNORE_LAYER
		query.exclude = [area.get_rid(), player.get_rid()]

		var result: Dictionary = space_state.intersect_ray(query)

		var hit_position: Vector3 = global_position
		var hit_normal: Vector3 = -velocity.normalized()

		if result:
			hit_position = result.position
			hit_normal = result.normal

		var particles: GPUParticles3D = particles_scene.instantiate()
		add_sibling(particles)
		particles.global_position = hit_position

		particles.restart()

		var tween: Tween = create_tween()
		tween.tween_callback(particles.queue_free).set_delay(particles.lifetime)

		if result:
			_align_impact_to_normal(particles, hit_normal)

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
			PlayerManager.enemy_hit.emit()
			_disappear()
		return true
	return false


func _is_player_or_child(node: Node) -> bool:
	return is_instance_valid(player) and (
		node == player or player.is_ancestor_of(node)
	)


func _on_area_entered(_area: Area3D) -> void:
	if consumed or _is_player_or_child(_area):
		return
	
	if _area.has_method("shot"):
		var received: bool = _area.shot(self)
		if received:
			PlayerManager.enemy_hit.emit()
			_disappear()
	else:
		if _find_parent_and_get_shot(_area):
			return
		_disappear()


func _on_body_entered(body: Node3D) -> void:
	if consumed or _is_player_or_child(body):
		return

	_handle_body_collision.call_deferred(body)


func _handle_body_collision(body: Node3D) -> void:
	if consumed or _is_player_or_child(body) or not is_instance_valid(body):
		return
	
	if body.has_method("shot"):
		var received: bool = body.shot(self)
		if received:
			PlayerManager.enemy_hit.emit()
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


func _align_impact_to_normal(particles: GPUParticles3D, normal: Vector3) -> void:
	var up_vector: Vector3 = Vector3.UP
	if abs(normal.dot(up_vector)) > 0.99:
		up_vector = Vector3.FORWARD

	particles.look_at(particles.global_position + normal, up_vector)
