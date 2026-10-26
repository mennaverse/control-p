class_name ShakeComponent
extends Node


@export var shake_enabled: bool = false
@export var shake_intensity: float = 1.0
@export var shake_duration: float = 0.12
@export var shake_speed: float = 35.0
@export var what_to_shake: Node3D

var original_position: Vector3
var time_left: float = 0.0


func _ready() -> void:
	if Engine.is_editor_hint():
		set_process(false)
		return

	original_position = what_to_shake.position


func _process(delta: float) -> void:
	if time_left <= 0.0 or not shake_enabled:
		if original_position != what_to_shake.position:
			what_to_shake.position = original_position
		set_process(false)
		return
	
	time_left -= delta
	
	var t: float = time_left / shake_duration
	var strength: float = shake_intensity * t
	
	var offset: Vector3 = Vector3(
		randf_range(-1.0, 1.0),
		randf_range(-1.0, 1.0),
		0.0
	) * strength
	
	what_to_shake.position = original_position + offset


func shake() -> void:
	if not shake_enabled:
		return
	
	time_left = shake_duration
	set_process(true)
