extends GutTest

var boat: BoatController


func before_each() -> void:
	boat = BoatController.new()
	add_child_autoqfree(boat)


func _add_point(position: Vector3, order: int, speed: float) -> void:
	boat.path_points.append(BoatController.BoatPath.new(position, order, speed))


func test_start_forward_sets_first_index() -> void:
	_add_point(Vector3(10, 0, 0), 0, 5.0)
	_add_point(Vector3(20, 0, 0), 1, 5.0)
	boat.start()
	assert_true(boat.is_moving)
	assert_false(boat.reverse)
	assert_eq(boat.current_point_index, 0)


func test_start_reverse_sets_last_index() -> void:
	_add_point(Vector3(10, 0, 0), 0, 5.0)
	_add_point(Vector3(20, 0, 0), 1, 5.0)
	boat.start(true)
	assert_true(boat.is_moving)
	assert_true(boat.reverse)
	assert_eq(boat.current_point_index, 1)


func test_start_with_no_points_keeps_idle() -> void:
	boat.start()
	assert_false(boat.is_moving)


func test_moves_toward_first_point() -> void:
	_add_point(Vector3(10, 0, 0), 0, 5.0)
	boat.start()
	boat.global_position = Vector3.ZERO
	boat.current_speed = 5.0
	boat._move_platform(1.0)
	assert_eq(boat.global_position, Vector3(5, 0, 0))


func test_moves_at_configured_speed() -> void:
	_add_point(Vector3(10, 0, 0), 0, 5.0)
	boat.start()
	boat.global_position = Vector3.ZERO
	boat.current_speed = 2.0
	boat._move_platform(0.5)
	assert_eq(boat.global_position, Vector3(1, 0, 0))


func test_reaches_point_and_advances_to_next() -> void:
	_add_point(Vector3(0.1, 0, 0), 0, 5.0)
	_add_point(Vector3(10, 0, 0), 1, 3.0)
	boat.start()
	boat.global_position = Vector3.ZERO
	boat.current_speed = 5.0
	boat._move_platform(1.0)
	assert_eq(boat.current_point_index, 1)
	assert_eq(boat.current_speed, 3.0)


func test_reverses_when_reaching_end() -> void:
	_add_point(Vector3.ZERO, 0, 5.0)
	_add_point(Vector3.ZERO, 1, 5.0)
	boat.start()
	boat.global_position = Vector3.ZERO
	boat.current_speed = 5.0
	boat._move_platform(1.0)
	assert_eq(boat.current_point_index, 1)
	boat._move_platform(1.0)
	assert_true(boat.reverse)
	assert_eq(boat.current_point_index, 1)


func test_check_index_clamps_negative() -> void:
	_add_point(Vector3.ZERO, 0, 5.0)
	_add_point(Vector3(5, 0, 0), 1, 5.0)
	boat.current_point_index = -3
	boat.reverse = true
	boat._check_index_is_limit()
	assert_eq(boat.current_point_index, 0)
	assert_false(boat.reverse)


func test_check_index_clamps_beyond_end_and_reverses() -> void:
	_add_point(Vector3.ZERO, 0, 5.0)
	_add_point(Vector3(5, 0, 0), 1, 5.0)
	boat.current_point_index = 7
	boat._check_index_is_limit()
	assert_eq(boat.current_point_index, 1)
	assert_true(boat.reverse)


func test_physics_process_tracks_platform_delta() -> void:
	_add_point(Vector3(10, 0, 0), 0, 5.0)
	boat.start()
	boat.global_position = Vector3.ZERO
	boat.current_speed = 5.0
	boat._physics_process(1.0)
	assert_eq(boat.platform_delta, Vector3(5, 0, 0))


func test_ready_collects_path_nodes_from_group() -> void:
	var path_node: BoatPathNode = BoatPathNode.new()
	path_node.path_id = "boat_test"
	path_node.order = 2
	path_node.speed = 4.0
	path_node.position = Vector3(5, 2, 1)
	add_child_autoqfree(path_node)
	path_node.add_to_group(&"boat_path_nodes")
	var second: BoatPathNode = BoatPathNode.new()
	second.path_id = "boat_test"
	second.order = 1
	second.speed = 3.0
	second.position = Vector3(1, 2, 1)
	add_child_autoqfree(second)
	second.add_to_group(&"boat_path_nodes")
	var controlled: BoatController = BoatController.new()
	controlled.path_id = "boat_test"
	add_child_autoqfree(controlled)
	assert_eq(controlled.path_points.size(), 2)
	assert_eq(controlled.path_points[0].order, 1)
	assert_eq(controlled.path_points[1].order, 2)


func _make_activator(params: String) -> Activator:
	var activator: Activator = Activator.new()
	add_child_autoqfree(activator)
	activator.parse_params(params)
	return activator


func test_activate_starts_forward_without_params() -> void:
	_add_point(Vector3(10, 0, 0), 0, 5.0)
	_add_point(Vector3(20, 0, 0), 1, 5.0)
	boat.reverse = true
	boat._activate(_make_activator(""))
	assert_true(boat.is_moving)
	assert_false(boat.reverse)
	assert_eq(boat.current_point_index, 0)


func test_activate_uses_first_param_as_direction() -> void:
	_add_point(Vector3(10, 0, 0), 0, 5.0)
	_add_point(Vector3(20, 0, 0), 1, 5.0)
	boat._activate(_make_activator("1"))
	assert_true(boat.is_moving)
	assert_true(boat.reverse)
	assert_eq(boat.current_point_index, 1)


func test_on_activator_restored_starts_moving() -> void:
	_add_point(Vector3(10, 0, 0), 0, 5.0)
	_add_point(Vector3(20, 0, 0), 1, 5.0)
	boat._on_activator_restored(_make_activator("0"))
	assert_true(boat.is_moving)
	assert_false(boat.reverse)
	assert_eq(boat.current_point_index, 0)