extends GutTest

const PlayerScript: GDScript = preload("res://entities/player/player.gd")

class FakeUsable extends StaticBody3D:
	var usable: bool = true
	var reason: String = ""
	var use_count: int = 0
	var can_use_count: int = 0

	func use(_player: Player) -> void:
		use_count += 1

	func can_use(_player: Player) -> bool:
		can_use_count += 1
		return usable

	func why_cannot_use(_player: Player) -> String:
		return reason


var use_component: UseComponent
var raycast: RayCast3D
var collider: FakeUsable
var plain_body: StaticBody3D
var player: Player


func before_each() -> void:
	player = partial_double(PlayerScript).new()

	raycast = RayCast3D.new()
	raycast.target_position = Vector3(0.0, 0.0, -4.0)
	add_child_autoqfree(raycast)

	collider = FakeUsable.new()
	collider.position = Vector3(0.0, 0.0, -2.0)
	collider.collision_layer = 0
	collider.add_child(_box_shape())
	add_child_autoqfree(collider)

	plain_body = StaticBody3D.new()
	plain_body.position = Vector3(0.0, 0.0, -1.0)
	plain_body.collision_layer = 0
	plain_body.add_child(_box_shape())
	add_child_autoqfree(plain_body)

	use_component = UseComponent.new()
	use_component.player = player
	use_component.use_raycast = raycast
	add_child_autoqfree(use_component)
	use_component.set_process(false)

	watch_signals(use_component)
	await wait_physics_frames(2)


func after_each() -> void:
	if is_instance_valid(player):
		player.free()


func _box_shape() -> CollisionShape3D:
	var shape: CollisionShape3D = CollisionShape3D.new()
	var box: BoxShape3D = BoxShape3D.new()
	box.size = Vector3.ONE
	shape.shape = box
	return shape


func _aim_at(_body: CollisionObject3D) -> void:
	for body: CollisionObject3D in [collider, plain_body]:
		body.collision_layer = 0
	_body.collision_layer = 1
	await wait_physics_frames(2)


func _stop_aiming() -> void:
	collider.collision_layer = 0
	plain_body.collision_layer = 0
	await wait_physics_frames(2)


func _use_event() -> InputEventAction:
	var event: InputEventAction = InputEventAction.new()
	event.action = &"use"
	event.pressed = true
	return event


func test_starts_ready_to_use() -> void:
	assert_true(use_component.can_use)
	assert_false(use_component.last_collided)
	assert_false(use_component.last_blocked)


func test_nothing_happens_when_the_ray_hits_nothing() -> void:
	use_component._process(0.1)
	assert_false(raycast.is_colliding())
	assert_signal_not_emitted(use_component, "collided")
	assert_signal_not_emitted(use_component, "uncollided")
	assert_true(use_component.can_use)


func test_collided_is_emitted_on_the_first_frame_of_contact() -> void:
	await _aim_at(collider)
	use_component._process(0.1)
	assert_signal_emitted_with_parameters(use_component, "collided", [collider])
	assert_true(use_component.can_use)


func test_collided_is_emitted_only_once_while_the_ray_keeps_hitting() -> void:
	await _aim_at(collider)
	use_component._process(0.1)
	use_component._process(0.1)
	use_component._process(0.1)
	assert_signal_emit_count(use_component, "collided", 1)


func test_collided_is_emitted_again_after_losing_and_regaining_contact() -> void:
	await _aim_at(collider)
	use_component._process(0.1)
	await _stop_aiming()
	use_component._process(0.1)
	await _aim_at(collider)
	use_component._process(0.1)
	assert_signal_emit_count(use_component, "collided", 2)


func test_uncollided_is_emitted_when_the_contact_ends() -> void:
	await _aim_at(collider)
	use_component._process(0.1)
	await _stop_aiming()
	use_component._process(0.1)
	assert_signal_emitted_with_parameters(use_component, "uncollided", [])


func test_uncollided_is_emitted_only_once_after_the_contact_ends() -> void:
	await _aim_at(collider)
	use_component._process(0.1)
	await _stop_aiming()
	use_component._process(0.1)
	use_component._process(0.1)
	assert_signal_emit_count(use_component, "uncollided", 1)


