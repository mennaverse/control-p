class_name Bullet
extends Node3D


@export_category("References")
@export var life_time_timer: Timer

@export_category("Settings")
@export var speed: float = 60.0
@export var life_time: float = 3.0

var velocity: Vector3


func _ready() -> void:
	life_time_timer.timeout.connect(_on_timeout)


func fire(direction: Vector3, _side: GameEnums.BulletSides) -> void:
	show()
	velocity = direction * speed
	life_time_timer.start(life_time)


func _physics_process(delta: float) -> void:
	global_position += velocity * delta


func _on_timeout() -> void:
	hide()
