extends GutTest

const PlayerScript: GDScript = preload("res://entities/player/player.gd")

var body: Player
var movement: MovementComponent
var _off_tree_nodes: Array[Node] = []


func before_each() -> void:
	body = partial_double(PlayerScript).new()
	_off_tree_nodes.append(body)

	movement = MovementComponent.new()
	movement.body = body
	_off_tree_nodes.append(movement)


func after_each() -> void:
	_release_actions()
	for node: Node in _off_tree_nodes:
		if is_instance_valid(node):
			node.free()
	_off_tree_nodes.clear()


func _release_actions() -> void:
	for action: StringName in [&"move_forward", &"move_back", &"move_left", &"move_right", &"jump"]:
		if InputMap.has_action(action) and Input.is_action_pressed(action):
			Input.action_release(action)


func _action_event(_action: StringName, _pressed: bool) -> InputEventAction:
	var event: InputEventAction = InputEventAction.new()
	event.action = _action
	event.pressed = _pressed
	return event


func test_accelerate_adds_speed_along_the_wish_direction() -> void:
	body.velocity = Vector3.ZERO
	movement._accelerate(Vector3.FORWARD, 50.0, 7.0, 0.5)
	assert_eq(body.velocity, Vector3(0.0, 0.0, -7.0))


func test_accelerate_never_passes_the_max_speed() -> void:
	body.velocity = Vector3(0.0, 0.0, -9.0)
	movement._accelerate(Vector3.FORWARD, 50.0, 7.0, 0.5)
	assert_eq(body.velocity, Vector3(0.0, 0.0, -9.0))


func test_accelerate_caps_the_gain_to_the_missing_speed() -> void:
	body.velocity = Vector3(0.0, 0.0, -6.5)
	movement._accelerate(Vector3.FORWARD, 50.0, 7.0, 0.5)
	assert_eq(body.velocity, Vector3(0.0, 0.0, -7.0))


func test_accelerate_does_nothing_without_a_wish_direction() -> void:
	body.velocity = Vector3(1.0, 2.0, 3.0)
	movement._accelerate(Vector3.ZERO, 50.0, 7.0, 0.5)
	assert_eq(body.velocity, Vector3(1.0, 2.0, 3.0))


func test_accelerate_scales_with_delta() -> void:
	body.velocity = Vector3.ZERO
	movement._accelerate(Vector3.FORWARD, 50.0, 100.0, 0.01)
	assert_almost_eq(body.velocity.z, -50.0, 0.0001)


func test_accelerate_speeds_up_in_the_direction_the_body_already_moves() -> void:
	body.velocity = Vector3(0.0, 0.0, -1.0)
	movement._accelerate(Vector3.FORWARD, 50.0, 7.0, 0.5)
	assert_eq(body.velocity, Vector3(0.0, 0.0, -7.0))


func test_air_accelerate_adds_speed_along_the_wish_direction() -> void:
	body.velocity = Vector3.ZERO
	movement._air_accelerate(Vector3.FORWARD, 15.0, 1.7, 0.5)
	assert_eq(body.velocity, Vector3(0.0, 0.0, -1.7))


func test_air_accelerate_never_passes_the_max_speed() -> void:
	body.velocity = Vector3(0.0, 0.0, -3.0)
	movement._air_accelerate(Vector3.FORWARD, 15.0, 1.7, 0.5)
	assert_eq(body.velocity, Vector3(0.0, 0.0, -3.0))


func test_air_accelerate_caps_the_gain_to_the_missing_speed() -> void:
	body.velocity = Vector3(0.0, 0.0, -1.0)
	movement._air_accelerate(Vector3.FORWARD, 15.0, 1.7, 0.5)
	assert_eq(body.velocity, Vector3(0.0, 0.0, -1.7))


func test_air_accelerate_does_nothing_without_a_wish_direction() -> void:
	body.velocity = Vector3(1.0, 2.0, 3.0)
	movement._air_accelerate(Vector3.ZERO, 15.0, 1.7, 0.5)
	assert_eq(body.velocity, Vector3(1.0, 2.0, 3.0))


func test_air_accelerate_is_faster_than_the_ground_curve_on_the_same_inputs() -> void:
	var ground_body: Player = partial_double(PlayerScript).new()
	_off_tree_nodes.append(ground_body)
	ground_body.velocity = Vector3.ZERO
	movement._accelerate(Vector3.FORWARD, 1.0, 1.7, 0.5)

	body.velocity = Vector3.ZERO
	movement._air_accelerate(Vector3.FORWARD, 1.0, 1.7, 0.5)

	assert_gt(absf(body.velocity.z), absf(ground_body.velocity.z))


func test_apply_friction_zeroes_already_tiny_speeds() -> void:
	body.velocity = Vector3(0.05, 8.0, 0.0)
	movement._apply_friction(0.1)
	assert_eq(body.velocity, Vector3(0.0, 8.0, 0.0))


func test_apply_friction_reduces_the_horizontal_speed() -> void:
	body.velocity = Vector3(10.0, 3.0, 0.0)
	movement._apply_friction(0.1)
	assert_eq(body.velocity, Vector3(4.0, 3.0, 0.0))


