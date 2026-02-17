class_name StatusEffectComponent
extends Node


@export var can_have_effects: Array[StatusEffect] = []

var active: Dictionary[StatusEffect, StatusEffectInstance] = {}


func apply(effect: StatusEffect) -> void:
	if active.has(effect.id):
		_stack(active[effect.id], effect)
	else:
		var inst: StatusEffectInstance = StatusEffectInstance.new(effect, get_parent())
		active[effect.id] = inst
		inst.effect.logic._on_apply(inst)


func _process(delta: float) -> void:
	for id: StatusEffect in active.keys():
		var inst: StatusEffectInstance = active[id]
		
		inst.elapsed += delta
		inst.tick_timer += delta
		
		if inst.tick_timer >= inst.effect.tick_rate:
			inst.tick_timer = 0.0
			_on_effect_tick(inst)
		
		if inst.elapsed >= inst.effect.duration:
			_remove(id)


func _stack(inst: StatusEffectInstance, effect: StatusEffect) -> void:
	match effect.stack_mode:
		StatusEffect.StackMode.REFRESH_DURATION:
			inst.elapsed = 0.0
		
		StatusEffect.StackMode.STACK_INTENSITY:
			inst.stacks = mini(inst.stacks + 1, effect.max_stacks)
		
		StatusEffect.StackMode.STACK_COUNT:
			inst.stacks += 1
		
		StatusEffect.StackMode.IGNORE:
			pass


func _on_effect_tick(inst: StatusEffectInstance) -> void:
	inst.effect.logic._on_tick(inst)


func _remove(id: StatusEffect) -> void:
	var inst: StatusEffectInstance = active[id]
	inst.effect.logic._on_remove(inst)
	active.erase(id)
