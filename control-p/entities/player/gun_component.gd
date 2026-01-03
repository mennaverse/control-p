class_name GunComponent
extends Node


@export_category("References")
@export var bullet_scene: PackedScene
@export var camera: Camera3D
@export var muzzle: Marker3D
@export var player: PlayerComponent
@export var bullets_node: Node3D

@export_category("Settings")
@export var shoot_frequency: float = 0.1

var current_side: GameEnums.BulletSides = GameEnums.BulletSides.HORIZONTAL
var is_shooting: bool = false
var shoot_timer: float = 0.0

@onready var bullet_pool: BulletPool = BulletPool.new(50, bullets_node, bullet_scene)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("shoot_horizontal"):
		current_side = GameEnums.BulletSides.HORIZONTAL
		_start_shooting()
	elif event.is_action_pressed("shoot_vertical"):
		current_side = GameEnums.BulletSides.VERTICAL
		_start_shooting()
	
	if (
			event.is_action_released("shoot_horizontal")
			or event.is_action_released("shoot_vertical")
	):
		if not (
				Input.is_action_pressed("shoot_horizontal")
				or Input.is_action_pressed("shoot_vertical")
		):
			is_shooting = false


func _process(delta: float) -> void:
	if not is_shooting:
		return
	
	shoot_timer += delta
	if shoot_timer > shoot_frequency:
		shoot()
		shoot_timer = 0.0


func _start_shooting() -> void:
	is_shooting = true
	await get_tree().process_frame
	
	shoot()
	
	shoot_timer = 0.0


func shoot() -> void:
	var muzzle_pos: Vector3 = muzzle.global_position
	var target: Vector3 = get_aim_direction()
	
	var bullet: Bullet = bullet_pool.get_bullet()
	
	bullet.global_position = muzzle_pos
	bullet.global_transform.basis = Basis.looking_at(target)
	
	bullet.fire(target, current_side)


func get_aim_direction() -> Vector3:
	var viewport: Viewport = get_viewport()
	var center: Vector2 = viewport.get_visible_rect().size * 0.5
	
	var dir: Vector3 = camera.project_ray_normal(center)
	
	return dir.normalized()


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
		var remaining_bullets: Array[Bullet] = bullets.filter(func(b): return not b.visible)
		
		var bullet: Bullet
		if remaining_bullets.is_empty():
			bullet = _instantiate_bullet()
		else:
			bullet = remaining_bullets[0]
		
		return bullet
	
	func _instantiate_bullet() -> Bullet:
		var bullet = bullet_scene.instantiate()
		parent.add_child.call_deferred(bullet)
		bullets.append(bullet)
		return bullet
