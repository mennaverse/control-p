class_name StatusEffectComponent
extends Node


signal effect_applied(effect_name: StringName)
signal effect_stacked(effect_name: StringName)
signal effect_removed(effect_name: StringName)
signal effect_progress(effect_name: StringName, progress: float)


## Put the base component here (EnemyBase, BossBase, etc.)
@export var base: Node
@export var can_have_effects: Array[StatusEffect] = []


var active_names: Array[String] = []
var active: Dictionary[StatusEffect, StatusEffectInstance] = {}


func apply(effect_name: StringName) -> void:
	var effect: StatusEffect = _get_effect(effect_name)
	if not effect:
		push_warning("Effect not found: %s" % effect_name)
		return

	if active_names.has(effect_name):
		_stack(_get_effect(effect_name))
		effect_stacked.emit(effect_name)
	else:
		effect.type.logic._on_apply(self)
		active_names.append(effect_name)
		active[effect] = StatusEffectInstance.new(effect, base)
		effect_applied.emit(effect_name)


func _process(delta: float) -> void:
	for effect: StatusEffect in active.keys():
		var inst: StatusEffectInstance = active[effect]
		
		inst.elapsed += delta
		inst.tick_timer += delta
		effect_progress.emit(inst.effect.type.name, inst.elapsed / inst.effect.duration)
		
		if inst.tick_timer >= inst.effect.tick_rate:
			inst.tick_timer = 0.0
			_on_effect_tick(inst)
		
		if inst.elapsed >= inst.effect.duration:
			inst.elapsed = 0.0
			_remove(effect)
			effect_removed.emit(effect.type.name)


func _stack(effect: StatusEffect) -> void:
	match effect.type.stack_mode:
		StatusEffectType.StackMode.REFRESH_DURATION:
			active[effect].elapsed = 0.0
		
		StatusEffectType.StackMode.STACK_INTENSITY:
			active[effect].stacks = mini(active[effect].stacks + 1, effect.type.max_stacks)
		
		StatusEffectType.StackMode.STACK_COUNT:
			active[effect].stacks += 1
		
		StatusEffectType.StackMode.IGNORE:
			pass


func _on_effect_tick(inst: StatusEffectInstance) -> void:
	inst.effect.type.logic._on_tick(self, inst)


func _remove(effect: StatusEffect) -> void:
	effect.type.logic._on_remove(self)
	active_names.erase(effect.type.name)
	active.erase(effect)


func _get_effect(effect_name: StringName) -> StatusEffect:
	for effect in can_have_effects:
		if effect.type.name == effect_name:
			return effect
	return null
