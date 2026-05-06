class_name CameraComponent
extends Node


@export_category("References")
@export var movement: MovementComponent
@export var player: Player
@export var camera: Camera3D

@export_category("Settings")
@export var mouse_sensitivity: float = 0.05
@export var analog_sensitivity: float = 150.0
@export var min_pitch: float = -89.0
@export var max_pitch: float = 89.0

@export_category("Shake")
@export var shake_enabled: bool = true
@export var shake_return_speed: float = 5.0

@export_category("Strafe Tilt")
@export var strafe_tilt_enabled: bool = true
@export var auto_strafe_strength: float = 4.0
@export var strafe_rotation: float = 3.0

@export_category("Head Bob")
@export var bob_enabled: bool = true
@export var bob_frequency: float = 8.0
@export var bob_amplitude: float = 0.1
@export var bob_return_speed: float = 10.0

@export_category("Dynamic FOV")
@export var dynamic_fov_enabled: bool = true
@export var base_fov: float = 80.0
@export var max_fov: float = 95.0
@export var fov_lerp_speed: float = 6.0
@export var ground_speed: float

@export_category("Landing Impact")
@export var landing_impact_enabled: bool = true
@export var landing_pitch: float = 4.0
@export var landing_fov_boost: float = 3.0
@export var landing_return_speed: float = 18.0

var pitch: float = 0.0
var mouse_x: float = 0.0
var current_roll: float = 0.0
var bob_time: float = 0.0
var camera_origin: Vector3
var landing_offset: float = 0.0
var landing_fov_offset: float = 0.0
var landing_pitch_offset: float = 0.0
var shake_time_left: float = 0.0
var shake_total_time: float = 0.0
var shake_strength: float = 0.0
var rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	# TODO: remove
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	rng.randomize()
	camera_origin = camera.position
	camera.fov = base_fov


func _process(delta: float) -> void:
	if strafe_tilt_enabled:
		_handle_strafe_tilt(delta)
	if bob_enabled:
		_handle_head_bob(delta)
	if dynamic_fov_enabled:
		_handle_dynamic_fov(delta)
	if landing_impact_enabled:
		_handle_landing_impact(delta)
	if shake_enabled:
		_handle_camera_shake(delta)
	_handle_analog_look(delta)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		mouse_x = event.relative.x
		_handle_mouse(event.relative)


func add_landing_impact(fall_speed: float) -> void:
	var strength: float = clampf(fall_speed / 15.0, 0.0, 1.0)
	landing_pitch_offset -= landing_pitch * strength


func shake_camera(duration: float = 0.2, intensity: float = 0.12) -> void:
	shake_total_time = maxf(shake_total_time, duration)
	shake_time_left = maxf(shake_time_left, duration)
	shake_strength = maxf(shake_strength, intensity)


func stop_camera_shake() -> void:
	shake_time_left = 0.0
	shake_total_time = 0.0
	shake_strength = 0.0
	camera.h_offset = 0.0
	camera.v_offset = 0.0


func _handle_analog_look(delta: float) -> void:
	if not PlayerManager.can_move:
		return
	var look_vector: Vector2 = Input.get_vector("look_left", "look_right", "look_up", "look_down")
	if look_vector.length_squared() < 0.001:
		return
	mouse_x = look_vector.x
	var yaw: float = -look_vector.x * analog_sensitivity * delta
	var pitch_delta: float = -look_vector.y * analog_sensitivity * delta
	player.rotate_y(deg_to_rad(yaw))
	pitch = clamp(pitch + pitch_delta, min_pitch, max_pitch)
	camera.rotation.x = deg_to_rad(pitch)


func _handle_mouse(mouse_delta: Vector2) -> void:
	if not PlayerManager.can_move:
		return
	
	var yaw: float = -mouse_delta.x * mouse_sensitivity
	var pitch_delta: float = -mouse_delta.y * mouse_sensitivity
	
	player.rotate_y(deg_to_rad(yaw))
	
	pitch = clamp(pitch + pitch_delta, min_pitch, max_pitch)
	camera.rotation.x = deg_to_rad(pitch)


func _handle_strafe_tilt(delta: float) -> void:
	if not PlayerManager.can_move:
		return
	
	var input_dir: int = 0
	
	if Input.is_action_pressed("move_left"):
		input_dir -= 1
	if Input.is_action_pressed("move_right"):
		input_dir += 1
	
	var target_roll: float = -input_dir * strafe_rotation
	
	current_roll = lerpf(
		current_roll,
		target_roll,
		delta * auto_strafe_strength
	)
	
	camera.rotation.z = deg_to_rad(current_roll)


func _handle_head_bob(delta: float) -> void:
	var is_moving: bool = (
			Input.is_action_pressed("move_forward")
			or Input.is_action_pressed("move_back")
			or Input.is_action_pressed("move_left")
			or Input.is_action_pressed("move_right")
	) and player.is_on_floor() and player.velocity.length() > 0.25
	
	if is_moving and PlayerManager.can_move:
		bob_time += delta * bob_frequency
		bob_time = fmod(bob_time, PI)
		
		var bob_y: float = sin(bob_time) * bob_amplitude
		
		camera.position = camera_origin + Vector3(0, bob_y, 0)
	else:
		camera.position = camera.position.lerp(
			camera_origin, delta * bob_return_speed
		)


func _handle_dynamic_fov(delta: float) -> void:
	var horizontal_speed: float = Vector2(
		player.velocity.x,
		player.velocity.z
	).length()
	
	var speed_ratio: float = inverse_lerp(
		ground_speed,
		ground_speed * 2.0,
		horizontal_speed
	)
	
	speed_ratio = clampf(speed_ratio, 0.0, 1.0)
	
	var target_fov: float = lerpf(base_fov, max_fov, speed_ratio)
	
	camera.fov = lerpf(
		camera.fov,
		target_fov,
		delta * fov_lerp_speed
	)


func _handle_landing_impact(delta: float) -> void:
	landing_pitch_offset = lerp(
		landing_pitch_offset,
		0.0,
		delta * landing_return_speed
	)
	
	camera.rotation.x = deg_to_rad(
		pitch + landing_pitch_offset
	)


func _handle_camera_shake(delta: float) -> void:
	if shake_time_left <= 0.0:
		camera.h_offset = lerpf(camera.h_offset, 0.0, delta * shake_return_speed)
		camera.v_offset = lerpf(camera.v_offset, 0.0, delta * shake_return_speed)
		return

	shake_time_left = maxf(shake_time_left - delta, 0.0)

	var fade: float = 1.0
	if shake_total_time > 0.0:
		fade = shake_time_left / shake_total_time

	var current_strength: float = shake_strength * fade
	camera.h_offset = rng.randf_range(-current_strength, current_strength)
	camera.v_offset = rng.randf_range(-current_strength, current_strength)

	if shake_time_left == 0.0:
		shake_total_time = 0.0
		shake_strength = 0.0
