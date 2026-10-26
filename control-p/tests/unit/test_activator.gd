extends GutTest


class TargetNode extends Node:
	var activated_calls: int = 0
	var last_activator: Activator
	var receivers: String = ""
	var receivers_array: Array[String] = []

	func _activate(activator: Activator) -> void:
		activated_calls += 1
		last_activator = activator


@warning_ignore("missing_tool")
class FakeEnemyGroup extends EnemyGroup:
	var activated_calls: int = 0

	func _activate(_activator: Activator = null) -> void:
		activated_calls += 1


class SpawnSource extends StaticBody3D:
	var emitters: String = "door_1"
	var one_shot: bool = true
	var params: String = ""


class RestorableTarget extends Node:
	var receivers: String = ""
	var receivers_array: Array[String] = []
	var restored_calls: int = 0
	var last_activator: Activator

	func _on_activator_restored(activator: Activator) -> void:
		restored_calls += 1
		last_activator = activator


var _previous_checkpoint: CheckpointData
var _previous_enemy_groups_defeated: Array
var _previous_triggered_events: Array
var _previous_states: Dictionary


func before_each() -> void:
	_previous_checkpoint = PlayerManager.checkpoint
	_previous_enemy_groups_defeated = PlayerManager.enemy_groups_defeated.duplicate()
	_previous_triggered_events = PlayerManager.triggered_events.duplicate()
	_previous_states = PlayerManager.states.duplicate()

	PlayerManager.checkpoint = null
	PlayerManager.enemy_groups_defeated.clear()
	PlayerManager.triggered_events.clear()
	PlayerManager.states.clear()


func after_each() -> void:
	PlayerManager.checkpoint = _previous_checkpoint
	PlayerManager.enemy_groups_defeated = _previous_enemy_groups_defeated
	PlayerManager.triggered_events = _previous_triggered_events
	PlayerManager.states = _previous_states


func _make_activator(_one_shot: bool, _emitters: String = "") -> Activator:
	var holder: StaticBody3D = StaticBody3D.new()
	add_child_autoqfree(holder)
	var activator: Activator = Activator.new()
	activator.one_shot = _one_shot
	activator.emitters = _emitters
	holder.add_child(activator)
	return activator


func _make_target(_target_name: String) -> TargetNode:
	var target: TargetNode = TargetNode.new()
	target.receivers = _target_name
	target.receivers_array.assign([_target_name])
	add_child_autoqfree(target)
	return target


func _make_enemy_group(_target_name: String) -> FakeEnemyGroup:
	var enemy_group: FakeEnemyGroup = FakeEnemyGroup.new()
	enemy_group.receivers = _target_name
	enemy_group.receivers_array.assign([_target_name])
	add_child_autoqfree(enemy_group)
	return enemy_group


func _make_restorable_target(_target_name: String) -> RestorableTarget:
	var target: RestorableTarget = RestorableTarget.new()
	target.receivers = _target_name
	target.receivers_array.assign([_target_name])
	add_child_autoqfree(target)
	return target


func _make_checkpoint(_triggered_events: Array = []) -> CheckpointData:
	var checkpoint: CheckpointData = CheckpointData.new(100.0, Vector3.ZERO, Vector3.ZERO)
	checkpoint.triggered_events = _triggered_events
	return checkpoint


func test_use_activates_targets() -> void:
	var activator: Activator = _make_activator(true, "door_1")
	var target: TargetNode = _make_target("door_1")
	activator.targets = [target]
	var result: bool = activator.use()
	assert_true(result)
	assert_eq(target.activated_calls, 1)
	assert_eq(target.last_activator, activator)


func test_use_is_one_shot_by_default() -> void:
	var activator: Activator = _make_activator(true, "door_1")
	var target: TargetNode = _make_target("door_1")
	activator.targets = [target]
	activator.use()
	var result: bool = activator.use()
	assert_false(result)
	assert_eq(target.activated_calls, 1)
	assert_true(activator.already_activated)


