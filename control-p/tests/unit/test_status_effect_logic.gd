extends GutTest

class FakeTarget extends Node:
	var status_effect: StatusEffectComponent
	var health: HealthComponent
	var state: StringName = &""
	var change_state_calls: int = 0

	func change_state(new_state: StringName) -> void:
		state = new_state
		change_state_calls += 1


class SpyStatusEffectComponent extends StatusEffectComponent:
	var applied: Array[StatusEffect] = []

	func apply(effect: StatusEffect) -> void:
		applied.append(effect)


func _make_inst(logic: StatusEffectLogic, target: Node) -> StatusEffectInstance:
	var effect: StatusEffect = StatusEffect.new()
	effect.logic = logic
	return StatusEffectInstance.new(effect, target)


func test_in_flames_apply_re_applies_effect_on_target() -> void:
	var logic: InFlamesBulletEffectLogic = InFlamesBulletEffectLogic.new()
	var target: FakeTarget = FakeTarget.new()
	add_child_autoqfree(target)
	var spy: SpyStatusEffectComponent = SpyStatusEffectComponent.new()
	target.add_child(spy)
	target.status_effect = spy
	var effect: StatusEffect = StatusEffect.new()
	effect.logic = logic
	effect.name = &"fire"
	var inst: StatusEffectInstance = StatusEffectInstance.new(effect, target)
	logic._on_apply(inst)
	assert_eq(spy.applied.size(), 1)
	assert_eq(spy.applied[0], effect)


func test_in_flames_apply_ignores_target_without_status_effect() -> void:
	var logic: InFlamesBulletEffectLogic = InFlamesBulletEffectLogic.new()
	var target: FakeTarget = FakeTarget.new()
	add_child_autoqfree(target)
	var inst: StatusEffectInstance = _make_inst(logic, target)
	logic._on_apply(inst)
	assert_null(target.status_effect)
	assert_eq(target.change_state_calls, 0)


func test_in_flames_tick_deals_damage_based_on_stacks() -> void:
	var logic: InFlamesBulletEffectLogic = InFlamesBulletEffectLogic.new()
	logic.damage_per_tick = 2.0
	var target: FakeTarget = FakeTarget.new()
	add_child_autoqfree(target)
	var health: HealthComponent = HealthComponent.new()
	target.add_child(health)
	target.health = health
	var inst: StatusEffectInstance = _make_inst(logic, target)
	inst.stacks = 3
	logic._on_tick(inst)
	assert_eq(health.current_health, health.max_health - 6.0)


func test_in_flames_tick_uses_single_stack_when_one() -> void:
	var logic: InFlamesBulletEffectLogic = InFlamesBulletEffectLogic.new()
	logic.damage_per_tick = 4.0
	var target: FakeTarget = FakeTarget.new()
	add_child_autoqfree(target)
	var health: HealthComponent = HealthComponent.new()
	target.add_child(health)
	target.health = health
	var inst: StatusEffectInstance = _make_inst(logic, target)
	inst.stacks = 1
	logic._on_tick(inst)
	assert_eq(health.current_health, health.max_health - 4.0)


func test_in_flames_tick_ignores_target_without_health() -> void:
	var logic: InFlamesBulletEffectLogic = InFlamesBulletEffectLogic.new()
	var target: FakeTarget = FakeTarget.new()
	add_child_autoqfree(target)
	var inst: StatusEffectInstance = _make_inst(logic, target)
	inst.stacks = 2
	logic._on_tick(inst)
	assert_null(target.health)


func test_in_flames_remove_does_nothing() -> void:
	var logic: InFlamesBulletEffectLogic = InFlamesBulletEffectLogic.new()
	var inst: StatusEffectInstance = _make_inst(logic, null)
	logic._on_remove(inst)
	assert_null(inst.target)


func test_boss_stun_apply_changes_state() -> void:
	var logic: BossStunEffectLogic = BossStunEffectLogic.new()
	logic.stun_state = &"disabled"
	var target: FakeTarget = FakeTarget.new()
	add_child_autoqfree(target)
	var inst: StatusEffectInstance = _make_inst(logic, target)
	logic._on_apply(inst)
	assert_eq(target.change_state_calls, 1)
	assert_eq(target.state, &"disabled")


func test_boss_stun_tick_and_remove_do_nothing() -> void:
	var logic: BossStunEffectLogic = BossStunEffectLogic.new()
	var target: FakeTarget = FakeTarget.new()
	add_child_autoqfree(target)
	var inst: StatusEffectInstance = _make_inst(logic, target)
	logic._on_tick(inst)
	logic._on_remove(inst)
	assert_eq(target.change_state_calls, 0)