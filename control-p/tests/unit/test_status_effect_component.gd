extends GutTest

var component: StatusEffectComponent
var target: Node3D


class FakeLogic extends StatusEffectLogic:
	var apply_calls: int = 0
	var tick_calls: int = 0
	var remove_calls: int = 0
	var last_tick_stacks: int = 0

	func _on_apply(_inst: StatusEffectInstance) -> void:
		apply_calls += 1

	func _on_tick(inst: StatusEffectInstance) -> void:
		tick_calls += 1
		last_tick_stacks = inst.stacks

	func _on_remove(_inst: StatusEffectInstance) -> void:
		remove_calls += 1


func _make_effect(stack_mode: StatusEffect.StackMode = StatusEffect.StackMode.REFRESH_DURATION) -> StatusEffect:
	var effect: StatusEffect = StatusEffect.new()
	effect.duration = 1.0
	effect.tick_rate = 0.2
	effect.max_stacks = 3
	effect.stack_mode = stack_mode
	effect.logic = FakeLogic.new()
	return effect


func _active_effect() -> FakeLogic:
	var inst: StatusEffectInstance = component.active.values()[0]
	return inst.effect.logic as FakeLogic


func before_each() -> void:
	target = Node3D.new()
	add_child_autoqfree(target)
	component = StatusEffectComponent.new()
	target.add_child(component)


func test_apply_runs_logic_on_first_application() -> void:
	var effect: StatusEffect = _make_effect()
	assert_true(component.active.is_empty())
	component.apply(effect)
	assert_eq(component.active.size(), 1)
	assert_eq(component.active[effect].target, target)
	assert_eq(_active_effect().apply_calls, 1)


func test_apply_refresh_duration_resets_elapsed() -> void:
	var effect: StatusEffect = _make_effect(StatusEffect.StackMode.REFRESH_DURATION)
	component.apply(effect)
	component.active[effect].elapsed = 0.5
	component.apply(effect)
	assert_eq(component.active[effect].elapsed, 0.0)
	assert_eq(component.active[effect].stacks, 1)


func test_apply_stack_intensity_increments_and_caps_stacks() -> void:
	var effect: StatusEffect = _make_effect(StatusEffect.StackMode.STACK_INTENSITY)
	component.apply(effect)
	component.apply(effect)
	assert_eq(component.active[effect].stacks, 2)
	component.apply(effect)
	component.apply(effect)
	component.apply(effect)
	assert_eq(component.active[effect].stacks, 3)


func test_apply_stack_count_increments_without_cap() -> void:
	var effect: StatusEffect = _make_effect(StatusEffect.StackMode.STACK_COUNT)
	component.apply(effect)
	component.apply(effect)
	component.apply(effect)
	component.apply(effect)
	assert_eq(component.active[effect].stacks, 4)


func test_apply_ignore_keeps_stacks_at_one() -> void:
	var effect: StatusEffect = _make_effect(StatusEffect.StackMode.IGNORE)
	component.apply(effect)
	component.apply(effect)
	assert_eq(component.active[effect].stacks, 1)


func test_process_ticks_per_tick_rate() -> void:
	var effect: StatusEffect = _make_effect()
	effect.tick_rate = 0.5
	component.apply(effect)
	var fake_logic: FakeLogic = _active_effect()
	component._process(0.5)
	assert_eq(fake_logic.tick_calls, 1)
	assert_eq(fake_logic.last_tick_stacks, 1)


func test_process_removes_effect_after_duration() -> void:
	var effect: StatusEffect = _make_effect()
	effect.duration = 1.0
	component.apply(effect)
	var fake_logic: FakeLogic = _active_effect()
	component._process(0.6)
	component._process(0.6)
	assert_eq(component.active.size(), 0)
	assert_eq(fake_logic.remove_calls, 1)


func test_full_lifecycle_from_apply_to_remove() -> void:
	var effect: StatusEffect = _make_effect()
	effect.duration = 1.0
	effect.tick_rate = 0.5
	component.apply(effect)
	var fake_logic: FakeLogic = _active_effect()
	assert_eq(fake_logic.apply_calls, 1)
	component._process(0.5)
	assert_eq(fake_logic.tick_calls, 1)
	component._process(0.6)
	assert_eq(fake_logic.tick_calls, 2)
	assert_eq(component.active.size(), 0)
	assert_eq(fake_logic.remove_calls, 1)