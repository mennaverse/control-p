class_name CameraComponent
extends Node


@export_category("References")
@export var player: CharacterBody3D
@export var camera: Camera3D

@export_category("Settings")
@export var mouse_sensitivity: float = 0.05
@export var min_pitch: float = -89.0
@export var max_pitch: float = 89.0
@export var auto_strafe_strength: float = 1.0

var pitch: float = 0.0
var mouse_x: float = 0.0


func _ready() -> void:
	# TODO: remove
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		mouse_x = event.relative.x
		_handle_mouse(event.relative)


func _handle_mouse(mouse_delta: Vector2) -> void:
	var yaw: float = -mouse_delta.x * mouse_sensitivity
	var pitch_delta: float = -mouse_delta.y * mouse_sensitivity

	player.rotate_y(deg_to_rad(yaw))

	pitch = clamp(pitch + pitch_delta, min_pitch, max_pitch)
	camera.rotation.x = deg_to_rad(pitch)
