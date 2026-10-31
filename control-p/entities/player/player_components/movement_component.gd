class_name MovementComponent
extends Node


@export_category("Enablements")
@export var double_jump_required_upgrade: Upgrade

@export_category("References")
@export var body: Player
@export var stair_ahead_raycast: RayCast3D
@export var stair_below_raycast: RayCast3D
@export var camera: CameraComponent

@export_category("Jump Assist")
@export var coyote_frames: int = 6
@export var jump_buffer_frames: int = 6

@export_category("Dash")
@export var dash_particles_pivot: Node3D
@export var dash_particles: GPUParticles3D
@export var dash_amount: int = 2
@export var dash_speed: float = 18.0
@export var dash_duration: float = 0.2
@export var dash_cooldown: float = 0.7
@export var dash_inertia: float = 5.0

@export_category("Settings")
@export var max_ground_speed: float = 7.0
@export var max_ground_side_speed: float = 5.0
@export var max_ground_back_speed: float = 7.0
@export var max_air_speed: float = 1.7
@export var max_air_side_speed: float = 1.2
@export var max_air_back_speed: float = 1.7
@export var ground_accel: float = 50.0
@export var air_accel: float = 15.0
@export var friction: float = 6.0
@export var jump_force: float = 5.4
@export var max_step_height: float = 0.6
@export var landing_impact_threshold: float = 12.0

var dash_count: int = 0
var dash_jump_pressed: bool = false
var dash_original_horizontal_velocity: Vector2 = Vector2.ZERO
var dash_time_left: float = 0.0
var dash_cooldown_left: float = 0.0
var dash_direction: Vector3 = Vector3.ZERO
var can_double_jump: bool = false
var jump_triggered: bool = false
var snapped_to_stairs: bool = false
var was_on_floor_last_frame: bool = false
var last_vertical_velocity: float = 0.0
var was_on_floor: int = 0
var jump_buffer_until: int = 0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")


func _ready() -> void:
	camera.ground_speed = max_ground_speed
	_update_dash_indicator()


func _physics_process(delta: float) -> void:
	if not PlayerManager.can_move:
		return

	if dash_count > 0:
		dash_cooldown_left -= delta
		if dash_cooldown_left <= 0.0:
			dash_count -= 1
			dash_cooldown_left = dash_cooldown if dash_count > 0 else 0.0
		_update_dash_indicator()

	move_with_step(delta)
	
	if body.is_on_floor() and not was_on_floor_last_frame:
		_on_landed()
	
	was_on_floor_last_frame = body.is_on_floor()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("jump"):
		jump_buffer_until = Engine.get_physics_frames() + jump_buffer_frames
	
	if event.is_action_released("jump"):
		jump_buffer_until = 0

	if event.is_action_pressed("dash"):
		_try_start_dash()


func move_with_step(delta: float) -> void:
	if body.is_on_floor():
		was_on_floor = Engine.get_physics_frames()
	
	move(delta)
	_check_snap_down_to_stairs()


