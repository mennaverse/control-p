class_name Bullet
extends Node3D


@export_category("References")
@export var area: Area3D
@export var collision: CollisionShape3D
@export var life_time_timer: Timer
@export var models_node: Node3D

@export_category("Settings")
@export var speed: float = 60.0
@export var life_time: float = 3.0

var model_nodes: Dictionary[BulletType, Node3D] = {}
var current_type: BulletType
var velocity: Vector3


func _ready() -> void:
	for bt: BulletType in BulletManager.types:
		var instance: Node3D = bt.bullet_model.instantiate()
		add_child(instance)
		model_nodes.set(bt, instance)
	
	area.area_entered.connect(_on_area_entered)
	area.body_entered.connect(_on_body_entered)
	life_time_timer.timeout.connect(_on_timeout)
	collision.disabled = true
	hide()


func fire(direction: Vector3, type: BulletType) -> void:
	area.set_deferred("monitoring", true)
	collision.disabled = false
	current_type = type
	
	for t: BulletType in BulletManager.types:
		model_nodes[t].hide()
	
	model_nodes[type].show()
	
	velocity = direction * speed
	life_time_timer.start(life_time)
	show()


func _physics_process(delta: float) -> void:
	if visible:
		global_position += velocity * delta


func _disappear() -> void:
	area.set_deferred("monitoring", false)
	hide()


func _find_child_and_get_shot(node: Node3D) -> void:
	for child in node.get_children():
		if child is Node:
			if child.has_method("shot"):
				child.shot(self)
				_disappear()


func _on_area_entered(_area: Area3D) -> void:
	if _area.has_method("shot"):
		_area.shot(self)
		_disappear()
	else:
		_find_child_and_get_shot(_area)


func _on_body_entered(body: Node3D) -> void:
	_disappear()
	
	if body.has_method("shot"):
		body.shot(self)
	else:
		_find_child_and_get_shot(body)


func _on_timeout() -> void:
	_disappear()