func test_no_uncollided_is_emitted_when_nothing_was_ever_hit() -> void:
	use_component._process(0.1)
	assert_signal_not_emitted(use_component, "uncollided")


func test_a_collider_without_use_is_ignored() -> void:
	await _aim_at(plain_body)
	assert_eq(raycast.get_collider(), plain_body)
	use_component._process(0.1)
	assert_signal_not_emitted(use_component, "collided")
	assert_signal_not_emitted(use_component, "uncollided")
	assert_true(use_component.can_use)


func test_a_blocked_collider_prevents_use_and_stays_blocked() -> void:
	collider.usable = false
	await _aim_at(collider)
	use_component._process(0.1)
	use_component._process(0.1)
	assert_false(use_component.can_use)
	assert_true(use_component.last_blocked)
	assert_signal_not_emitted(use_component, "collided")


func test_a_blocked_collider_does_not_report_the_reason_when_it_is_empty() -> void:
	collider.usable = false
	collider.reason = ""
	await _aim_at(collider)
	use_component._process(0.1)
	assert_signal_not_emitted(use_component, "collided_cannot_use")


func test_a_blocked_collider_reports_why_it_cannot_be_used() -> void:
	collider.usable = false
	collider.reason = "You need the gold key"
	await _aim_at(collider)
	use_component._process(0.1)
	assert_signal_emitted_with_parameters(
		use_component,
		"collided_cannot_use",
		[collider, "You need the gold key"]
	)


func test_the_block_reason_is_reported_only_on_the_first_blocked_frame() -> void:
	collider.usable = false
	collider.reason = "Locked"
	await _aim_at(collider)
	use_component._process(0.1)
	use_component._process(0.1)
	assert_signal_emit_count(use_component, "collided_cannot_use", 1)


func test_blocking_while_already_collided_emits_uncollided() -> void:
	await _aim_at(collider)
	use_component._process(0.1)
	collider.usable = false
	use_component._process(0.1)
	assert_signal_emit_count(use_component, "uncollided", 1)
	assert_signal_emit_count(use_component, "collided", 1)


func test_becoming_usable_again_re_enables_use_and_emits_collided() -> void:
	collider.usable = false
	await _aim_at(collider)
	use_component._process(0.1)
	collider.usable = true
	use_component._process(0.1)
	assert_true(use_component.can_use)
	assert_false(use_component.last_blocked)
	assert_signal_emit_count(use_component, "collided", 1)


func test_leaving_a_blocked_collider_re_enables_use() -> void:
	collider.usable = false
	await _aim_at(collider)
	use_component._process(0.1)
	await _stop_aiming()
	use_component._process(0.1)
	assert_true(use_component.can_use)


func test_use_action_uses_the_collider_and_emits_used() -> void:
	await _aim_at(collider)
	use_component._input(_use_event())
	assert_eq(collider.use_count, 1)
	assert_signal_emitted_with_parameters(use_component, "used", [collider])


func test_use_action_does_nothing_when_the_ray_is_not_hitting() -> void:
	use_component._input(_use_event())
	assert_eq(collider.use_count, 0)
	assert_signal_not_emitted(use_component, "used")


func test_use_action_does_nothing_when_the_collider_is_blocked() -> void:
	collider.usable = false
	await _aim_at(collider)
	use_component._input(_use_event())
	assert_eq(collider.use_count, 0)
	assert_signal_not_emitted(use_component, "used")


func test_use_action_ignores_a_collider_without_a_use_method() -> void:
	await _aim_at(plain_body)
	use_component._input(_use_event())
	assert_signal_not_emitted(use_component, "used")


func test_use_action_ignores_a_released_event() -> void:
	var event: InputEventAction = InputEventAction.new()
	event.action = &"use"
	event.pressed = false
	await _aim_at(collider)
	use_component._input(event)
	assert_eq(collider.use_count, 0)


func test_can_use_is_queried_before_using() -> void:
	await _aim_at(collider)
	use_component._input(_use_event())
	assert_gt(collider.can_use_count, 0)