func move(delta: float) -> void:
	var input_dir: Vector2 = Input.get_vector(
		"move_left",
		"move_right",
		"move_forward",
		"move_back"
	)

	var wish_dir: Vector3 = _get_wish_dir(input_dir)
	var has_double_jump_upgrade: bool = PlayerManager.has_upgrade(double_jump_required_upgrade)
	
	var on_floor: bool = body.is_on_floor()
	var frames_since_floor: int = Engine.get_physics_frames() - was_on_floor
	var can_coyote_jump: bool = frames_since_floor <= coyote_frames

	var ground_speed: float = _get_directional_speed(
		input_dir,
		max_ground_speed,
		max_ground_side_speed,
		max_ground_back_speed
	)

	var air_speed: float = _get_directional_speed(
		input_dir,
		max_air_speed,
		max_air_side_speed,
		max_air_back_speed
	)
	
	if not on_floor:
		body.velocity.y -= gravity * delta
	elif has_double_jump_upgrade:
		can_double_jump = true
	
	var dashing: bool = dash_time_left > 0.0
	if dashing:
		dash_particles_pivot.global_position = camera.camera.global_position
		body.velocity.x = dash_direction.x * dash_speed
		body.velocity.z = dash_direction.z * dash_speed

		if not dash_jump_pressed:
			body.velocity.y = 0.0
			if on_floor and Input.is_action_just_pressed("jump"):
				dash_jump_pressed = true
				jump_buffer_until = 0
				body.velocity.y = jump_force
				jump_triggered = true

		dash_time_left = maxf(0.0, dash_time_left - delta)
	elif not Input.is_action_pressed("jump") and on_floor:
		_apply_friction(delta)
		_accelerate(wish_dir, ground_accel, ground_speed, delta)
	else:
		_air_accelerate(wish_dir, air_accel, air_speed, delta)
	
	last_vertical_velocity = body.velocity.y
	
	var buffered: bool = Engine.get_physics_frames() <= jump_buffer_until
	
	if not dashing and (buffered or Input.is_action_pressed("jump")):
		if on_floor or can_coyote_jump:
			body.velocity.y = jump_force
			jump_triggered = true
		elif (
				has_double_jump_upgrade
				and can_double_jump
				and Input.is_action_just_pressed("jump")
		):
			body.velocity.y = jump_force
			can_double_jump = false
			dash_jump_pressed = false
	
	if not _check_snap_up_stairs(delta):
		body.move_and_slide()
		_check_snap_down_to_stairs()

	if dashing and dash_time_left == 0.0:
		if not dash_jump_pressed:
			body.velocity.x = dash_original_horizontal_velocity.x * dash_inertia
			body.velocity.z = dash_original_horizontal_velocity.y * dash_inertia

		dash_jump_pressed = false


func _try_start_dash() -> void:
	if dash_time_left > 0.0 or dash_count >= dash_amount:
		# TODO: Play dash cooldown sound and ui thing
		return

	var input_dir: Vector2 = Input.get_vector(
		"move_left",
		"move_right",
		"move_forward",
		"move_back"
	)

	var direction: Vector3 = _get_wish_dir(input_dir)
	direction.y = 0.0

	if direction.length_squared() < 0.001:
		direction = -body.global_basis.z
		direction.y = 0.0

	direction = direction.normalized()
	dash_original_horizontal_velocity = Vector2(direction.x, direction.z)
	dash_direction = direction
	dash_time_left = dash_duration

	var start_recharge: bool = dash_count == 0

	if dash_particles:
		if dash_particles_pivot:
			# dash_particles_pivot.rotation.y = atan2(direction.x, direction.z)
			var particle_yaw: float = atan2(-direction.x, -direction.z)
			dash_particles_pivot.global_rotation = Vector3(0.0, particle_yaw, 0.0)
		dash_particles.restart()

	dash_count += 1
	if start_recharge:
		dash_cooldown_left = dash_cooldown

	_update_dash_indicator()


func _update_dash_indicator() -> void:
	var recharge_progress: float = 0.0
	if dash_count > 0 and dash_cooldown > 0.0:
		recharge_progress = 1.0 - clampf(
			dash_cooldown_left / dash_cooldown,
			0.0,
			1.0
		)

	var charge_fraction: float = (
		float(dash_amount - dash_count) + recharge_progress
	) / float(dash_amount)

	body.game_ui.set_dash_indicator(charge_fraction * 100.0)


func _get_directional_speed(
		input_dir: Vector2,
		forward_speed: float,
		side_speed: float,
		backward_speed: float
) -> float:
	var forward_weight: float = maxf(-input_dir.y, 0.0)
	var backward_weight: float = maxf(input_dir.y, 0.0)
	var side_weight: float = absf(input_dir.x)
	var total_weight: float = forward_weight + backward_weight + side_weight

	if total_weight == 0.0:
		return forward_speed

	return (
		forward_weight * forward_speed
		+ side_weight * side_speed
		+ backward_weight * backward_speed
	) / total_weight


func _get_wish_dir(input_dir: Vector2) -> Vector3:
	var basis: Basis = body.global_basis
	var forward: Vector3 = -basis.z
	var right: Vector3 = basis.x

	forward.y = 0.0
	right.y = 0.0

	var direction: Vector3 = right * input_dir.x + forward * -input_dir.y
	return direction.normalized()


func _on_landed() -> void:
	var fall_speed: float = absf(last_vertical_velocity)
	
	if fall_speed < landing_impact_threshold:
		return
	
	camera.add_landing_impact(fall_speed)


func _is_surface_too_steep(normal: Vector3) -> bool:
	return normal.angle_to(Vector3.UP) > body.floor_max_angle


