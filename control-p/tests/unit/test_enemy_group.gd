extends GutTest

var _previous_defeated: Array


func before_each() -> void:
	_previous_defeated = PlayerManager.enemy_groups_defeated.duplicate()


func after_each() -> void:
	PlayerManager.enemy_groups_defeated = _previous_defeated


func _make_enemy(_order: int = 0) -> Node3D:
	var holder: Node3D = Node3D.new()
	holder.name = "EnemyHolder"

	var machine: EnemyStateMachine = EnemyStateMachine.new()
	machine.name = "StateMachine"
	machine.enemy = holder
	var idle: EnemyStateNode = EnemyStateNode.new()
	idle.name = "Idle"
	machine.add_child(idle)

	var base: EnemyBase = EnemyBase.new()
	base.name = "EnemyBase"
	base.order = _order
	base.state_machine = machine

	var model: Node3D = Node3D.new()
	model.name = "Model"
	model.hide()

	var health: HealthComponent = HealthComponent.new()
	health.name = "Health"

	var appear_timer: Timer = Timer.new()
	appear_timer.name = "AppearTimer"

	var appear_particles: GPUParticles3D = GPUParticles3D.new()
	appear_particles.name = "AppearParticles"

	base.model = model
	base.health = health
	base.appear_timer = appear_timer
	base.appear_particles = appear_particles

	holder.add_child(base)
	holder.add_child(machine)
	holder.add_child(model)
	holder.add_child(health)
	holder.add_child(appear_timer)
	holder.add_child(appear_particles)
	return holder


func _own_recursively(_node: Node, _owner: Node) -> void:
	_node.owner = _owner
	for child: Node in _node.get_children():
		_own_recursively(child, _owner)


func _make_group(_node_name: String, _enemy_count: int = 0) -> EnemyGroup:
	var group: EnemyGroup = EnemyGroup.new()
	group.name = _node_name
	for i: int in _enemy_count:
		var holder: Node3D = _make_enemy(i)
		group.add_child(holder)
		_own_recursively(holder, group)
	add_child_autoqfree(group)
	return group


func test_group_name_drops_the_level_and_the_two_digit_prefix() -> void:
	var group: EnemyGroup = _make_group("level_01_enemies_a")
	assert_eq(group._group_name_from_node(), "enemies_a")


func test_group_name_of_a_single_segment_group() -> void:
	var group: EnemyGroup = _make_group("bosses")
	assert_eq(group._group_name_from_node(), "")


func test_ready_defaults_the_receivers_to_the_group_name() -> void:
	var group: EnemyGroup = _make_group("level_01_enemies_b")
	assert_eq_deep(group.receivers_array, ["enemies_b"] as Array[String])


func test_ready_keeps_explicit_receivers() -> void:
	var group: EnemyGroup = EnemyGroup.new()
	group.name = "level_01_enemies_c"
	group.receivers_array = ["custom_receiver"]
	add_child_autoqfree(group)
	assert_eq_deep(group.receivers_array, ["custom_receiver"] as Array[String])


func test_a_group_without_enemies_is_never_defeated() -> void:
	var group: EnemyGroup = _make_group("level_01_enemies_d")
	assert_false(group.is_defeated())


func test_a_group_is_defeated_when_one_of_its_receivers_was_defeated() -> void:
	PlayerManager.enemy_groups_defeated = ["enemies_e"]
	var group: EnemyGroup = _make_group("level_01_enemies_e")
	assert_true(group.is_defeated())


func test_a_group_is_defeated_when_any_of_several_receivers_was_defeated() -> void:
	PlayerManager.enemy_groups_defeated = ["other_group", "enemies_f"]
	var group: EnemyGroup = _make_group("level_01_enemies_f")
	group.receivers_array = ["enemies_f", "enemies_f_alias"]
	assert_true(group.is_defeated())


func test_empty_receivers_never_count_as_defeated() -> void:
	PlayerManager.enemy_groups_defeated = [""]
	var group: EnemyGroup = _make_group("level_01_enemies_g")
	group.receivers_array = [""]
	assert_false(group.is_defeated())


