extends GutTest


class TargetNode extends Node:
	var activated_calls: int = 0
	var last_activator: Activator

	func _activate(activator: Activator) -> void:
		activated_calls += 1
		last_activator = activator


class SpawnSource extends StaticBody3D:
	var target_names: String = "door_1"
	var one_shot: bool = true


func _make_activator(_one_shot: bool) -> Activator:
	var holder: StaticBody3D = StaticBody3D.new()
	add_child_autoqfree(holder)
	var activator: Activator = Activator.new()
	activator.one_shot = _one_shot
	holder.add_child(activator)
	return activator


func test_use_activates_targets() -> void:
	var activator: Activator = _make_activator(true)
	var target: TargetNode = TargetNode.new()
	add_child_autoqfree(target)
	activator.targets = [target]
	var result: bool = activator.use()
	assert_true(result)
	assert_eq(target.activated_calls, 1)
	assert_eq(target.last_activator, activator)


func test_use_is_one_shot_by_default() -> void:
	var activator: Activator = _make_activator(true)
	var target: TargetNode = TargetNode.new()
	add_child_autoqfree(target)
	activator.targets = [target]
	activator.use()
	var result: bool = activator.use()
	assert_false(result)
	assert_eq(target.activated_calls, 1)
	assert_true(activator.already_activated)


func test_use_multiple_times_when_not_one_shot() -> void:
	var activator: Activator = _make_activator(false)
	var target: TargetNode = TargetNode.new()
	add_child_autoqfree(target)
	activator.targets = [target]
	activator.use()
	var result: bool = activator.use()
	assert_true(result)
	assert_eq(target.activated_calls, 2)


func test_spawn_creates_activator_as_child() -> void:
	var source: SpawnSource = SpawnSource.new()
	add_child_autoqfree(source)
	var activator: Activator = Activator.spawn(source)
	assert_not_null(activator)
	assert_eq(activator.target_names, "door_1")
	assert_true(activator.one_shot)
	assert_true(activator.is_in_group("activators"))
	await wait_physics_frames(2)
	assert_eq(activator.get_parent(), source)