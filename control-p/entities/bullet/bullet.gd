class_name Bullet
extends Node3D


@export_category("References")
@export var area: Area3D
@export var mesh: MeshInstance3D
@export var life_time_timer: Timer
@export var materials: Dictionary[GameEnums.BulletTypes, StandardMaterial3D]

@export_category("Settings")
@export var damage: int = 7
@export var speed: float = 60.0
@export var life_time: float = 3.0
@export var vertical_angle: float = 90.0
@export var horizontal_angle: float = 0.0

var current_type: GameEnums.BulletTypes = GameEnums.BulletTypes.NORMAL
var current_side: GameEnums.BulletSides
var velocity: Vector3


func _ready() -> void:
	area.area_entered.connect(_on_area_entered)
	area.body_entered.connect(_on_body_entered)
	life_time_timer.timeout.connect(_on_timeout)
	hide()


func fire(direction: Vector3, side: GameEnums.BulletSides, type: GameEnums.BulletTypes) -> void:
	area.set_deferred("monitoring", true)
	current_side = side
	current_type = type
	mesh.material_override = materials[type]
	velocity = direction * speed
	life_time_timer.start(life_time)
	set_rotation_to_side()
	show()


func _physics_process(delta: float) -> void:
	if visible:
		global_position += velocity * delta


func set_rotation_to_side() -> void:
	if current_side == GameEnums.BulletSides.VERTICAL:
		rotation.z = deg_to_rad(vertical_angle)
	elif current_side == GameEnums.BulletSides.HORIZONTAL:
		rotation.z = deg_to_rad(horizontal_angle)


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
