class_name Bullet
extends Node3D


@export_category("References")
@export var life_time_timer: Timer

@export_category("Settings")
@export var speed: float = 60.0
@export var life_time: float = 3.0
@export var vertical_angle: float = 90.0
@export var horizontal_angle: float = 0.0

var current_side: GameEnums.BulletSides
var velocity: Vector3


func _ready() -> void:
	life_time_timer.timeout.connect(_on_timeout)


func fire(direction: Vector3, side: GameEnums.BulletSides) -> void:
	current_side = side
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

func _on_timeout() -> void:
	hide()
