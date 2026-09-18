extends GutTest


func _make_mesh_target() -> MeshInstance3D:
	var target: MeshInstance3D = MeshInstance3D.new()
	add_child_autoqfree(target)
	return target


func test_transparency_disable_and_enable_sets_transparency() -> void:
	var target: MeshInstance3D = _make_mesh_target()
	var component: TransparencyComponent = TransparencyComponent.new()
	add_child_autoqfree(component)
	component.targets = [target]
	component.disable(0.5)
	assert_eq(target.transparency, 0.5)
	component.enable()
	assert_eq(target.transparency, 0.0)


func test_transparency_disable_defaults_to_065() -> void:
	var target: MeshInstance3D = _make_mesh_target()
	var component: TransparencyComponent = TransparencyComponent.new()
	add_child_autoqfree(component)
	component.targets = [target]
	component.disable()
	assert_almost_eq(target.transparency, 0.65, 0.001)


func test_transparency_apply_empty_targets_is_safe() -> void:
	var component: TransparencyComponent = TransparencyComponent.new()
	add_child_autoqfree(component)
	component.targets = []
	component.disable()
	component.enable()
	assert_eq(component.targets.size(), 0)


func test_pulse_process_applies_transparency_value() -> void:
	var target: MeshInstance3D = _make_mesh_target()
	var transparency: TransparencyComponent = TransparencyComponent.new()
	add_child_autoqfree(transparency)
	transparency.targets = [target]
	var pulse: PulseComponent = PulseComponent.new()
	add_child_autoqfree(pulse)
	pulse.transparency = transparency
	pulse.min_value = 0.5
	pulse.max_value = 0.9
	pulse._time = PI / 2.0
	pulse.enabled = true
	pulse._process(0.0)
	assert_almost_eq(target.transparency, 0.9, 0.001)


func test_pulse_process_skipped_when_disabled() -> void:
	var target: MeshInstance3D = _make_mesh_target()
	var transparency: TransparencyComponent = TransparencyComponent.new()
	add_child_autoqfree(transparency)
	transparency.targets = [target]
	var pulse: PulseComponent = PulseComponent.new()
	add_child_autoqfree(pulse)
	pulse.transparency = transparency
	pulse.enabled = false
	pulse._process(1.0)
	assert_eq(target.transparency, 0.0)


func test_pulse_value_stays_in_bounds_over_time() -> void:
	var target: MeshInstance3D = _make_mesh_target()
	var transparency: TransparencyComponent = TransparencyComponent.new()
	add_child_autoqfree(transparency)
	transparency.targets = [target]
	var pulse: PulseComponent = PulseComponent.new()
	add_child_autoqfree(pulse)
	pulse.transparency = transparency
	pulse.min_value = 0.3
	pulse.max_value = 0.8
	pulse.enabled = true
	for i in 40:
		pulse._process(0.05)
		assert_between(target.transparency, 0.3, 0.8)


func test_pulse_affects_scale() -> void:
	var target: MeshInstance3D = _make_mesh_target()
	var transparency: TransparencyComponent = TransparencyComponent.new()
	add_child_autoqfree(transparency)
	transparency.targets = [target]
	var pulse: PulseComponent = PulseComponent.new()
	add_child_autoqfree(pulse)
	pulse.transparency = transparency
	pulse.affect_transparency = false
	pulse.affect_scale = true
	pulse.min_value = 0.0
	pulse._time = 0.0
	pulse.enabled = true
	pulse._process(0.0)
	assert_eq(target.scale, Vector3.ONE * 0.95)


func test_pulse_start_enables_and_stop_resets() -> void:
	var target: MeshInstance3D = _make_mesh_target()
	var transparency: TransparencyComponent = TransparencyComponent.new()
	add_child_autoqfree(transparency)
	transparency.targets = [target]
	var pulse: PulseComponent = PulseComponent.new()
	add_child_autoqfree(pulse)
	pulse.transparency = transparency
	pulse.start()
	assert_true(pulse.enabled)
	assert_almost_eq(target.transparency, 0.65, 0.001)
	pulse.stop()
	assert_false(pulse.enabled)
	assert_eq(target.transparency, 0.0)
	assert_eq(target.scale, Vector3.ONE)


func test_rotation_process_rotates_around_y_axis() -> void:
	var parent: Node3D = Node3D.new()
	add_child_autoqfree(parent)
	var rotation_component: RotationComponent = RotationComponent.new()
	rotation_component.floating_amplitude = 0.0
	rotation_component.rotating_speed = 100.0
	parent.add_child(rotation_component)
	rotation_component._process(1.0)
	var expected_rotation: float = -(deg_to_rad(100.0) * 1.0)
	assert_almost_eq(rotation_component.parent.rotation.y, expected_rotation, 0.001)


func test_rotation_floating_moves_parent_y() -> void:
	var parent: Node3D = Node3D.new()
	add_child_autoqfree(parent)
	parent.position = Vector3(0, 5, 0)
	var rotation_component: RotationComponent = RotationComponent.new()
	rotation_component.rotating_speed = 0.0
	rotation_component.floating_amplitude = 0.3
	rotation_component.floating_speed = 2.0
	parent.add_child(rotation_component)
	rotation_component._process(1.0)
	var expected_y: float = 5.0 + sin(2.0) * 0.3
	assert_almost_eq(parent.position.y, expected_y, 0.001)


func test_rotation_skips_when_parent_not_visible() -> void:
	var parent: Node3D = Node3D.new()
	add_child_autoqfree(parent)
	var rotation_component: RotationComponent = RotationComponent.new()
	rotation_component.floating_enabled = false
	parent.add_child(rotation_component)
	parent.visible = false
	rotation_component._process(1.0)
	assert_eq(rotation_component.parent.rotation.y, 0.0)


func test_shake_records_original_position() -> void:
	var target: Node3D = Node3D.new()
	add_child_autoqfree(target)
	target.position = Vector3(1, 2, 3)
	var component: ShakeComponent = ShakeComponent.new()
	component.what_to_shake = target
	component.shake_enabled = true
	add_child_autoqfree(component)
	assert_eq(component.original_position, Vector3(1, 2, 3))


func test_shake_returns_to_original_after_duration() -> void:
	var target: Node3D = Node3D.new()
	add_child_autoqfree(target)
	target.position = Vector3(1, 2, 3)
	var component: ShakeComponent = ShakeComponent.new()
	component.what_to_shake = target
	component.shake_enabled = true
	add_child_autoqfree(component)
	component.shake()
	assert_true(component.time_left > 0.0)
	component._process(component.shake_duration)
	component._process(0.0)
	assert_eq(target.position, Vector3(1, 2, 3))


func test_shake_without_enable_does_nothing() -> void:
	var target: Node3D = Node3D.new()
	add_child_autoqfree(target)
	target.position = Vector3(1, 2, 3)
	var component: ShakeComponent = ShakeComponent.new()
	component.what_to_shake = target
	component.shake_enabled = false
	add_child_autoqfree(component)
	component.shake()
	component._process(1.0)
	assert_eq(target.position, Vector3(1, 2, 3))
	assert_eq(component.time_left, 0.0)


func test_shake_process_decrements_time_left() -> void:
	var target: Node3D = Node3D.new()
	add_child_autoqfree(target)
	var component: ShakeComponent = ShakeComponent.new()
	component.what_to_shake = target
	component.shake_enabled = true
	add_child_autoqfree(component)
	component.shake()
	component._process(0.05)
	assert_true(component.time_left > 0.0)
	assert_true(component.time_left < component.shake_duration)