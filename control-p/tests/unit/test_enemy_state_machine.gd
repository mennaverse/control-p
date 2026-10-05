extends GutTest

class RecordingState extends EnemyStateNode:
	var enter_count: int = 0
	var exit_count: int = 0
	var process_calls: int = 0
	var physics_calls: int = 0

	func _enter_state() -> void:
		enter_count += 1

	func _exit_state() -> void:
		exit_count += 1

	func _state_process(_delta: float) -> void:
		process_calls += 1

	func _state_physics_process(_delta: float) -> void:
		physics_calls += 1


class FakeEnemy extends Node3D:
	var base: EnemyBase


var root: FakeEnemy
var base: EnemyBase
var machine: EnemyStateMachine
var model: Node3D
var health: HealthComponent
var appear_timer: Timer
var appear_particles: GPUParticles3D
var collision: CollisionShape3D
var states: Dictionary[StringName, RecordingState] = {}


func _build(_state_names: Array[StringName]) -> FakeEnemy:
	root = FakeEnemy.new()
	root.name = "TestEnemy"

	machine = EnemyStateMachine.new()
	machine.name = "StateMachine"
	machine.enemy = root

	for state_name: StringName in _state_names:
		var state: RecordingState = RecordingState.new()
		state.name = String(state_name).to_pascal_case()
		machine.add_child(state)
		states[state_name] = state

	model = Node3D.new()
	model.name = "Model"
	model.hide()

	health = HealthComponent.new()
	health.name = "Health"

	appear_timer = Timer.new()
	appear_timer.name = "AppearTimer"

	appear_particles = GPUParticles3D.new()
	appear_particles.name = "AppearParticles"

	collision = CollisionShape3D.new()
	collision.disabled = true

	base = EnemyBase.new()
	base.name = "EnemyBase"
	base.state_machine = machine
	base.model = model
	base.health = health
	base.appear_timer = appear_timer
	base.appear_particles = appear_particles
	base.collisions = [collision]

	root.base = base

	root.add_child(base)
	root.add_child(machine)
	root.add_child(model)
	root.add_child(health)
	root.add_child(appear_timer)
	root.add_child(appear_particles)
	base.add_child(collision)

	add_child_autoqfree(root)
	return root


func _state(_state_name: StringName) -> RecordingState:
	return states[_state_name]


func test_state_map_is_built_from_the_snake_cased_child_names() -> void:
	_build([&"idle", &"running_state"])
	assert_true(base.state_map.has(&"idle"))
	assert_true(base.state_map.has(&"running_state"))
	assert_eq(base.state_map.size(), 2)


func test_base_defaults_to_the_idle_initial_state() -> void:
	_build([&"idle"])
	assert_eq(base.initial_state, &"idle")


func test_setup_links_the_enemy_and_the_state_machine() -> void:
	_build([&"idle"])
	var idle: RecordingState = _state(&"idle")
	assert_eq(idle.state_machine, machine)
	assert_eq(idle.enemy, root)


func test_setup_leaves_every_state_inactive_and_unprocessed() -> void:
	_build([&"idle"])
	var idle: RecordingState = _state(&"idle")
	assert_false(idle.active)
	assert_false(idle.is_processing())
	assert_false(idle.is_physics_processing())


func test_change_state_activates_the_requested_state() -> void:
	_build([&"idle", &"running_state"])
	machine.change_state(&"idle")
	assert_eq(machine.current_state, _state(&"idle"))
	assert_true(_state(&"idle").active)


func test_change_state_runs_the_enter_hook_after_the_deferred_flush() -> void:
	_build([&"idle"])
	machine.change_state(&"idle")
	assert_eq(_state(&"idle").enter_count, 0)
	await wait_process_frames(1)
	assert_eq(_state(&"idle").enter_count, 1)


func test_change_state_exits_the_previous_state() -> void:
	_build([&"idle", &"running_state"])
	machine.change_state(&"idle")
	await wait_process_frames(1)
	machine.change_state(&"running_state")

	assert_eq(_state(&"idle").exit_count, 1)
	assert_false(_state(&"idle").active)
	assert_eq(_state(&"running_state").enter_count, 0)
	await wait_process_frames(1)
	assert_eq(_state(&"running_state").enter_count, 1)


