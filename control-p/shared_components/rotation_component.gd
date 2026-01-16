class_name RotationComponent
extends Node


@export var floating_enabled: bool = true
@export var floating_amplitude: float = 0.3
@export var floating_speed: float = 2.0
@export var rotating_speed: float = 100.0

var time: float = 0.0

@onready var parent: Node3D = get_parent()
@onready var base_y: float = parent.position.y


func _process(delta: float) -> void:
	if not parent.visible or not floating_enabled:
		return
	
	parent.rotate_y(-deg_to_rad(rotating_speed) * delta)
	time = fmod(time + delta * floating_speed, TAU)
	parent.position.y = base_y + sin(time) * floating_amplitude