func test_apply_friction_never_pushes_the_speed_below_zero() -> void:
	body.velocity = Vector3(1.0, 0.0, 0.0)
	movement._apply_friction(10.0)
	assert_eq(body.velocity, Vector3(0.0, 0.0, 0.0))


func test_apply_friction_leaves_the_vertical_velocity_untouched() -> void:
	body.velocity = Vector3(0.0, -9.8, 0.0)
	movement._apply_friction(0.016)
	assert_almost_eq(body.velocity.y, -9.8, 0.0001)


func test_apply_friction_with_no_speed_does_nothing() -> void:
	body.velocity = Vector3(0.0, 5.0, 0.0)
	movement._apply_friction(0.5)
	assert_eq(body.velocity, Vector3(0.0, 5.0, 0.0))


func test_apply_friction_keeps_the_speed_ratio_of_both_axes() -> void:
	body.velocity = Vector3(4.0, 0.0, -8.0)
	movement.friction = 1.0
	movement._apply_friction(0.25)
	assert_almost_eq(body.velocity.x, 3.0, 0.0001)
	assert_almost_eq(body.velocity.z, -6.0, 0.0001)


func test_wish_dir_is_zero_without_input() -> void:
	assert_eq(movement._get_wish_dir(), Vector3.ZERO)


func test_wish_dir_points_forward() -> void:
	Input.action_press(&"move_forward")
	assert_eq(movement._get_wish_dir(), Vector3.FORWARD)


func test_wish_dir_points_backward() -> void:
	Input.action_press(&"move_back")
	assert_eq(movement._get_wish_dir(), Vector3.BACK)


func test_wish_dir_points_to_the_right() -> void:
	Input.action_press(&"move_right")
	assert_eq(movement._get_wish_dir(), Vector3.RIGHT)


func test_wish_dir_combines_two_axes_and_stays_normalized() -> void:
	Input.action_press(&"move_forward")
	Input.action_press(&"move_right")
	assert_almost_eq(movement._get_wish_dir().length(), 1.0, 0.0001)
	assert_eq(movement._get_wish_dir(), Vector3(1.0, 0.0, -1.0).normalized())


func test_wish_dir_is_zero_when_both_directions_are_pressed() -> void:
	Input.action_press(&"move_forward")
	Input.action_press(&"move_back")
	assert_eq(movement._get_wish_dir(), Vector3.ZERO)


func test_wish_dir_follows_the_body_rotation() -> void:
	body.rotation.y = PI
	Input.action_press(&"move_forward")
	assert_almost_eq(movement._get_wish_dir().dot(Vector3.BACK), 1.0, 0.001)


func test_jump_press_opens_the_jump_buffer() -> void:
	movement._input(_action_event(&"jump", true))
	assert_eq(movement.jump_buffer_until, Engine.get_physics_frames() + movement.jump_buffer_frames)


func test_jump_release_closes_the_jump_buffer() -> void:
	movement._input(_action_event(&"jump", true))
	movement._input(_action_event(&"jump", false))
	assert_eq(movement.jump_buffer_until, 0)


func test_jump_buffer_uses_the_configured_window() -> void:
	movement.jump_buffer_frames = 20
	movement._input(_action_event(&"jump", true))
	assert_eq(movement.jump_buffer_until, Engine.get_physics_frames() + 20)


func test_other_actions_do_not_touch_the_jump_buffer() -> void:
	movement._input(_action_event(&"use", true))
	assert_eq(movement.jump_buffer_until, 0)


func test_flat_surface_is_not_too_steep() -> void:
	assert_false(movement._is_surface_too_steep(Vector3.UP))


func test_wall_surface_is_too_steep() -> void:
	assert_true(movement._is_surface_too_steep(Vector3.RIGHT))


func test_downward_surface_is_too_steep() -> void:
	assert_true(movement._is_surface_too_steep(Vector3.DOWN))


func test_surface_steepness_follows_the_body_floor_max_angle() -> void:
	var tilted: Vector3 = Vector3(
		sin(deg_to_rad(60.0)),
		cos(deg_to_rad(60.0)),
		0.0
	)
	assert_true(movement._is_surface_too_steep(tilted))
	body.floor_max_angle = deg_to_rad(80.0)
	assert_false(movement._is_surface_too_steep(tilted))


func test_movement_defaults() -> void:
	assert_eq(movement.max_ground_speed, 7.0)
	assert_eq(movement.max_air_speed, 1.7)
	assert_eq(movement.ground_accel, 50.0)
	assert_eq(movement.air_accel, 15.0)
	assert_eq(movement.friction, 6.0)
	assert_eq(movement.jump_force, 5.4)
	assert_eq(movement.max_step_height, 0.6)
	assert_eq(movement.coyote_frames, 6)
	assert_eq(movement.jump_buffer_frames, 6)
	assert_false(movement.can_double_jump)
	assert_false(movement.jump_triggered)
	assert_false(movement.snapped_to_stairs)