func test_change_state_records_the_previous_state_in_the_blackboard() -> void:
	_build([&"idle", &"running_state"])
	machine.change_state(&"idle")
	machine.change_state(&"running_state")
	assert_eq(base.blackboard.get("last_state"), "idle")


func test_change_state_accepts_the_snake_case_name_too() -> void:
	_build([&"running_state"])
	machine.change_state(&"running_state")
	assert_eq(machine.current_state, _state(&"running_state"))


func test_change_state_to_an_unknown_name_leaves_no_current_state() -> void:
	_build([&"idle"])
	machine.change_state(&"idle")
	machine.change_state(&"does_not_exist")
	assert_null(machine.current_state)
	assert_eq(_state(&"idle").exit_count, 1)


func test_change_state_to_the_same_state_cycles_enter_and_exit() -> void:
	_build([&"idle"])
	machine.change_state(&"idle")
	await wait_process_frames(1)
	machine.change_state(&"idle")
	assert_eq(_state(&"idle").exit_count, 1)
	await wait_process_frames(1)
	assert_eq(_state(&"idle").enter_count, 2)


func test_entering_a_state_enables_its_processing() -> void:
	_build([&"idle"])
	var idle: RecordingState = _state(&"idle")
	idle.has_process = true
	idle.has_physics_process = true
	machine.change_state(&"idle")
	assert_true(idle.is_processing())
	assert_true(idle.is_physics_processing())


func test_entering_a_state_respects_the_processing_flags() -> void:
	_build([&"idle"])
	var idle: RecordingState = _state(&"idle")
	idle.has_process = false
	idle.has_physics_process = false
	machine.change_state(&"idle")
	assert_false(idle.is_processing())
	assert_false(idle.is_physics_processing())


func test_exiting_a_state_stops_its_processing() -> void:
	_build([&"idle", &"running_state"])
	var idle: RecordingState = _state(&"idle")
	idle.has_process = true
	idle.has_physics_process = true
	machine.change_state(&"idle")
	machine.change_state(&"running_state")
	assert_false(idle.is_processing())
	assert_false(idle.is_physics_processing())


func test_process_is_forwarded_only_while_the_state_is_active() -> void:
	_build([&"idle", &"running_state"])
	var idle: RecordingState = _state(&"idle")
	idle.has_process = false
	idle.has_physics_process = false
	machine.change_state(&"idle")
	await wait_process_frames(1)

	idle._process(0.1)
	idle._physics_process(0.1)
	assert_eq(idle.process_calls, 1)
	assert_eq(idle.physics_calls, 1)

	machine.change_state(&"running_state")
	idle._process(0.1)
	idle._physics_process(0.1)
	assert_eq(idle.process_calls, 1)
	assert_eq(idle.physics_calls, 1)


func test_enabling_the_enemy_shows_the_model_and_enables_collisions() -> void:
	_build([&"idle"])
	base.enabled = true
	assert_true(model.is_visible_in_tree())
	assert_false(collision.disabled)


func test_enabling_the_enemy_enters_the_initial_state() -> void:
	_build([&"idle", &"running_state"])
	base.enabled = true
	assert_eq(machine.current_state, _state(&"idle"))
	assert_true(_state(&"idle").active)


func test_disabling_the_enemy_hides_the_model_and_disables_collisions() -> void:
	_build([&"idle"])
	base.enabled = true
	base.enabled = false
	assert_false(model.is_visible_in_tree())
	assert_true(collision.disabled)


func test_enemy_starts_disabled() -> void:
	_build([&"idle"])
	assert_false(base.enabled)
	assert_null(machine.current_state)


func test_change_state_on_the_base_is_forwarded_to_the_machine() -> void:
	_build([&"idle", &"running_state"])
	base.change_state(&"running_state")
	assert_eq(machine.current_state, _state(&"running_state"))


func test_die_disables_the_enemy() -> void:
	_build([&"idle"])
	base.enabled = true
	base.die()
	assert_false(base.enabled)
	assert_false(model.is_visible_in_tree())


func test_appear_timer_enables_the_enemy_when_it_times_out() -> void:
	_build([&"idle"])
	base.enabled = false
	base._on_appear_timer_timeout()
	assert_true(base.enabled)