func test_an_already_defeated_group_is_removed_on_ready() -> void:
	PlayerManager.enemy_groups_defeated = ["enemies_h"]
	var group: EnemyGroup = _make_group("level_01_enemies_h")
	assert_true(group.is_queued_for_deletion())


func test_ready_counts_the_enemies_and_disables_them() -> void:
	var group: EnemyGroup = _make_group("level_01_enemies_i", 3)
	assert_eq(group.enemies_left, 3)
	assert_eq(group.enemies.size(), 3)
	for enemy: EnemyBase in group.enemies:
		assert_false(enemy.enabled)


func test_ready_ignores_children_that_hold_no_enemy_base() -> void:
	var group: EnemyGroup = EnemyGroup.new()
	group.name = "level_01_enemies_j"
	group.add_child(Node3D.new())
	add_child_autoqfree(group)
	assert_eq(group.enemies.size(), 0)
	assert_eq(group.enemies_left, 0)


func test_a_defeated_group_emits_finished_only_once_all_enemies_die() -> void:
	var group: EnemyGroup = _make_group("level_01_enemies_k", 2)
	watch_signals(group)

	group.enemies[0].health.die()

	assert_eq(group.enemies_left, 1)
	assert_signal_not_emitted(group, "finished")
	assert_eq_deep(PlayerManager.enemy_groups_defeated, [])


func test_a_defeated_group_marks_its_receiver_as_defeated() -> void:
	var group: EnemyGroup = _make_group("level_01_enemies_l", 1)
	watch_signals(group)

	group.enemies[0].health.die()

	assert_signal_emitted(group, "finished")
	assert_eq_deep(PlayerManager.enemy_groups_defeated, ["enemies_l"])
	assert_true(group.is_queued_for_deletion())


func test_a_defeated_group_never_registers_the_same_receiver_twice() -> void:
	var group: EnemyGroup = _make_group("level_01_enemies_m", 1)
	group.enemies[0].health.die()
	assert_eq_deep(PlayerManager.enemy_groups_defeated, ["enemies_m"])

	var other: EnemyGroup = _make_group("level_01_enemies_m2", 1)
	other.receivers_array = ["enemies_m"]
	other.enemies[0].health.die()

	assert_eq_deep(PlayerManager.enemy_groups_defeated, ["enemies_m"])


func test_enemies_left_never_goes_below_zero() -> void:
	var group: EnemyGroup = _make_group("level_01_enemies_n", 1)
	group.enemies[0].health.die()
	group._on_enemy_dead()
	assert_eq(group.enemies_left, 0)


func test_a_group_starts_inactive() -> void:
	var group: EnemyGroup = _make_group("level_01_enemies_o", 1)
	assert_false(group.activated)


func test_activate_marks_the_group_as_activated() -> void:
	var group: EnemyGroup = _make_group("level_01_enemies_p", 1)
	group._activate()
	assert_true(group.activated)


func test_activate_is_idempotent() -> void:
	var group: EnemyGroup = _make_group("level_01_enemies_q", 2)
	group._activate()
	var left_after_first: int = group.enemies_left
	group._activate()
	assert_true(group.activated)
	assert_eq(group.enemies_left, left_after_first)


func test_appear_starts_the_appear_timers_staggered_by_order() -> void:
	var group: EnemyGroup = _make_group("level_01_enemies_r", 3)
	group.time_to_appear = 0.5
	group.appear()

	assert_almost_eq(group.enemies[0].appear_timer.time_left, 0.05, 0.01)
	assert_almost_eq(group.enemies[1].appear_timer.time_left, 0.55, 0.01)
	assert_almost_eq(group.enemies[2].appear_timer.time_left, 1.05, 0.01)


func test_appear_does_nothing_without_enemies() -> void:
	var group: EnemyGroup = _make_group("level_01_enemies_s")
	group.appear()
	assert_eq(group.enemies.size(), 0)