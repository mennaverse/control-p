class_name Bullet
extends Node3D


@export_category("References")
@export var area: Area3D
@export var life_time_timer: Timer
@export var models: Dictionary[GameEnums.BulletTypes, Node3D]

@export_category("Settings")
@export var damage: int = 7
@export var speed: float = 60.0
@export var life_time: float = 3.0
@export var vertical_angle: float = 90.0
@export var horizontal_angle: float = 0.0

var current_type: GameEnums.BulletTypes = GameEnums.BulletTypes.NORMAL
var velocity: Vector3


func _ready() -> void:
	area.area_entered.connect(_on_area_entered)
	area.body_entered.connect(_on_body_entered)
	life_time_timer.timeout.connect(_on_timeout)
	hide()


func fire(direction: Vector3, type: GameEnums.BulletTypes) -> void:
	area.set_deferred("monitoring", true)
	current_type = type
	
	for t: int in GameEnums.BulletTypes.values():
		if t == type:
			models[t].show()
		else:
			models[t].hide()
	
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
