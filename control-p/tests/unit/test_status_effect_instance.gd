extends GutTest

func test_init_stores_effect_target_and_defaults() -> void:
	var effect: StatusEffect = StatusEffect.new()
	var target: Node3D = Node3D.new()
	add_child_autoqfree(target)
	var inst: StatusEffectInstance = StatusEffectInstance.new(effect, target)
	assert_eq(inst.effect, effect)
	assert_eq(inst.target, target)
	assert_eq(inst.elapsed, 0.0)
	assert_eq(inst.tick_timer, 0.0)
	assert_eq(inst.stacks, 1)


func test_init_accepts_null_target() -> void:
	var effect: StatusEffect = StatusEffect.new()
	var inst: StatusEffectInstance = StatusEffectInstance.new(effect, null)
	assert_eq(inst.target, null)