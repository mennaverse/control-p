class_name EnemyBullet
extends Node3D


@export_category("References")
@export var area: Area3D
@export var life_time_timer: Timer

@export_category("Settings")
@export var speed: float = 60.0
@export var life_time: float = 3.0

var model_nodes: Dictionary[EnemyBulletType, Node3D] = {}
var velocity: Vector3


func _ready() -> void:
	for bullet_type: EnemyBulletType in EnemyBulletManager.types:
		var model_instance: Node3D = bullet_type.model_scene.instantiate()
		add_child(model_instance)
		model_instance.scale = bullet_type.model_scale
		model_instance.hide()
		model_nodes.set(bullet_type, model_instance)


func fire(direction: Vector3, bullet_type: EnemyBulletType) -> void:
	for bt: EnemyBulletType in EnemyBulletManager.types:
		model_nodes[bt].hide()

	model_nodes[bullet_type].show()

	speed = bullet_type.speed
	velocity = direction * speed