func _run_body_test_motion(
		from: Transform3D,
		motion: Vector3,
		result: PhysicsTestMotionResult3D = null
) -> bool:
	if not result:
		result = PhysicsTestMotionResult3D.new()
	
	var params: PhysicsTestMotionParameters3D = PhysicsTestMotionParameters3D.new()
	params.from = from
	params.motion = motion
	return PhysicsServer3D.body_test_motion(body.get_rid(), params, result)


func _check_snap_down_to_stairs() -> void:
	var did_snap: bool = false
	var floor_below: bool = (
			stair_below_raycast.is_colliding()
			and not _is_surface_too_steep(stair_below_raycast.get_collision_normal())
	)
	
	if (
			not body.is_on_floor()
			and body.velocity.y <= 0.0
			and (was_on_floor_last_frame or snapped_to_stairs)
			and floor_below
	):
		var body_test_result: PhysicsTestMotionResult3D = PhysicsTestMotionResult3D.new()
		if _run_body_test_motion(
				body.global_transform,
				Vector3(0, -max_step_height, 0),
				body_test_result
		):
			var translate_y: float = body_test_result.get_travel().y
			body.position.y += translate_y
			body.apply_floor_snap()
			did_snap = true
	
	snapped_to_stairs = did_snap


func _check_snap_up_stairs(delta: float) -> bool:
	if not body.is_on_floor() and not snapped_to_stairs:
		return false
	
	if jump_triggered:
		snapped_to_stairs = false
		jump_triggered = false
		return false
	
	
	var expected_move_motion: Vector3 = body.velocity * Vector3(1, 0, 1) * delta
	var step_pos_with_clearance: Transform3D = body.global_transform.translated(
			expected_move_motion + Vector3(0, max_step_height * 2, 0)
	)
	
	var down_check_result: PhysicsTestMotionResult3D = PhysicsTestMotionResult3D.new()
	if (
			_run_body_test_motion(
				step_pos_with_clearance,
				Vector3(0, -max_step_height * 2, 0),
				down_check_result
			)
			and down_check_result.get_collider() is StaticBody3D
	):
		var step_height: float = ((
				(step_pos_with_clearance.origin + down_check_result.get_travel())
				- body.global_position).y
		)
		
		if (
				step_height > max_step_height
				or step_height < 0.01
				or (down_check_result.get_collision_point() - body.global_position).y > max_step_height
		):
			return false
		
		stair_ahead_raycast.global_position = (
			down_check_result.get_collision_point()
			+ Vector3(0, max_step_height, 0)
			+ expected_move_motion.normalized()
			* 0.1
		)
		stair_ahead_raycast.force_raycast_update()
		if (
				stair_ahead_raycast.is_colliding()
				and not _is_surface_too_steep(stair_ahead_raycast.get_collision_normal())
		):
			body.global_position = step_pos_with_clearance.origin + down_check_result.get_travel()
			body.apply_floor_snap()
			snapped_to_stairs = true
			return true
	
	return false


func _accelerate(wish_dir: Vector3, accel: float, max_speed: float, delta: float) -> void:
	var current_speed: float = body.velocity.dot(wish_dir)
	var add_speed: float = max_speed - current_speed
	if add_speed <= 0:
		return
	
	var accel_speed: float = accel * delta * max_speed
	if accel_speed > add_speed:
		accel_speed = add_speed
	
	body.velocity += wish_dir * accel_speed


func _air_accelerate(wish_dir: Vector3, accel: float, max_speed: float, delta: float) -> void:
	var wish_speed: float = max_speed
	var current_speed: float = body.velocity.dot(wish_dir)
	var add_speed: float = wish_speed - current_speed
	if add_speed <= 0:
		return

	var accel_speed: float = accel * wish_speed * delta
	if accel_speed > add_speed:
		accel_speed = add_speed

	body.velocity += wish_dir * accel_speed


func _apply_friction(delta: float) -> void:
	var speed: float = Vector3(body.velocity.x, 0.0, body.velocity.z).length()
	if speed < 0.1:
		body.velocity.x = 0.0
		body.velocity.z = 0.0
		return

	var drop: float = speed * friction * delta
	var new_speed: float = maxf(speed - drop, 0.0)
	new_speed /= speed

	body.velocity.x *= new_speed
	body.velocity.z *= new_speed