func test_use_multiple_times_when_not_one_shot() -> void:
	var activator: Activator = _make_activator(false, "door_1")
	var target: TargetNode = _make_target("door_1")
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
	assert_eq(activator.emitters, "door_1")
	assert_true(activator.one_shot)
	assert_true(activator.is_in_group("activators"))
	await wait_physics_frames(2)
	assert_eq(activator.get_parent(), source)


func test_spawn_can_place_activator_on_another_parent() -> void:
	var source: SpawnSource = SpawnSource.new()
	add_child_autoqfree(source)
	var holder: Node = Node.new()
	add_child_autoqfree(holder)
	var activator: Activator = Activator.spawn(source, holder)
	assert_eq(activator.get_parent(), holder)


func test_use_emits_activated() -> void:
	var activator: Activator = _make_activator(true, "door_1")
	activator.targets = [_make_target("door_1")]
	watch_signals(activator)
	activator.use()
	assert_signal_emitted(activator, "activated")


func test_one_shot_activator_activates_again_while_enemy_group_is_pending() -> void:
	var activator: Activator = _make_activator(true, "group_a")
	var enemy_group: FakeEnemyGroup = _make_enemy_group("group_a")
	activator.targets = [enemy_group]

	assert_true(activator.use())
	assert_true(activator.has_pending_enemy_groups())

	assert_true(activator.use())
	assert_eq(enemy_group.activated_calls, 2)


func test_one_shot_activator_stops_once_enemy_group_is_defeated() -> void:
	var activator: Activator = _make_activator(true, "group_a")
	var enemy_group: FakeEnemyGroup = _make_enemy_group("group_a")
	activator.targets = [enemy_group]

	assert_true(activator.use())
	PlayerManager.enemy_groups_defeated.append("group_a")

	assert_false(activator.has_pending_enemy_groups())
	assert_false(activator.use())
	assert_eq(enemy_group.activated_calls, 1)


func test_defeated_enemy_group_is_not_activated_again() -> void:
	var activator: Activator = _make_activator(true, "group_a group_b")
	var pending_group: FakeEnemyGroup = _make_enemy_group("group_a")
	var defeated_group: FakeEnemyGroup = _make_enemy_group("group_b")
	PlayerManager.enemy_groups_defeated.append("group_b")
	activator.targets = [pending_group, defeated_group]

	assert_true(activator.use())
	assert_eq(pending_group.activated_calls, 1)
	assert_eq(defeated_group.activated_calls, 0)


func test_enemy_group_name_is_not_registered_as_triggered_event() -> void:
	var activator: Activator = _make_activator(true, "group_a")
	activator.targets = [_make_enemy_group("group_a")]
	activator.use()
	assert_false(PlayerManager.triggered_events.has("group_a"))


func test_target_name_is_registered_as_triggered_event_once() -> void:
	var activator: Activator = _make_activator(true, "door_1")
	activator.targets = [_make_target("door_1"), _make_target("")]
	activator.use()

	assert_eq(PlayerManager.triggered_events, ["door_1"])


func test_not_one_shot_activator_does_not_register_triggered_event() -> void:
	var activator: Activator = _make_activator(false, "door_1")
	activator.targets = [_make_target("door_1")]
	activator.use()
	assert_true(PlayerManager.triggered_events.is_empty())


func test_activator_only_registers_the_receivers_it_emits() -> void:
	var shared_target: TargetNode = _make_target("door_gold door_emerald")
	shared_target.receivers_array.assign(["door_gold", "door_emerald"])
	var gold: Activator = _make_activator(true, "door_gold")
	var emerald: Activator = _make_activator(true, "door_emerald")
	gold.targets = [shared_target]
	emerald.targets = [shared_target]

	gold.use()

	assert_eq(PlayerManager.triggered_events, ["door_gold"])


