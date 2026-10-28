class_name EnemyBullet
extends Node3D


@export_category("References")
@export var area: Area3D
@export var collision: CollisionShape3D
@export var lifetime_timer: Timer
@export var models_node: Node3D
@export var bullet_spawn_position: Marker3D
@export var reflected_damage_multiplier: float = 1.5

var model_nodes: Dictionary[EnemyBulletType, Node3D] = {}
var current_type: EnemyBulletType
var velocity: Vector3
var is_reflected: bool = false


func _ready() -> void:
	visibility_changed.connect(_on_visibility_changed)

	for bt: EnemyBulletType in EnemyBulletManager.types:
		var model_instance: Node3D = bt.model_scene.instantiate()
		model_instance.position = bullet_spawn_position.position
		models_node.add_child(model_instance)
		model_instance.scale = bt.model_scale

		for child in model_instance.find_children("*", "MeshInstance3D"):
			if child is MeshInstance3D:
				var material: StandardMaterial3D = child.get_active_material(0)
				child.set_surface_override_material(0, material.duplicate())
	
		model_nodes.set(bt, model_instance)

	area.area_entered.connect(_on_area_entered)
	area.body_entered.connect(_on_body_entered)
	lifetime_timer.timeout.connect(_on_timeout)
	collision.disabled = true
	hide()


func _physics_process(delta: float) -> void:
	global_position += velocity * delta


func fire(direction: Vector3, type: EnemyBulletType) -> void:
	if not type:
		push_warning("Cannot fire EnemyBullet without a valid EnemyBulletType.")
		return

	area.set_deferred("monitoring", true)
	collision.disabled = false
	is_reflected = false

	area.collision_mask = (
			Consts.GENERAL_LAYER
			| Consts.PLAYER_LAYER
			| Consts.NAVIGATION_IGNORE_LAYER
	)

	for model: Node3D in model_nodes.values():
		for child in model.find_children("*", "MeshInstance3D"):
			if child is MeshInstance3D:
				var material: StandardMaterial3D = child.get_active_material(0)
				material.albedo_color = Color.WHITE

	for model: Node3D in model_nodes.values():
		model.hide()

	model_nodes[type].show()
	current_type = type

	var diff_multiplier: float = DifficultyManager.difficulty_info.get(DifficultyManager.ENEMY_BULLET_SPEED)
	velocity = direction * type.speed * diff_multiplier
	lifetime_timer.start(type.lifetime)
	show()


func collide() -> void:
	area.set_deferred("monitoring", false)
	collision.disabled = true
	velocity = Vector3.ZERO
	hide()
	_release_from_pool()


func reflect(direction: Vector3, _shooter: Node3D) -> void:
	area.set_deferred("monitoring", true)
	collision.disabled = false
	show()

	is_reflected = true

	var speed_multiplier: float = 1.5
	velocity = direction * current_type.speed * speed_multiplier

	look_at(global_position + velocity)

	area.collision_mask = (
			Consts.GENERAL_LAYER
			| Consts.ENEMY_LAYER
			| Consts.NAVIGATION_IGNORE_LAYER
	)

	for model: Node3D in model_nodes.values():
		for child in model.find_children("*", "MeshInstance3D"):
			if child is MeshInstance3D:
				var material: StandardMaterial3D = child.get_active_material(0)
				material.albedo_color = Color(0.5, 1, 0.5)


func _disappear() -> void:
	area.set_deferred("monitoring", false)
	hide()
	_release_from_pool()


func _release_from_pool() -> void:
	if not has_meta(&"bullet_pool"):
		return
	var bullet_pool: BulletPool = get_meta(&"bullet_pool")
	bullet_pool.release_bullet(self)


func _find_child_and_get_shot(node: Node3D) -> void:
	for child in node.get_children():
		if child is Node:
			if child.has_method("enemy_shot"):
				child.enemy_shot(self)
				return

	var parent: Node = node.get_parent()
	if parent and parent.has_method("enemy_shot"):
		parent.enemy_shot(self)


func _on_area_entered(_area: Area3D) -> void:
	if _area.has_method("enemy_shot"):
		_area.enemy_shot(self)
	else:
		_find_child_and_get_shot(_area)


func _on_body_entered(body: Node3D) -> void:
	if body.has_method("enemy_shot"):
		body.enemy_shot(self)
	else:
		_find_child_and_get_shot(body)

	if body is StaticBody3D:
		_disappear()


func _on_timeout() -> void:
	_disappear()


func _on_visibility_changed() -> void:
	set_physics_process(is_visible())


func confirm_hit() -> void:
	_disappear()