func test_activate_targets_skips_freed_targets() -> void:
	var activator: Activator = _make_activator(false, "door_1 door_2")
	var freed_target: TargetNode = _make_target("door_1")
	var live_target: TargetNode = _make_target("door_2")
	activator.targets = [freed_target, live_target]

	freed_target.free()

	assert_true(activator.use())
	assert_eq(live_target.activated_calls, 1)


func test_restore_state_marks_activator_as_already_activated() -> void:
	var activator: Activator = _make_activator(true, "door_1")
	var target: TargetNode = _make_target("door_1")
	activator.targets = [target]

	PlayerManager.checkpoint = _make_checkpoint(["door_1"])

	activator.restore_state()

	assert_true(activator.already_activated)
	assert_false(activator.use())
	assert_eq(target.activated_calls, 0)


func test_restore_state_ignores_receivers_of_another_activator() -> void:
	var shared_target: TargetNode = _make_target("door_gold door_emerald")
	shared_target.receivers_array.assign(["door_gold", "door_emerald"])
	var gold: Activator = _make_activator(true, "door_gold")
	var emerald: Activator = _make_activator(true, "door_emerald")
	gold.targets = [shared_target]
	emerald.targets = [shared_target]

	PlayerManager.checkpoint = _make_checkpoint(["door_gold"])

	gold.restore_state()
	emerald.restore_state()

	assert_true(gold.already_activated)
	assert_false(emerald.already_activated)


func test_restore_state_emits_state_restored() -> void:
	var activator: Activator = _make_activator(true, "door_1")
	activator.targets = [_make_target("door_1")]
	PlayerManager.checkpoint = _make_checkpoint()

	watch_signals(activator)
	activator.restore_state()

	assert_signal_emitted(activator, "state_restored")
	assert_false(activator.already_activated)


func test_restore_state_ignores_checkpoint_for_repeating_activator() -> void:
	var activator: Activator = _make_activator(false, "door_1")
	activator.targets = [_make_target("door_1")]

	PlayerManager.checkpoint = _make_checkpoint(["door_1"])

	activator.restore_state()

	assert_false(activator.already_activated)
	assert_true(activator.use())


func test_restore_state_without_checkpoint_keeps_activator_inactive() -> void:
	var activator: Activator = _make_activator(true, "door_1")
	activator.targets = [_make_target("door_1")]
	PlayerManager.triggered_events.append("door_1")

	activator.restore_state()

	assert_false(activator.already_activated)


func test_spawn_parses_params() -> void:
	var source: SpawnSource = SpawnSource.new()
	source.params = "0 12"
	add_child_autoqfree(source)
	var activator: Activator = Activator.spawn(source)
	assert_eq(activator.parsed_params, ["0", "12"])


func test_spawn_without_params_leaves_parsed_params_empty() -> void:
	var source: SpawnSource = SpawnSource.new()
	add_child_autoqfree(source)
	var activator: Activator = Activator.spawn(source)
	assert_true(activator.parsed_params.is_empty())


func test_restore_state_redrives_restorable_targets() -> void:
	var activator: Activator = _make_activator(true, "boat_01")
	var target: RestorableTarget = _make_restorable_target("boat_01")
	activator.targets = [target]

	PlayerManager.checkpoint = _make_checkpoint(["boat_01"])

	activator.restore_state()

	assert_true(activator.already_activated)
	assert_eq(target.restored_calls, 1)
	assert_eq(target.last_activator, activator)


func test_restore_state_skips_restorable_targets_when_not_activated() -> void:
	var activator: Activator = _make_activator(true, "boat_01")
	var target: RestorableTarget = _make_restorable_target("boat_01")
	activator.targets = [target]

	PlayerManager.checkpoint = _make_checkpoint()

	activator.restore_state()

	assert_eq(target.restored_calls, 0)


func test_restore_state_does_not_activate_plain_targets() -> void:
	var activator: Activator = _make_activator(true, "door_1")
	var target: TargetNode = _make_target("door_1")
	activator.targets = [target]

	PlayerManager.checkpoint = _make_checkpoint(["door_1"])

	activator.restore_state()

	assert_eq(target.activated_calls, 0)
